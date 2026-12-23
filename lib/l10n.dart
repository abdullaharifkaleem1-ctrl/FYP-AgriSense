import 'package:flutter/foundation.dart';

import 'services/auth_service.dart';

/// Current app language. Changing it rebuilds the whole app (see main.dart).
class AppLang extends ChangeNotifier {
  AppLang._();
  static final AppLang instance = AppLang._();

  static const english = 'English';
  static const urdu = 'اردو (Urdu)';

  bool get isUrdu => AuthService.instance.language == urdu;

  Future<void> set(String lang) async {
    await AuthService.instance.setLanguage(lang);
    notifyListeners();
  }
}

/// Translate a UI string. Unknown strings (and all English text) pass through.
String tr(String s) {
  if (!AppLang.instance.isUrdu) return s;
  return _ur[s] ?? s;
}

const _ur = <String, String>{
  'Delete': 'حذف کریں',
  'Delete this scan?': 'یہ اسکین حذف کریں؟',
  'It will be removed from your history.': 'یہ آپ کی ہسٹری سے ہٹا دیا جائے گا۔',
  'Delete all scans?': 'تمام اسکین حذف کریں؟',
  'Your whole scan history will be removed. This cannot be undone.': 'آپ کی پوری اسکین ہسٹری ہٹا دی جائے گی۔ یہ واپس نہیں ہو سکتا۔',
  'No scans yet': 'ابھی کوئی اسکین نہیں',
  'Fruits and vegetables you scan will appear here.': 'آپ جو پھل اور سبزیاں اسکین کریں گے وہ یہاں نظر آئیں گی۔',
  'No detail page for this item yet.': 'اس چیز کا تفصیلی صفحہ ابھی موجود نہیں۔',
  'Unknown item': 'نامعلوم چیز',
  'Today': 'آج',
  'Yesterday': 'کل',
  'Please upload a clear photo of a fruit or vegetable':
      'براہ کرم کسی پھل یا سبزی کی واضح تصویر اپ لوڈ کریں',
  'Item name unavailable for this scan':
      'اس اسکین کے لیے چیز کا نام دستیاب نہیں',
  'Detected item': 'پہچانی گئی چیز',
  'Not sure what this is': 'یقین نہیں کہ یہ کیا ہے',
  'View nutrition details': 'غذائی تفصیل دیکھیں',
  'Before you scan': 'اسکین سے پہلے',
  'About result accuracy and detection':
      'نتائج کی درستگی اور شناخت کے بارے میں',
  'AgriSense looks at a photo of your fruit or vegetable, tries to recognise what it is, and estimates how fresh it is. It labels the item Fresh, Semi-fresh or Rotten and shows how confident the AI is in each label.': 'ایگری سینس آپ کے پھل یا سبزی کی تصویر دیکھ کر پہچاننے کی کوشش کرتا ہے کہ وہ کیا ہے اور اندازہ لگاتا ہے کہ کتنی تازہ ہے۔ یہ اسے تازہ، نیم تازہ یا خراب کا لیبل دیتا ہے اور ہر لیبل پر اے آئی کے اعتماد کی شرح دکھاتا ہے۔',
  'These results are estimates, not guarantees. Accuracy depends on lighting, camera quality, angle, background and how clearly the item fills the frame. The AI can be wrong on unusual varieties, partly hidden items, or photos that are not produce. A high percentage means the AI is more sure, not that the food is definitely safe or unsafe.': 'یہ نتائج اندازے ہیں، ضمانت نہیں۔ درستگی روشنی، کیمرے کے معیار، زاویے، پس منظر اور اس بات پر منحصر ہے کہ چیز فریم میں کتنی واضح ہے۔ غیر معمولی اقسام، جزوی طور پر چھپی ہوئی چیزوں یا ایسی تصاویر پر جو پھل سبزی کی نہ ہوں، اے آئی غلط ہو سکتا ہے۔ زیادہ فیصد کا مطلب ہے کہ اے آئی زیادہ پُراعتماد ہے، یہ نہیں کہ خوراک یقینی طور پر محفوظ یا غیر محفوظ ہے۔',
  'AgriSense cannot detect bacteria, mould inside the item, pesticides or other contamination, so it is a helpful guide and never a food-safety check. Always use your own judgement: check the smell, texture and appearance, and throw away food you are unsure about.': 'ایگری سینس جراثیم، چیز کے اندر کی پھپھوندی، کیڑے مار ادویات یا دیگر آلودگی کا پتہ نہیں لگا سکتا، اس لیے یہ صرف ایک مددگار رہنما ہے، خوراک کی حفاظت کی جانچ نہیں۔ ہمیشہ اپنی سمجھ استعمال کریں: بو، ساخت اور ظاہری حالت دیکھیں، اور جس خوراک پر شک ہو اسے پھینک دیں۔',
  'In the web version your photo is sent to the AgriSense server only to get this result, and the server does not save it. A small copy stays in your Scan History on this device until you delete it.': 'ویب ورژن میں آپ کی تصویر صرف یہ نتیجہ حاصل کرنے کے لیے ایگری سینس سرور کو بھیجی جاتی ہے اور محفوظ نہیں کی جاتی۔ ایک چھوٹی کاپی اس آلے پر آپ کی اسکین ہسٹری میں رہتی ہے جب تک آپ اسے حذف نہ کریں۔',
  'On the phone app your photo is analysed on your device and is not uploaded. A small copy stays in your Scan History on this device until you delete it.': 'فون ایپ میں آپ کی تصویر آپ کے اپنے آلے پر جانچی جاتی ہے اور اپ لوڈ نہیں ہوتی۔ ایک چھوٹی کاپی اس آلے پر آپ کی اسکین ہسٹری میں رہتی ہے جب تک آپ اسے حذف نہ کریں۔',
  'For best results': 'بہترین نتائج کے لیے',
  'Scan one item at a time': 'ایک وقت میں ایک چیز اسکین کریں',
  'Use daylight and avoid heavy shadows':
      'دن کی روشنی استعمال کریں اور گہرے سائے سے بچیں',
  'Fill the frame and keep the camera steady':
      'فریم کو بھریں اور کیمرہ مستحکم رکھیں',
  'Skip filters and busy backgrounds': 'فلٹرز اور بھرے ہوئے پس منظر سے بچیں',
  'I understand that results are estimates and not food-safety advice.': 'میں سمجھتا/سمجھتی ہوں کہ نتائج اندازے ہیں، خوراک کی حفاظت کا مشورہ نہیں۔',
  'Accept & Scan': 'قبول کریں اور اسکین کریں',
  'Got it': 'سمجھ گیا',
  'Scan again': 'دوبارہ اسکین کریں',
  'Done': 'مکمل',
  'Freshness result': 'تازگی کا نتیجہ',
  'Semi-fresh': 'نیم تازہ',
  'Rotten': 'خراب',
  'Looks fresh. Store it properly and enjoy it soon.':
      'تازہ نظر آتا ہے۔ اسے ٹھیک سے رکھیں اور جلد استعمال کریں۔',
  'Starting to age. Best used soon: cooking, juicing or blending works well. Check the smell and texture first.': 'پرانا ہونا شروع ہو گیا ہے۔ جلد استعمال کریں: پکانا، جوس یا بلینڈ کرنا اچھا رہتا ہے۔ پہلے بو اور ساخت دیکھ لیں۔',
  'Signs of spoilage. If it smells off or you can see mould, do not eat it.':
      'خراب ہونے کے آثار ہیں۔ اگر بو خراب ہو یا پھپھوندی نظر آئے تو نہ کھائیں۔',
  'AI estimate only. Always check smell and texture yourself.':
      'یہ صرف اے آئی کا اندازہ ہے۔ بو اور ساخت خود بھی ضرور دیکھیں۔',
  'No camera? Choose from gallery': 'کیمرہ نہیں؟ گیلری سے منتخب کریں',
  'We could not check this photo. Please try again.':
      'ہم اس تصویر کی جانچ نہیں کر سکے۔ براہِ کرم دوبارہ کوشش کریں۔',
  'AI FRESHNESS SCAN': 'اے آئی تازگی اسکین',
  'SMART NUTRITION': 'اسمارٹ غذائیت',
  'LESS FOOD WASTE': 'خوراک کا کم ضیاع',
  'Scan your produce': 'اپنی پیداوار اسکین کریں',
  'Take a photo of a fruit or vegetable and AgriSense tells you what it is and how fresh it looks.': 'پھل یا سبزی کی تصویر لیں اور ایگری سینس بتائے گا کہ یہ کیا ہے اور کتنی تازہ ہے۔',
  'Identifies the produce and local varieties':
      'پیداوار اور مقامی اقسام کی شناخت کرتا ہے',
  'Fresh, Good, Ripe, Overripe or Visible Defect':
      'تازہ، اچھا، پکا، زیادہ پکا یا نظر آنے والا نقص',
  'Shows how confident the result is': 'نتیجے پر اعتماد کی شرح دکھاتا ہے',
  'Know what you eat': 'جانیں آپ کیا کھاتے ہیں',
  'Find nutrition details for each item and ask the AI Expert follow-up questions.':
      'ہر چیز کی غذائی تفصیل دیکھیں اور اے آئی ماہر سے مزید سوال پوچھیں۔',
  'Calories, carbs, fibre and vitamins':
      'کیلوریز، کاربوہائیڈریٹ، ریشہ اور وٹامنز',
  'Recipes and storage tips': 'ترکیبیں اور ذخیرہ کرنے کے مشورے',
  'Ask the AI Expert about ripeness and use':
      'اے آئی ماہر سے پکنے اور استعمال کے بارے میں پوچھیں',
  'Waste less food': 'خوراک کم ضائع کریں',
  'Track what you have at home and use it before it spoils. To scan, AgriSense needs your camera.': 'گھر میں موجود چیزوں کا حساب رکھیں اور خراب ہونے سے پہلے استعمال کریں۔ اسکین کے لیے ایگری سینس کو آپ کا کیمرہ درکار ہے۔',
  'Inventory with use-by reminders':
      'استعمال کی آخری تاریخ کی یاددہانی کے ساتھ ذخیرہ',
  'Camera is used only to scan produce photos':
      'کیمرہ صرف پیداوار کی تصاویر اسکین کرنے کے لیے استعمال ہوتا ہے',
  'We ask permission when you first scan. You can turn it off any time.': 'پہلی بار اسکین کرتے وقت ہم اجازت مانگتے ہیں۔ آپ اسے کبھی بھی بند کر سکتے ہیں۔',
  'Already have an account?': 'پہلے سے اکاؤنٹ ہے؟',
  'Enter your name': 'اپنا نام درج کریں',
  'Your name': 'آپ کا نام',
  '8+ characters, letters and numbers': '8+ حروف، حروف اور اعداد',
  'I agree to the Terms and Privacy Policy':
      'میں شرائط اور رازداری کی پالیسی سے متفق ہوں',
  'Please accept the Terms to continue': 'جاری رکھنے کے لیے شرائط قبول کریں',
  'Scan produce, track freshness, waste less':
      'پیداوار اسکین کریں، تازگی دیکھیں، ضیاع کم کریں',
  'Sign up with Google': 'گوگل کے ساتھ سائن اپ کریں',
  'or create an account with email': 'یا ای میل سے اکاؤنٹ بنائیں',
  'No worries. Enter the email linked to your account and we’ll help you get back in.': 'فکر نہ کریں۔ اپنے اکاؤنٹ سے منسلک ای میل درج کریں، ہم آپ کی مدد کریں گے۔',
  'Send reset instructions': 'ری سیٹ ہدایات بھیجیں',
  'We’ll send a one-time reset code. It expires after 15 minutes.': 'ہم ایک بار استعمال ہونے والا ری سیٹ کوڈ بھیجیں گے۔ یہ 15 منٹ بعد ختم ہو جاتا ہے۔',
  '6-digit code': '6 ہندسوں کا کوڈ',
  'Reset code': 'ری سیٹ کوڈ',
  'Resend reset code': 'ری سیٹ کوڈ دوبارہ بھیجیں',
  'A new reset code has been requested.': 'نیا ری سیٹ کوڈ طلب کیا گیا ہے۔',
  'Check your email for the 6-digit code. The code is valid for 15 minutes.':
      '6 ہندسوں کا کوڈ اپنی ای میل میں دیکھیں۔ کوڈ 15 منٹ کے لیے درست ہے۔',
  'Create a new password': 'نیا پاس ورڈ بنائیں',
  'Enter the code': 'کوڈ درج کریں',
  'New password': 'نیا پاس ورڈ',
  'Repeat new password': 'نیا پاس ورڈ دہرائیں',
  'Save new password': 'نیا پاس ورڈ محفوظ کریں',
  'Password changed. Please log in.':
      'پاس ورڈ تبدیل ہو گیا۔ براہِ کرم لاگ اِن کریں۔',
  'Passwords do not match': 'پاس ورڈ مماثل نہیں ہیں',
  'At least 8 characters': 'کم از کم 8 حروف',
  'Use letters and numbers': 'حروف اور اعداد استعمال کریں',
  'Voice search is coming soon.': 'وائس سرچ جلد آ رہی ہے۔',
  'Search fruits, vegetables, nutrients…':
      'پھل، سبزیاں، غذائی اجزاء تلاش کریں…',
  // brand / welcome
  'AgriSense': 'ایگری سینس',
  'Smarter Choices\nHealthier You': 'بہتر انتخاب\nصحت مند آپ',
  'Get Started': 'شروع کریں',
  'Log In': 'لاگ اِن',
  'Log in': 'لاگ اِن',
  'Scan  ·  Learn  ·  Eat  ·  Live Better':
      'اسکین · سیکھیں · کھائیں · بہتر جئیں',
  'Small choices make a big difference': 'چھوٹے فیصلے بڑا فرق لاتے ہیں',
  'Healthy Food': 'صحت مند خوراک',
  'Healthy You': 'صحت مند آپ',
  'A Greener Future': 'سرسبز مستقبل',
  // auth
  'Welcome back': 'خوش آمدید',
  'Sign in to your AgriSense account':
      'اپنے ایگری سینس اکاؤنٹ میں سائن اِن کریں',
  'Email': 'ای میل',
  'Password': 'پاس ورڈ',
  'Your password': 'آپ کا پاس ورڈ',
  'Forgot password?': 'پاس ورڈ بھول گئے؟',
  'Continue with Google': 'گوگل کے ساتھ جاری رکھیں',
  'Try demo mode (guest)': 'ڈیمو موڈ آزمائیں (مہمان)',
  'Create a new account': 'نیا اکاؤنٹ بنائیں',
  'Create an account': 'اکاؤنٹ بنائیں',
  'Enter your password': 'اپنا پاس ورڈ درج کریں',
  'Enter a valid email': 'درست ای میل درج کریں',
  'Show password': 'پاس ورڈ دکھائیں',
  'Hide password': 'پاس ورڈ چھپائیں',
  'Skip': 'چھوڑیں',
  'Next': 'اگلا',
  'Allow & Continue': 'اجازت دیں اور جاری رکھیں',
  'Language': 'زبان',
  // nav
  'Home': 'ہوم',
  'Scan': 'اسکین',
  'Health': 'صحت',
  'Recipes': 'ترکیبیں',
  'Profile': 'پروفائل',
  // home
  'Good Morning,': 'صبح بخیر،',
  'Good Afternoon,': 'دوپہر بخیر،',
  'Good Evening,': 'شام بخیر،',
  'Better Food. Better Health.': 'بہتر خوراک۔ بہتر صحت۔',
  'Fruit & Veg': 'پھل اور سبزیاں',
  'Nutrition': 'غذائیت',
  '& Health': 'اور صحت',
  '& Meal Ideas': 'اور کھانے کے آئیڈیاز',
  'Scan Your Produce': 'اپنی پیداوار اسکین کریں',
  'Get instant identification, nutrition & health insights':
      'فوری شناخت، غذائیت اور صحت کی معلومات حاصل کریں',
  'Quick Access': 'فوری رسائی',
  'Inventory': 'ذخیرہ',
  'History': 'تاریخ',
  'Expert': 'ماہر',
  'More': 'مزید',
  'Today’s Fresh Picks': 'آج کے تازہ انتخاب',
  'View All': 'سب دیکھیں',
  'Show less': 'کم دکھائیں',
  'Seasonal · Local · Healthy': 'موسمی · مقامی · صحت بخش',
  'In season': 'موسم میں',
  'Off season': 'غیر موسمی',
  'Year-round': 'سارا سال',
  // scan
  'Position the fruit within the frame': 'پھل کو فریم کے اندر رکھیں',
  'Well-lit & clear images give better results':
      'روشن اور صاف تصویر بہتر نتیجہ دیتی ہے',
  'Photo': 'تصویر',
  'Gallery': 'گیلری',
  'Front': 'سامنے',
  'Rear': 'پیچھے',
  'No camera? Try a sample scan': 'کیمرہ نہیں؟ نمونہ اسکین آزمائیں',
  'Analyzing your produce…': 'آپ کی پیداوار کا تجزیہ ہو رہا ہے…',
  'Scan Result': 'اسکین کا نتیجہ',
  'High Confidence': 'اعلیٰ اعتماد',
  'Demo result': 'ڈیمو نتیجہ',
  'Freshness': 'تازگی',
  'Ripeness': 'پکنے کی حالت',
  'Quality': 'معیار',
  'Very Fresh': 'بہت تازہ',
  'Fresh': 'تازہ',
  'Good': 'اچھا',
  'Ripe': 'پکا ہوا',
  'Excellent': 'بہترین',
  'Nutrition (per 100 g)': 'غذائیت (فی 100 گرام)',
  'Calories': 'کیلوریز',
  'Carbs': 'کاربوہائیڈریٹ',
  'Protein': 'پروٹین',
  'Fat': 'چکنائی',
  'Fiber': 'ریشہ',
  'View Full Details': 'مکمل تفصیل دیکھیں',
  // details
  'Fruit Details': 'پھل کی تفصیل',
  'Vegetable Details': 'سبزی کی تفصیل',
  'Overview': 'جائزہ',
  'Health Benefits': 'صحت کے فوائد',
  'Vitamins': 'وٹامنز',
  'Minerals': 'معدنیات',
  'Did you know?': 'کیا آپ جانتے ہیں؟',
  'Storage': 'ذخیرہ کرنا',
  'Good to know': 'جاننے کی بات',
  'Right now': 'ابھی',
  'Add to inventory': 'ذخیرے میں شامل کریں',
  'Fruit': 'پھل',
  'Vegetable': 'سبزی',
  'Skin': 'جلد',
  'Gut Health': 'نظامِ ہاضمہ',
  'Immunity': 'قوتِ مدافعت',
  'Hair': 'بال',
  'Bones': 'ہڈیاں',
  'Vitamin C': 'وٹامن سی',
  'Vitamin A': 'وٹامن اے',
  'Vitamin E': 'وٹامن ای',
  'Vitamin K': 'وٹامن کے',
  'Folate': 'فولیٹ',
  'Potassium': 'پوٹاشیم',
  'Magnesium': 'میگنیشیم',
  'Calcium': 'کیلشیم',
  'Iron': 'آئرن',
  'Copper': 'کاپر',
  // recipes
  'Recipes & Food Pairing': 'ترکیبیں اور خوراک کے جوڑ',
  'All': 'سب',
  'Breakfast': 'ناشتہ',
  'Lunch': 'دوپہر کا کھانا',
  'Dinner': 'رات کا کھانا',
  'Snack': 'سنیک',
  'Ingredients': 'اجزاء',
  'Method': 'طریقہ',
  // expert
  'AgriSense AI Expert': 'ایگری سینس اے آئی ماہر',
  'Built-in knowledge': 'اندرونی معلومات',
  'Ask anything…': 'کچھ بھی پوچھیں…',
  'What are the benefits?': 'فوائد کیا ہیں؟',
  'What about hair?': 'بالوں کے لیے؟',
  'Best time to eat?': 'کھانے کا بہترین وقت؟',
  'How do I store it?': 'اسے کیسے محفوظ کروں؟',
  'Nutrition facts': 'غذائی حقائق',
  // inventory
  'Add Item': 'آئٹم شامل کریں',
  'Add item': 'آئٹم شامل کریں',
  'Quantity': 'مقدار',
  'Days until it goes off': 'خراب ہونے میں دن',
  'Fruits': 'پھل',
  'Vegetables': 'سبزیاں',
  'Use soon': 'جلد استعمال کریں',
  'Fair': 'ٹھیک',
  'Scan History': 'اسکین کی تاریخ',
  // health
  'Health Goals': 'صحت کے اہداف',
  'Goals': 'اہداف',
  'Progress': 'پیش رفت',
  'Weekly Goal': 'ہفتہ وار ہدف',
  '4 of 5 days': '5 میں سے 4 دن',
  'Today’s Focus': 'آج کی توجہ',
  'Water': 'پانی',
  'Activity': 'سرگرمی',
  'Personal Goals': 'ذاتی اہداف',
  'Weight Management': 'وزن کا انتظام',
  'Better Skin': 'بہتر جلد',
  'Edit Goals': 'اہداف میں ترمیم',
  'Paused': 'رکا ہوا',
  // profile
  'Scans': 'اسکینز',
  'Favorites': 'پسندیدہ',
  'My Health Goals': 'میرے صحت کے اہداف',
  'Nutrition Preferences': 'غذائی ترجیحات',
  'Dietary Restrictions': 'غذائی پابندیاں',
  'Help Center': 'مدد مرکز',
  'Help & Support': 'مدد اور سپورٹ',
  'Version': 'ورژن',
  'Log out': 'لاگ آؤٹ',
  'Log out?': 'لاگ آؤٹ کریں؟',
  'Exit demo mode': 'ڈیمو موڈ سے نکلیں',
  'Cancel': 'منسوخ کریں',
  'Guest': 'مہمان',
  'Member': 'رکن',
  'Guest (demo mode)': 'مہمان (ڈیمو موڈ)',
  'Create account': 'اکاؤنٹ بنائیں',
  'Name': 'نام',
  'Full name': 'پورا نام',
  'Sign up': 'سائن اپ',
  'Confirm password': 'پاس ورڈ کی تصدیق',
  'Reset password': 'پاس ورڈ ری سیٹ کریں',
  'Send reset code': 'ری سیٹ کوڈ بھیجیں',
};
