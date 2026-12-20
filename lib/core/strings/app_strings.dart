import 'package:flutter/widgets.dart';

import '../app_settings.dart';

/// نصوص التطبيق بالعربي، والترجمة الإنجليزية جنبها.
///
/// لو عايزة تترجمي نص جديد: ضيفيه هنا مرة واحدة، وفي الشاشة استخدمي [Tr]
/// أو [AppStrings.t].
abstract final class AppStrings {
  static bool get isEnglish => !AppSettings.instance.isArabic;

  static const Map<String, String> _en = {
    // ---------- عام ----------
    'حياة': 'Hayat',
    'حــيــاة': 'Hayat',
    'رجوع': 'Back',
    '؟': '?',
    // ---------- البار السفلي ----------
    'الرئيسية': 'Home',
    'الطوارئ': 'Emergency',
    'حساب': 'Account',
    'صفحة الحساب لسه تحت التطوير':
        'The account screen is still under development',
    // ---------- شاشة البداية ----------
    'حــيـاة': 'Hayat',
    'شبكة الطوارئ والتبرع بالدم الذكية':
        'The smart emergency and blood donation network',
    'دخول التطبيق': 'Enter the app',
    'كل قطرة تمنح أملًا جديداً': 'Every drop gives new hope',
    // ---------- شاشة الترحيب ----------
    'خطوة 1 من 2': 'Step 1 of 2',
    'علشان مفيش أغلى من حياة إنسان..':
        'Because nothing is dearer than a human life..',
    'عملنا حلقة وصل تنقذ حياة، وتقول لكل محتاج:':
        'We built a link that saves lives, and tells everyone in need:',
    'إحنا معاك': 'we are with you',
    'ابدأ رحلة العطاء': 'Start the journey of giving',
    // ---------- الشاشة الرئيسية ----------
    'مرحباً بك': 'Welcome',
    'أهلاً بك 👋': 'Welcome 👋',
    'ماذا تريد أن تفعل اليوم؟': 'What do you want to do today?',
    'أنا متبرع': 'I am a donor',
    'أرغب في التبرع بالدم': 'I want to donate blood',
    'افحص أهليتك المبدئية واعرض أقرب المستشفيات ومواعيد بنك الدم.':
        'Check your initial eligibility and see the nearest hospitals and blood bank hours.',
    'أنا مريض / مرافق': 'I am a patient / companion',
    'أحتاج إلى دم (طلب طوارئ)': 'I need blood (emergency request)',
    'أرسل نداء طوارئ فوري ليصل لجميع المستشفيات وبنوك الدم القريبة.':
        'Send an instant emergency alert to all nearby hospitals and blood banks.',
    'استغاثة عاجلة من مستشفى!': 'Urgent call from a hospital!',
    'استغاثة عاجلة من': 'Urgent call from',
    'اضغط لعرض طلبات الطوارئ': 'Tap to view emergency requests',
    'وحدة': 'unit',
    'وحدات': 'units',
    'مطلوب': 'needed',
    'في': 'in',
    // ---------- أسماء المستشفيات والمواقع ----------
    'مستشفى قصر العيني - بنك الدم الرئيسي':
        'Kasr Al-Ainy Hospital - Main Blood Bank',
    'بنك الدم الإقليمي المركزي': 'Central Regional Blood Bank',
    'مستشفى الدمرداش الجامعي': 'El Demerdash University Hospital',
    'مستشفى عين شمس التخصصي': 'Ain Shams Specialized Hospital',
    'مستشفى معهد ناصر للبحوث والعلاج':
        'Nasser Institute Hospital for Research and Treatment',
    'مستشفى الهلال الأحمر المصري': 'Egyptian Red Crescent Hospital',
    'مستشفى الشيخ زايد التخصصي': 'Sheikh Zayed Specialized Hospital',
    'مستشفى 6 أكتوبر الجامعي': '6th of October University Hospital',
    'مستشفى المنيرة العام': 'El Mounira General Hospital',
    'مستشفى أبو الريش الياباني للأطفال':
        'Abu El-Reesh Japanese Children’s Hospital',
    'مستشفى المطرية التعليمي': 'El Matareya Teaching Hospital',
    'مستشفى هليوبوليس': 'Heliopolis Hospital',
    'مستشفى السلام الدولي': 'As-Salam International Hospital',
    'مستشفى البنك الأهلي للرعاية المتكاملة':
        'National Bank Hospital for Integrated Care',
    'مستشفى إمبابة العام': 'Imbaba General Hospital',
    'مستشفى الهرم التخصصي': 'Al Haram Specialized Hospital',
    'مستشفى الشاطبي الجامعي': 'El Shatby University Hospital',
    'مستشفى سموحة الجامعي': 'Smouha University Hospital',
    'مستشفى رأس التين العام': 'Ras El-Tin General Hospital',
    'مستشفى جمال عبد الناصر للتأمين الصحي':
        'Gamal Abdel Nasser Health Insurance Hospital',
    'مستشفى المنصورة الجامعي': 'Mansoura University Hospital',
    'مستشفى طنطا الجامعي الرئيسي': 'Tanta University Main Hospital',
    'مستشفى الزقازيق الجامعي': 'Zagazig University Hospital',
    'مستشفى بنها الجامعي': 'Benha University Hospital',
    'مستشفى شبين الكوم التعليمي': 'Shebin El-Kom Teaching Hospital',
    'مستشفى الإسماعيلية العام': 'Ismailia General Hospital',
    'مستشفى بورسعيد العام': 'Port Said General Hospital',
    'مستشفى أسيوط الجامعي': 'Assiut University Hospital',
    'مستشفى سوهاج الجامعي': 'Sohag University Hospital',
    'مستشفى أسوان الجامعي': 'Aswan University Hospital',
    'القاهرة': 'Cairo',
    'الجيزة': 'Giza',
    'الإسكندرية': 'Alexandria',
    'الدقهلية': 'Dakahlia',
    'الغربية': 'Gharbia',
    'الشرقية': 'Sharqia',
    'القليوبية': 'Qalyubia',
    'المنوفية': 'Menofia',
    'الإسماعيلية': 'Ismailia',
    'بورسعيد': 'Port Said',
    'أسيوط': 'Assiut',
    'سوهاج': 'Sohag',
    'أسوان': 'Aswan',
    'السيدة زينب': 'Sayeda Zeinab',
    'الدقي': 'Dokki',
    'العباسية': 'Abbassia',
    'الوايلي': 'El Wayli',
    'شبرا': 'Shubra',
    'وسط البلد': 'Downtown Cairo',
    'الشيخ زايد': 'Sheikh Zayed',
    'السادس من أكتوبر': '6th of October City',
    'المنيل': 'Manial',
    'المطرية': 'El Matareya',
    'مصر الجديدة': 'Heliopolis',
    'المعادي': 'Maadi',
    'التجمع الخامس': 'New Cairo (Fifth Settlement)',
    'إمبابة': 'Imbaba',
    'الهرم': 'Al Haram',
    'الشاطبي': 'El Shatby',
    'سموحة': 'Smouha',
    'الجمرك': 'El Gomrok',
    'السيوف': 'El Seyouf',
    'وسط المنصورة': 'Central Mansoura',
    'طنطا': 'Tanta',
    'الزقازيق': 'Zagazig',
    'بنها': 'Benha',
    'شبين الكوم': 'Shebin El-Kom',
    'حي الشيخ زايد': 'Sheikh Zayed District',
    'العرب': 'El Arab District',
    'حي شرق أسيوط': 'East Assiut District',
    'مدينة ناصر': 'Nasser City',
    'كورنيش النيل': 'Nile Corniche',
    'يبعد 1.2 كم': '1.2 km away',
    'يبعد 3.5 كم': '3.5 km away',
    'يبعد 4.8 كم': '4.8 km away',
    'يبعد 5.1 كم': '5.1 km away',
    'يبعد 6.0 كم': '6.0 km away',
    'يبعد 2.4 كم': '2.4 km away',
    'يبعد 14.2 كم': '14.2 km away',
    'يبعد 18.5 كم': '18.5 km away',
    'يبعد 1.9 كم': '1.9 km away',
    'يبعد 2.1 كم': '2.1 km away',
    'يبعد 8.7 كم': '8.7 km away',
    'يبعد 7.4 كم': '7.4 km away',
    'يبعد 9.3 كم': '9.3 km away',
    'يبعد 15.0 كم': '15.0 km away',
    'يبعد 5.6 كم': '5.6 km away',
    'يبعد 7.8 كم': '7.8 km away',
    'يبعد 2.0 كم': '2.0 km away',
    'يبعد 4.1 كم': '4.1 km away',
    'يبعد 3.2 كم': '3.2 km away',
    'يبعد 6.5 كم': '6.5 km away',
    'يبعد 1.8 كم': '1.8 km away',
    'يبعد 2.6 كم': '2.6 km away',
    'يبعد 3.1 كم': '3.1 km away',
    'يبعد 4.4 كم': '4.4 km away',
    'يبعد 2.9 كم': '2.9 km away',
    'يبعد 3.7 كم': '3.7 km away',
    'يبعد 2.2 كم': '2.2 km away',
    'يبعد 2.5 كم': '2.5 km away',
    'يبعد 3.9 كم': '3.9 km away',
    'يبعد 1.7 كم': '1.7 km away',
    'يومياً: 8:00 ص - 10:00 م': 'Daily: 8:00 AM - 10:00 PM',
    'يومياً: 9:00 ص - 8:00 م': 'Daily: 9:00 AM - 8:00 PM',
    'يومياً: 8:30 ص - 9:00 م': 'Daily: 8:30 AM - 9:00 PM',
    'يومياً: 9:00 ص - 7:00 م': 'Daily: 9:00 AM - 7:00 PM',
    'يومياً: 8:00 ص - 8:00 م': 'Daily: 8:00 AM - 8:00 PM',
    'يومياً: 8:00 ص - 6:00 م': 'Daily: 8:00 AM - 6:00 PM',
    'يومياً: 9:00 ص - 9:00 م': 'Daily: 9:00 AM - 9:00 PM',
    'يومياً: 8:30 ص - 8:30 م': 'Daily: 8:30 AM - 8:30 PM',
    'يومياً: 8:30 ص - 8:00 م': 'Daily: 8:30 AM - 8:00 PM',
    'يومياً: 8:00 ص - 9:00 م': 'Daily: 8:00 AM - 9:00 PM',
    'يومياً: 8:30 ص - 7:00 م': 'Daily: 8:30 AM - 7:00 PM',
    'يومياً: 8:00 ص - 7:00 م': 'Daily: 8:00 AM - 7:00 PM',
    'يومياً: 8:00 ص - 7:30 م': 'Daily: 8:00 AM - 7:30 PM',
    'مفتوح على مدار 24 ساعة': 'Open 24 hours',
    'مفتوح الآن': 'Open now',
    'طوارئ 24 ساعة': '24-hour emergency',
    'الحجز ما زال ساريًا': 'Your booking is still active',
    'يمكنك إعادة التأكيد بعد': 'You can confirm again after',
    'يظل التأكيد ساريًا لمدة يومين':
        'The confirmation stays active for two days',
    'تعذر تأكيد التوجه': 'Could not confirm your visit',
    'مطلوب فصيلة O- بحالة حادّة بمستشفى السلام':
        'O- needed for a critical case at Al Salam Hospital',
    'إحصائيات الشبكة اليوم': "Today's network stats",
    'مباشر': 'Live',
    'متبرع نشط': 'Active donors',
    'حساب مسجل': 'Registered accounts',
    'مستشفى شريكة': 'Partner hospitals',
    'اختيار طريقة التبرع': 'Choose how to donate',
    'تحب تتبرع إزاي؟': 'How would you like to donate?',
    'اختار الحالات الطارئة أو التوجه إلى مستشفى وبنك دم.':
        'Choose an emergency case or visit a hospital or blood bank.',
    'الحالات الطارئة': 'Emergency cases',
    'تفاصيل الاستغاثة': 'Emergency request details',
    'الوحدات المطلوبة': 'Units needed',
    'الحالة': 'Status',
    'الأولوية': 'Priority',
    'اسم مقدم النداء': 'Requester name',
    'رقم التواصل': 'Contact number',
    'تاريخ النداء': 'Request date',
    'مقروء': 'Read',
    'إغلاق': 'Close',
    'ملاحظات': 'Notes',
    'تم تسجيل الخروج بنجاح': 'Logged out successfully',
    'مرتفع': 'High',
    'عادي': 'Normal',
    'اعرض نداءات الدم الحالية واختر حالة للمساعدة.':
        'View current blood requests and choose a case to help.',
    'إلى مستشفى أو بنك الدم': 'Hospital or blood bank',
    'اعرض المستشفيات ومواعيد بنوك الدم وأكد توجهك.':
        'View hospitals and blood bank hours, then confirm your visit.',
    'الإشعارات': 'Notifications',
    'تعذر تحميل الإشعارات. تحقق من اتصال الإنترنت.':
        'Could not load notifications. Check your internet connection.',
    'لا توجد استغاثات جديدة حاليًا.': 'No new emergency alerts right now.',
    'استغاثة طارئة — فصيلة': 'Emergency alert — blood type',
    'وحدة مطلوبة في': 'units needed at',
    'حالة مُنقذة': 'Lives saved',
    'الشاشة دي لسه تحت التطوير': 'This screen is still under development',
    // ---------- تسجيل الدخول ----------
    'أهلاً بعودتك 👋': 'Welcome back 👋',
    'سجّل دخولك إلى حياة، وكن سبباً في إنقاذ حياة':
        'Sign in to Hayat and be part of saving a life',
    'البريد الإلكتروني': 'Email',
    'كلمة المرور': 'Password',
    'أدخل بريدك الإلكتروني': 'Enter your email',
    'أدخل كلمة المرور': 'Enter your password',
    'من فضلك أدخل البريد الإلكتروني': 'Please enter your email',
    'من فضلك أدخل كلمة المرور': 'Please enter your password',
    'البريد الإلكتروني غير صحيح': 'Invalid email',
    'تذكرني على هذا الجهاز': 'Remember me on this device',
    'لن تحتاج لتسجيل الدخول مرة أخرى': "You won't need to sign in again",
    'نسيت كلمة المرور؟': 'Forgot your password?',
    'تسجيل الدخول': 'Sign in',
    'إنشاء حساب': 'Create account',
    'ليس لديك حساب؟': 'No account yet?',
    'ليس لديك حساب؟ ': 'No account yet? ',
    'لديك حساب بالفعل؟': 'Already have an account?',
    'حياة — كل قطرة تمنح أملاً جديداً': 'Hayat - every drop gives new hope',
    'الإيميل أو كلمة المرور غير صحيحة': 'Wrong email or password',
    'حدث خطأ، حاولي مرة أخرى': 'Something went wrong, try again',
    'تأكدي من اتصال الإنترنت': 'Check your internet connection',
    'اكتبي بريدك الإلكتروني أولاً': 'Type your email first',
    'تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك':
        'A password reset link was sent to your email',
    'تعذر إرسال رابط الاستعادة، تأكدي من البريد':
        'Could not send the reset link, check your email',
    // ---------- إنشاء حساب ----------
    'أهلاً بعودتك إلى حياة': 'Welcome back to Hayat',
    'مرحباً بك في عائلة حياة': 'Welcome to the Hayat family',
    'كل قطرة تمنح أملاً جديداً': 'Every drop gives new hope',
    'كل قطرة تمنح أملاً جديداً ❤️': 'Every drop gives new hope ❤️',
    'الاسم بالكامل': 'Full name',
    'اكتبي اسمك': 'Type your name',
    'رقم الهاتف': 'Phone number',
    'رقم الهاتف غير صحيح': 'Invalid phone number',
    'كلمة المرور يجب ألا تقل عن 6 أحرف':
        'Password must be at least 6 characters',
    'إنشاء الحساب والمتابعة': 'Create account and continue',
    'لا تحتاج لاختيار نوع الحساب الآن. يمكنك تحديده لاحقاً.':
        'You do not need to pick an account type now. You can choose later.',
    'البريد الإلكتروني مستخدم بالفعل': 'This email is already in use',
    'كلمة المرور ضعيفة': 'Weak password',
    'الحساب غير موجود': 'Account not found',
    'بيانات الدخول غير صحيحة': 'Wrong sign-in details',
    'تحققي من اتصال الإنترنت': 'Check your internet connection',
    'محاولات كثيرة، حاولي لاحقاً': 'Too many attempts, try again later',
    'تعذر إنشاء الحساب': 'Could not create the account',
    'تم إنشاء الحساب وحفظ بياناتك': 'Account created and your details saved',
    'تم إرسال رابط استعادة كلمة المرور': 'A password reset link was sent',
    'مشكلة في قاعدة البيانات:': 'Database problem:',
    'حدث خطأ:': 'Something went wrong:',
    // ---------- شاشة الأهلية ----------
    'التقييم الطبي المبدئي': 'Initial medical check',
    'استبيان الأهلية السريع': 'Quick eligibility check',
    'أسئلة بسيطة للتأكد من استعدادك للتبرع قبل التوجه للمستشفى.':
        'A few simple questions to check you are ready to donate before you go to the hospital.',
    '١. متى كانت آخر مرة تبرعت فيها بالدم؟':
        '1. When did you last donate blood?',
    'هذه أول مرة أتبرع فيها': 'This is my first time',
    'منذ أقل من ٣ أشهر': 'Less than 3 months ago',
    'منذ ٣ أشهر أو أكثر': '3 months ago or more',
    '٢. هل تعاني من أي أمراض مزمنة أو تتناول أدوية حاليًا؟':
        '2. Do you have any chronic illness or take any medicine now?',
    '٣. هل تشعر بصحة جيدة اليوم (لا توجد إنفلونزا أو حمى)؟':
        '3. Do you feel well today (no flu or fever)?',
    'نعم': 'Yes',
    'لا': 'No',
    'لا، الحمد لله': 'No, thank God',
    'نعم، بصحة جيدة': 'Yes, I feel well',
    'بناءً على إجاباتك، أنت مؤهل مبدئيًا للتبرع! وسيتم الفحص النهائي بالبنك.':
        'Based on your answers you are preliminarily eligible. The final check is at the blood bank.',
    'قد لا تكون مؤهلًا للتبرع حاليًا. استشر مختص بنك الدم لتقييم حالتك.':
        'You may not be eligible right now. Ask a blood bank specialist to assess you.',
    'عرض المستشفيات ومواعيد بنك الدم': 'Show hospitals and blood bank hours',
    'متابعة لاختيار طريقة التبرع': 'Continue to choose how to donate',
    // ---------- شاشة المستشفيات ----------
    'المستشفيات ومواعيد بنوك الدم': 'Hospitals and blood bank hours',
    'ابحث باسم المستشفى أو المنطقة...': 'Search by hospital or area...',
    'لا توجد مستشفيات مطابقة للبحث': 'No hospitals match your search',
    'مواعيد بنك الدم:': 'Blood bank hours:',
    'تأكيد التوجه للتبرع': 'Confirm my visit',
    'تم تأكيد التوجه للتبرع': 'Visit confirmed',
    'تم تأكيد التوجه للتبرع إلى': 'Visit confirmed at',
    // ---------- نداءات الطوارئ ----------
    'نداءات الطوارئ': 'Emergency alerts',
    'نداء طوارئ جديد': 'New emergency alert',
    'تعذر تحميل النداءات. تأكدي من صلاحيات القراءة والاتصال.':
        'Could not load the alerts. Check read permissions and your connection.',
    'لا توجد نداءات طوارئ حاليًا.': 'No emergency alerts right now.',
    'الكل': 'All',
    'مفتوح': 'Open',
    'جاري التنفيذ': 'In progress',
    'تم': 'Done',
    'ملغي': 'Cancelled',
    'عاجل': 'Urgent',
    'وحدة مطلوبة': 'units needed',
    // ---------- طلب التبرع بالدم ----------
    'طلب تبرع بالدم': 'Blood donation request',
    'أدخل بيانات الحالة بدقة ليتمكن المتبرعون القريبون من الوصول والاستجابة سريعاً.':
        'Enter the case details accurately so nearby donors can respond quickly.',
    'بيانات المريض وفصيلة الدم': 'Patient and blood type details',
    'اسم المريض': 'Patient name',
    'يرجى إدخال اسم المريض': 'Enter the patient name',
    'فصيلة الدم المطلوبة': 'Required blood type',
    'عدد الوحدات المطلوبة': 'Number of units needed',
    'أدخل عدداً صحيحاً أكبر من صفر': 'Enter a whole number greater than zero',
    'درجة الاستعجال': 'Urgency level',
    'حرج جداً': 'Critical',
    'الموقع والتواصل': 'Location and contact',
    'اختيار مستشفى أو بنك دم': 'Choose a hospital or blood bank',
    'يرجى اختيار مستشفى أو بنك دم من القائمة':
        'Choose a hospital or blood bank from the list',
    'المدينة / المنطقة': 'City / area',
    'يرجى إدخال المدينة أو المنطقة': 'Enter the city or area',
    'رقم هاتف للتواصل': 'Contact phone number',
    'يرجى إدخال رقم هاتف صحيح': 'Enter a valid phone number',
    'أوافق على إظهار الاسم ورقم الهاتف للمتبرعين لمتابعة النداء':
        'I agree to show my name and phone number to donors responding to this request',
    'ملاحظات إضافية (اختياري)': 'Additional notes (optional)',
    'إرسال طلب الدم': 'Submit blood request',
    'تأكد من مراجعة الحقول قبل الإرسال': 'Review the fields before submitting',
  };

  static String t(String arabic) {
    if (AppSettings.instance.isArabic) return arabic;
    return _en[arabic] ?? arabic;
  }
}

/// بديل [Text] للنصوص اللي بتتغير مع اللغة.
///
/// مهم: ما تستخدميش `const Text` لنص مترجم، لأن الـ const مش بيتبني تاني
/// لما اللغة تتغير.
class Tr extends StatelessWidget {
  const Tr(
    this.arabic, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.textDirection,
    this.softWrap,
  });

  final String arabic;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextDirection? textDirection;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) => Text(
    AppStrings.t(arabic),
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
    textDirection: textDirection,
    softWrap: softWrap,
  );
}
