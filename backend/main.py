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

DATABASE_URL = os.environ.get("DATABASE_URL", "").strip()
PG = DATABASE_URL.startswith(("postgres://", "postgresql://"))
DB = os.environ.get("AGRI_DB", "agrisense.db")  # SQLite file, used only when DATABASE_URL is not set
if PG:
    import psycopg2, psycopg2.extras
    IntegrityErrors = (sqlite3.IntegrityError, psycopg2.IntegrityError)
else:
    IntegrityErrors = (sqlite3.IntegrityError,)

app = FastAPI(title="AgriSense API")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])


class Conn:
    """Tiny wrapper so the same SQL (written with ? placeholders) runs on SQLite and Postgres."""

    def __init__(self, con):
        self.con = con

    def execute(self, sql, params=()):
        if PG:
            cur = self.con.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
            cur.execute(sql.replace("?", "%s"), params)
            return cur
        return self.con.execute(sql, params)


@contextmanager
def db():
    """Open a connection, commit on success / roll back on error, ALWAYS close."""
    if PG:
        con = psycopg2.connect(DATABASE_URL, connect_timeout=15)
    else:
        con = sqlite3.connect(DB, timeout=15)
        con.row_factory = sqlite3.Row
    try:
        yield Conn(con)
        con.commit()
    except Exception:
        con.rollback()
        raise
    finally:
        con.close()


SCHEMA = [
    """CREATE TABLE IF NOT EXISTS users(
      id %s, name TEXT NOT NULL,
      email TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL, salt TEXT NOT NULL,
      created_at DOUBLE PRECISION NOT NULL)""" % ("SERIAL PRIMARY KEY" if PG else "INTEGER PRIMARY KEY AUTOINCREMENT"),
    """CREATE TABLE IF NOT EXISTS sessions(
      token TEXT PRIMARY KEY, user_id INTEGER NOT NULL, expires_at DOUBLE PRECISION NOT NULL)""",
    """CREATE TABLE IF NOT EXISTS reset_codes(
      email TEXT PRIMARY KEY, code TEXT NOT NULL, expires_at DOUBLE PRECISION NOT NULL)""",
]


def init():
    with db() as c:
        for stmt in SCHEMA:
            c.execute(stmt)


def insert_user(c, name, email, pw_hash, salt) -> int:
    sql = "INSERT INTO users(name,email,password_hash,salt,created_at) VALUES(?,?,?,?,?)"
    args = (name, email, pw_hash, salt, time.time())
    if PG:
        return c.execute(sql + " RETURNING id", args).fetchone()["id"]
    return c.execute(sql, args).lastrowid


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
            uid = insert_user(c, b.name.strip(), email, hash_pw(b.password, salt), salt)
        except IntegrityErrors:
            raise HTTPException(409, "This email is already registered")
        u = c.execute("SELECT * FROM users WHERE id=?", (uid,)).fetchone()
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
            user_id = insert_user(c, name, email, hash_pw(random_password, salt), salt)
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
        c.execute("INSERT INTO reset_codes(email,code,expires_at) VALUES(?,?,?) "
                  "ON CONFLICT(email) DO UPDATE SET code=excluded.code, expires_at=excluded.expires_at",
                  (email, code, time.time() + 900))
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
            "google_configured": bool(os.getenv("GOOGLE_CLIENT_ID")), "dev_mode": DEV_MODE,
            "database": "postgres" if PG else "sqlite"}


# ---------------- Freshness scan (used by the Chrome/web build) ----------------
from fastapi import File, UploadFile

_LABELS = ["Fresh", "Semi-fresh", "Rotten"]
_MIN_SHARPNESS = 15.0  # same as minSharpness in lib/services/not_produce.dart
_ROTTEN_BOOST = 1.0  # off since the model was retrained; same as the app
_interp = None


def _get_interpreter():
    global _interp
    if _interp is None:
        try:
            from ai_edge_litert.interpreter import Interpreter
        except ImportError:
            from tflite_runtime.interpreter import Interpreter
        path = os.path.join(os.path.dirname(__file__), "model", "agrisense_freshness.tflite")
        _interp = Interpreter(model_path=path)
        _interp.allocate_tensors()
    return _interp


