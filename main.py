"""AgriSense sample backend.  Run:  pip install -r requirements.txt
                                   uvicorn main:app --host 0.0.0.0 --port 8000
"""
import hashlib, hmac, os, secrets, smtplib, sqlite3, time
from contextlib import contextmanager
from typing import Optional
from email.message import EmailMessage

from fastapi import Depends, FastAPI, Header, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

DB = os.environ.get("AGRI_DB", "agrisense.db")
app = FastAPI(title="AgriSense API")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])


@contextmanager
def db():
    """Open a connection, commit on success / roll back on error, ALWAYS close.

    (sqlite3's own `with` block never closes the connection, which leaks file
    handles and causes "database is locked" errors, especially on Windows.)
    """
    con = sqlite3.connect(DB, timeout=15)
    con.row_factory = sqlite3.Row
    try:
        yield con
        con.commit()
    except Exception:
        con.rollback()
        raise
    finally:
        con.close()


def init():
    with db() as c:
        c.executescript("""
        CREATE TABLE IF NOT EXISTS users(
          id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
          email TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL, salt TEXT NOT NULL,
          created_at REAL NOT NULL);
        CREATE TABLE IF NOT EXISTS sessions(
          token TEXT PRIMARY KEY, user_id INTEGER NOT NULL, expires_at REAL NOT NULL);
        CREATE TABLE IF NOT EXISTS reset_codes(
          email TEXT PRIMARY KEY, code TEXT NOT NULL, expires_at REAL NOT NULL);
        """)


init()


def hash_pw(pw: str, salt: str) -> str:
    return hashlib.pbkdf2_hmac("sha256", pw.encode(), bytes.fromhex(salt), 200_000).hex()


def public(u) -> dict:
    return {"name": u["name"], "email": u["email"]}


def new_session(c, user_id: int) -> str:
    t = secrets.token_urlsafe(32)
    c.execute("INSERT INTO sessions VALUES(?,?,?)", (t, user_id, time.time() + 30 * 86400))
    return t


class Register(BaseModel):
    name: str
    email: str
    password: str


class Login(BaseModel):
    email: str
    password: str


class GoogleLogin(BaseModel):
    id_token: str


class Forgot(BaseModel):
    email: str


class Reset(BaseModel):
    email: str
    code: str
    new_password: str


DEV_MODE = os.getenv("AGRI_DEV_MODE", "").lower() in ("1", "true", "yes")
_reset_attempts: dict = {}  # email -> failed code attempts (brute-force guard)


def send_reset_email(recipient: str, code: str):
    """Send a short-lived password reset code using SMTP environment settings.

    If SMTP is not configured and AGRI_DEV_MODE=true, the code is printed to the
    server console instead so the reset flow can be tested without email.
    """
    host = os.getenv("SMTP_HOST")
    username = os.getenv("SMTP_USERNAME")
    password = os.getenv("SMTP_PASSWORD")
    sender = os.getenv("SMTP_FROM", username or "")
    port = int(os.getenv("SMTP_PORT", "587"))
    use_ssl = os.getenv("SMTP_SSL", "false").lower() == "true"
    if not all([host, username, password, sender]):
        if DEV_MODE:
            print(f"\n[AgriSense DEV] Password reset code for {recipient}: {code}\n", flush=True)
            return
        raise HTTPException(503, "Email service is not configured. Set SMTP environment variables.")

    msg = EmailMessage()
    msg["Subject"] = "Your AgriSense password reset code"
    msg["From"] = sender
    msg["To"] = recipient
    msg.set_content(
        f"Your AgriSense password reset code is {code}.\n\n"
        "This code expires in 15 minutes. If you did not request this, ignore this email."
    )
    msg.add_alternative(
        "<div style='font-family:Arial,sans-serif;color:#183b28;max-width:520px'>"
        "<h2 style='color:#287b42'>AgriSense</h2>"
        "<p>Use this code to reset your password:</p>"
        f"<div style='font-size:30px;font-weight:bold;letter-spacing:8px;padding:16px;background:#eef8ed;border-radius:12px'>{code}</div>"
        "<p>This code expires in <b>15 minutes</b>.</p>"
        "<p>If you did not request this, you can safely ignore this email.</p></div>",
        subtype="html",
    )
    try:
        if use_ssl:
            with smtplib.SMTP_SSL(host, port, timeout=15) as server:
                server.login(username, password)
                server.send_message(msg)
        else:
            with smtplib.SMTP(host, port, timeout=15) as server:
                server.ehlo()
                server.starttls()
                server.ehlo()
                server.login(username, password)
                server.send_message(msg)
    except Exception as e:
        print(f"[AgriSense] SMTP error: {e!r}", flush=True)
        raise HTTPException(502, "Unable to send the reset email. Check the SMTP settings.")


def same(a: str, b: str) -> bool:
    # compare_digest raises TypeError on non-ASCII str, so compare bytes.
    return hmac.compare_digest(a.encode(), b.encode())


def check_pw(pw: str):
    if len(pw) < 8 or not any(ch.isdigit() for ch in pw) or not any(ch.isalpha() for ch in pw):
        raise HTTPException(400, "Password needs 8+ characters with letters and numbers")


