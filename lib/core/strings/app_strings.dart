import 'package:flutter/widgets.dart';

import '../app_settings.dart';

/// نصوص التطبيق بالعربي، والترجمة الإنجليزية جنبها.
///
/// لو عايزة تترجمي نص جديد: ضيفيه هنا مرة واحدة، وفي الشاشة استخدمي [Tr]
/// أو [AppStrings.t].
abstract final class AppStrings {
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
    'صفحة الحساب لسه تحت التطوير': 'The account screen is still under development',
    // ---------- شاشة البداية ----------
    'حــيـاة': 'Hayat',
    'شبكة الطوارئ والتبرع بالدم الذكية': 'The smart emergency and blood donation network',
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
    'مطلوب فصيلة O- بحالة حادّة بمستشفى السلام':
        'O- needed for a critical case at Al Salam Hospital',
    'إحصائيات الشبكة اليوم': "Today's network stats",
    'مباشر': 'Live',
    'متبرع نشط': 'Active donors',
    'مستشفى شريكة': 'Partner hospitals',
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
    'كلمة المرور يجب ألا تقل عن 6 أحرف': 'Password must be at least 6 characters',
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
    '١. متى كانت آخر مرة تبرعت فيها بالدم؟': '1. When did you last donate blood?',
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