_produce_interp = None
_produce_labels = []
_MIN_PRODUCE_CONFIDENCE = 50.0  # percent; starting value, tune with real photos
_MIN_PRODUCE_MARGIN = 20.0      # percentage points between top two classes


def _get_produce_interpreter():
    """Produce-identification model (5 classes). Labels: model/agrisense_produce_labels.txt"""
    global _produce_interp, _produce_labels
    if _produce_interp is None:
        try:
            from ai_edge_litert.interpreter import Interpreter
        except ImportError:
            from tflite_runtime.interpreter import Interpreter
        folder = os.path.join(os.path.dirname(__file__), "model")
        it = Interpreter(model_path=os.path.join(folder, "agrisense_produce.tflite"))
        it.allocate_tensors()
        with open(os.path.join(folder, "agrisense_produce_labels.txt"), encoding="utf-8") as f:
            _produce_labels = [l.strip() for l in f if l.strip()]
        _produce_interp = it
    return _produce_interp


def _identify(x):
    try:
        it = _get_produce_interpreter()
        it.set_tensor(it.get_input_details()[0]["index"], x)
        it.invoke()
        p = it.get_tensor(it.get_output_details()[0]["index"])[0].astype(float) * 100
        names = [(_produce_labels[i] if i < len(_produce_labels) else f"Class {i + 1}") for i in range(len(p))]
        return {"label": names[int(p.argmax())], "confidence": {n: float(v) for n, v in zip(names, p)}}
    except Exception as e:  # never block the freshness result, but say why
        import traceback
        traceback.print_exc()
        return {"error": f"{type(e).__name__}: {e}"}


@app.post("/api/scan/freshness")
async def scan_freshness(file: UploadFile = File(...)):
    import io
    import numpy as np
    from PIL import Image, ImageOps

    data = await file.read()
    try:
        full = ImageOps.exif_transpose(Image.open(io.BytesIO(data))).convert("RGB")
        im = full.resize((224, 224))
    except Exception:
        raise HTTPException(400, "Could not read this image")
    rgb = np.asarray(im, dtype=np.float32)
    # Almost black or one flat colour: the models would still pick a class.
    # Same limits as lib/services/freshness_classifier_io.dart.
    lit = (rgb.max(axis=2) > 60).mean()
    if lit < 0.10 or (rgb @ np.array([0.299, 0.587, 0.114])).var() < 100:
        raise HTTPException(422, "not_produce")
    # Too blurry: variance of the Laplacian, on the same resize the phone uses.
    grey = np.asarray(full.resize((224, 224), Image.NEAREST), dtype=np.float64) @ [0.299, 0.587, 0.114]
    edges = (4 * grey[1:-1, 1:-1] - grey[:-2, 1:-1] - grey[2:, 1:-1]
             - grey[1:-1, :-2] - grey[1:-1, 2:])
    if edges.var() < _MIN_SHARPNESS:
        raise HTTPException(422, "blurry_photo")
    x = (rgb / 127.5 - 1.0)[None, ...]
    it = _get_interpreter()
    it.set_tensor(it.get_input_details()[0]["index"], x)
    it.invoke()
    probs = it.get_tensor(it.get_output_details()[0]["index"])[0].astype(float)
    probs[2] *= _ROTTEN_BOOST
    probs = probs / probs.sum() * 100
    best = int(probs.argmax())
    out = {"label": _LABELS[best], "confidence": {l: float(p) for l, p in zip(_LABELS, probs)}}
    ident = _identify(x)
    if ident and "label" in ident:
        def is_other(n):
            return n.lower().replace(" ", "_").replace("-", "_") == "not_produce"
        # Reject "not produce", a low top score, or two classes too close to call.
        # Must match the constants in lib/services/freshness_classifier_io.dart.
        scores = sorted(ident["confidence"].values(), reverse=True)
        if (is_other(ident["label"]) or scores[0] < _MIN_PRODUCE_CONFIDENCE
                or scores[0] - scores[1] < _MIN_PRODUCE_MARGIN):
            raise HTTPException(422, "not_produce")
        ident["confidence"] = {n: v for n, v in ident["confidence"].items() if not is_other(n)}
    if ident and "error" in ident:
        out["produce_error"] = ident["error"]
    elif ident:
        out["produce"] = ident
    return out