@app.post("/api/auth/register")
def register(b: Register):
    email = b.email.strip().lower()
    if "@" not in email or not b.name.strip():
        raise HTTPException(400, "Invalid name or email")
    check_pw(b.password)
    salt = secrets.token_hex(16)
    with db() as c:
        if c.execute("SELECT 1 FROM users WHERE email=?", (email,)).fetchone():
            raise HTTPException(409, "This email is already registered")
        try:
            cur = c.execute(
                "INSERT INTO users(name,email,password_hash,salt,created_at) VALUES(?,?,?,?,?)",
                (b.name.strip(), email, hash_pw(b.password, salt), salt, time.time()))
        except sqlite3.IntegrityError:
            raise HTTPException(409, "This email is already registered")
        u = c.execute("SELECT * FROM users WHERE id=?", (cur.lastrowid,)).fetchone()
        return {"token": new_session(c, u["id"]), "user": public(u)}


@app.post("/api/auth/login")
def login(b: Login):
    with db() as c:
        u = c.execute("SELECT * FROM users WHERE email=?", (b.email.strip().lower(),)).fetchone()
        if not u or not same(u["password_hash"], hash_pw(b.password, u["salt"])):
            raise HTTPException(401, "Incorrect email or password")
        return {"token": new_session(c, u["id"]), "user": public(u)}


@app.post("/api/auth/google")
def google_login(b: GoogleLogin):
    client_id = os.getenv("GOOGLE_CLIENT_ID")
    if not client_id:
        raise HTTPException(503, "Google sign-in is not configured on the backend")
    try:
        from google.oauth2 import id_token as google_id_token
        from google.auth.transport import requests as google_requests
        claims = google_id_token.verify_oauth2_token(
            b.id_token, google_requests.Request(), client_id,
            clock_skew_in_seconds=10,
        )
    except ImportError:
        raise HTTPException(503, "Install google-auth to enable Google sign-in")
    except Exception:
        raise HTTPException(401, "Google identity could not be verified")

    email = (claims.get("email") or "").strip().lower()
    name = (claims.get("name") or claims.get("given_name") or "AgriSense user").strip()
    if not email or claims.get("email_verified") is not True:
        raise HTTPException(401, "A verified Google email address is required")

    with db() as c:
        u = c.execute("SELECT * FROM users WHERE email=?", (email,)).fetchone()
        if not u:
            # Google has verified ownership of this email. A random local password
            # prevents password login until the user explicitly sets one.
            salt = secrets.token_hex(16)
            random_password = secrets.token_urlsafe(48)
            cur = c.execute(
                "INSERT INTO users(name,email,password_hash,salt,created_at) VALUES(?,?,?,?,?)",
                (name, email, hash_pw(random_password, salt), salt, time.time()),
            )
            user_id = cur.lastrowid
            u = c.execute("SELECT * FROM users WHERE id=?", (user_id,)).fetchone()
        return {"token": new_session(c, u["id"]), "user": public(u)}


def current_user(authorization: Optional[str] = Header(None)):
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(401, "Not logged in")
    with db() as c:
        row = c.execute(
            "SELECT u.* FROM sessions s JOIN users u ON u.id=s.user_id WHERE s.token=? AND s.expires_at>?",
            (authorization[7:], time.time())).fetchone()
    if not row:
        raise HTTPException(401, "Session expired")
    return row


@app.get("/api/me")
def me(u=Depends(current_user)):
    return public(u)


@app.post("/api/auth/logout")
def logout(authorization: Optional[str] = Header(None)):
    if authorization and authorization.startswith("Bearer "):
        with db() as c:
            c.execute("DELETE FROM sessions WHERE token=?", (authorization[7:],))
    return {"message": "Logged out"}


@app.post("/api/auth/forgot")
def forgot(b: Forgot):
    email = b.email.strip().lower()
    with db() as c:
        if not c.execute("SELECT 1 FROM users WHERE email=?", (email,)).fetchone():
            raise HTTPException(404, "No account found with this email")
    code = f"{secrets.randbelow(1_000_000):06d}"
    send_reset_email(email, code)
    with db() as c:
        c.execute("REPLACE INTO reset_codes VALUES(?,?,?)", (email, code, time.time() + 900))
    _reset_attempts.pop(email, None)
    return {"message": "Password reset code sent"}


@app.post("/api/auth/reset")
def reset(b: Reset):
    email = b.email.strip().lower()
    check_pw(b.new_password)
    if _reset_attempts.get(email, 0) >= 5:
        raise HTTPException(429, "Too many wrong codes. Request a new code.")
    with db() as c:
        r = c.execute("SELECT * FROM reset_codes WHERE email=?", (email,)).fetchone()
        if not r or r["expires_at"] < time.time() or not same(r["code"], b.code.strip()):
            _reset_attempts[email] = _reset_attempts.get(email, 0) + 1
            raise HTTPException(400, "Invalid or expired code")
        _reset_attempts.pop(email, None)
        salt = secrets.token_hex(16)
        c.execute("UPDATE users SET password_hash=?, salt=? WHERE email=?",
                  (hash_pw(b.new_password, salt), salt, email))
        c.execute("DELETE FROM reset_codes WHERE email=?", (email,))
        c.execute("DELETE FROM sessions WHERE user_id=(SELECT id FROM users WHERE email=?)", (email,))
    return {"message": "Password changed"}


@app.get("/api/health")
def health():
    return {"ok": True, "email_configured": bool(os.getenv("SMTP_HOST")),
            "google_configured": bool(os.getenv("GOOGLE_CLIENT_ID")), "dev_mode": DEV_MODE}
