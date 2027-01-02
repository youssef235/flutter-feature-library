import 'package:app_core/app_core.dart';
import 'domain/repositories/auth_repository.dart';

/// The words the sign-in, sign-up and password screens draw, in the app's own
/// language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class AuthStrings {
  const AuthStrings({
    this.isArabic = true,
    required this.loginTitle,
    required this.loginSubtitleOwner,
    required this.loginSubtitleAppTpl,
    required this.byEmail,
    required this.byPhone,
    required this.rememberMe,
    required this.forgotPassword,
    required this.signIn,
    required this.loginSwitchPrompt,
    required this.loginSwitchAction,
    required this.secureNote,
    required this.socialSoon,
    required this.registerTitleOwner,
    required this.registerTitleApp,
    required this.registerSubtitleOwner,
    required this.registerSubtitleAppTpl,
    required this.registerSwitchPrompt,
    required this.registerSwitchAction,
    required this.dataEncrypted,
    required this.firstAppMinutes,
    required this.noCreditCard,
    required this.nameLabel,
    required this.nameHint,
    required this.nameRequired,
    required this.createAndBuild,
    required this.createAccount,
    required this.agreePrefix,
    required this.terms,
    required this.andWord,
    required this.privacy,
    required this.forgotTitle,
    required this.forgotSubtitle,
    required this.forgotSwitchPrompt,
    required this.forgotSwitchAction,
    required this.codeTitle,
    required this.codeBodyTpl,
    required this.requestSent,
    required this.codeLabel,
    required this.codeHint,
    required this.codeRequired,
    required this.newPassword,
    required this.doneTitle,
    required this.doneBody,
    required this.sendCode,
    required this.changePassword,
    required this.backToLogin,
    required this.emailRequired,
    required this.emailInvalid,
    required this.phoneInvalid,
    required this.atLeast3,
    required this.emailLabel,
    required this.phoneLabel,
    required this.usernameLabel,
    required this.identifierLabel,
    required this.countryCode,
    required this.countriesTpl,
    required this.countrySearchHint,
    required this.noCountry,
    required this.passwordLabel,
    required this.passwordRequired,
    required this.atLeast8,
    required this.orContinueWith,
    required this.initialFallback,
    required this.codeWrong,
    required this.weakPassword,
    required this.requestNotFound,
    required this.tooManyTries,
    required this.resetRequestMissing,
    required this.resetCodeWrong,
    required this.passwordTooShort,
  });

  /// A reset asked for an address that never asked for one.
  final String resetRequestMissing;

  /// The reset code did not match.
  final String resetCodeWrong;

  /// A password shorter than the server accepts.
  final String passwordTooShort;

  final String loginTitle;
  final String loginSubtitleOwner;
  final String loginSubtitleAppTpl;
  final String byEmail;
  final String byPhone;
  final String rememberMe;
  final String forgotPassword;
  final String signIn;
  final String loginSwitchPrompt;
  final String loginSwitchAction;
  final String secureNote;
  final String socialSoon;
  final String registerTitleOwner;
  final String registerTitleApp;
  final String registerSubtitleOwner;
  final String registerSubtitleAppTpl;
  final String registerSwitchPrompt;
  final String registerSwitchAction;
  final String dataEncrypted;
  final String firstAppMinutes;
  final String noCreditCard;
  final String nameLabel;
  final String nameHint;
  final String nameRequired;
  final String createAndBuild;
  final String createAccount;
  final String agreePrefix;
  final String terms;
  final String andWord;
  final String privacy;
  final String forgotTitle;
  final String forgotSubtitle;
  final String forgotSwitchPrompt;
  final String forgotSwitchAction;
  final String codeTitle;
  final String codeBodyTpl;
  final String requestSent;
  final String codeLabel;
  final String codeHint;
  final String codeRequired;
  final String newPassword;
  final String doneTitle;
  final String doneBody;
  final String sendCode;
  final String changePassword;
  final String backToLogin;
  final String emailRequired;
  final String emailInvalid;
  final String phoneInvalid;
  final String atLeast3;
  final String emailLabel;
  final String phoneLabel;
  final String usernameLabel;
  final String identifierLabel;
  final String countryCode;
  final String countriesTpl;
  final String countrySearchHint;
  final String noCountry;
  final String passwordLabel;
  final String passwordRequired;
  final String atLeast8;
  final String orContinueWith;
  final String initialFallback;
  final String codeWrong;
  final String weakPassword;
  final String requestNotFound;
  final String tooManyTries;

  /// Whether these words are Arabic; the digits follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static AuthStrings get forAppLanguage => AppMoney.language.isArabic ? ar : en;

  /// «سجّل الدخول لمتابعة حسابك في X» / «Sign in to your account on X».
  String loginSubtitle(String? app) => app == null
      ? loginSubtitleOwner
      : loginSubtitleAppTpl.replaceAll('{app}', app);

  /// «دقيقة واحدة وتبدأ تستخدم X» / «One minute and you start using X».
  String registerSubtitle(String? app) => app == null
      ? registerSubtitleOwner
      : registerSubtitleAppTpl.replaceAll('{app}', app);

  /// «لو X مسجّل عندنا، …» / «If X is registered with us, …».
  String codeBody(String email) => codeBodyTpl.replaceAll('{email}', email);

  /// «١٨٤ دولة» / «184 countries».
  String countries(String n) => AppMoney.oneCount(
    countriesTpl.replaceAll('{n}', AppMoney.digits(n)),
  );

  static const AuthStrings ar = AuthStrings(
    loginTitle: 'أهلًا بعودتك',
    loginSubtitleOwner: 'سجّل الدخول لمتابعة تطبيقاتك وبناءاتك',
    loginSubtitleAppTpl: 'سجّل الدخول لمتابعة حسابك في {app}',
    byEmail: 'بالإيميل',
    byPhone: 'بالموبايل',
    rememberMe: 'تذكّرني',
    forgotPassword: 'نسيت كلمة المرور؟',
    signIn: 'تسجيل الدخول ←',
    loginSwitchPrompt: 'ليس لديك حساب؟',
    loginSwitchAction: 'أنشئ حسابًا',
    secureNote: 'جلسة آمنة ومشفّرة',
    socialSoon: 'الدخول بالحسابات الاجتماعية قريبًا.',
    registerTitleOwner: 'أنشئ حسابك مجانًا',
    registerTitleApp: 'أنشئ حسابك الآن',
    registerSubtitleOwner:
        'دقيقة واحدة وتبدأ تبني أول تطبيق — بدون بطاقة ائتمان',
    registerSubtitleAppTpl: 'دقيقة واحدة وتبدأ تستخدم {app}',
    registerSwitchPrompt: 'لديك حساب؟',
    registerSwitchAction: 'سجّل الدخول',
    dataEncrypted: 'بياناتك مشفّرة',
    firstAppMinutes: 'أول تطبيق خلال دقائق',
    noCreditCard: 'بدون بطاقة ائتمان',
    nameLabel: 'الاسم',
    nameHint: 'يوسف نادر',
    nameRequired: 'الاسم مطلوب',
    createAndBuild: 'إنشاء الحساب وبدء البناء ←',
    createAccount: 'إنشاء الحساب ←',
    agreePrefix: 'بإنشاء الحساب أنت توافق على ',
    terms: 'شروط الاستخدام',
    andWord: ' و',
    privacy: 'سياسة الخصوصية',
    forgotTitle: 'نسيت كلمة المرور؟',
    forgotSubtitle:
        'اكتب إيميلك، وصاحب التطبيق يبعتلك كود تغيّر بيه كلمة المرور.',
    forgotSwitchPrompt: 'فاكر كلمة المرور؟',
    forgotSwitchAction: 'سجّل دخولك',
    codeTitle: 'الكود وكلمة المرور الجديدة',
    codeBodyTpl:
        'إذا كان {email} مسجلًا لدينا، فسيصلك من صاحب التطبيق رمز. اكتبه هنا مع كلمة المرور الجديدة.',
    requestSent: 'وصل طلبك إلى المتجر، وسيصلك رمز منهم.',
    codeLabel: 'الكود',
    codeHint: '١٢٣٤٥٦',
    codeRequired: 'الكود مطلوب',
    newPassword: 'كلمة المرور الجديدة',
    doneTitle: 'تم تغيير كلمة المرور',
    doneBody:
        'كل الأجهزة التي كانت مسجّلة بالكلمة القديمة خرجت. سجّل دخولك بالكلمة الجديدة.',
    sendCode: 'ابعت الكود ←',
    changePassword: 'غيّر كلمة المرور ←',
    backToLogin: 'رجوع لتسجيل الدخول',
    emailRequired: 'الإيميل مطلوب',
    emailInvalid: 'اكتب إيميل صحيح',
    phoneInvalid: 'اكتب رقم موبايل صحيح',
    atLeast3: '٣ حروف على الأقل',
    emailLabel: 'الإيميل',
    phoneLabel: 'رقم الموبايل',
    usernameLabel: 'اسم المستخدم',
    identifierLabel: 'المعرّف',
    countryCode: 'كود الدولة',
    countriesTpl: '{n} دولة',
    countrySearchHint: 'دوّر على الدولة أو الكود',
    noCountry: 'لا توجد دولة بهذا الاسم أو الرمز',
    passwordLabel: 'كلمة المرور',
    passwordRequired: 'كلمة المرور مطلوبة',
    atLeast8: '٨ حروف على الأقل',
    orContinueWith: 'أو تابع بـ',
    initialFallback: 'ب',
    codeWrong: 'الكود غلط أو انتهت صلاحيته. اطلب كود جديد من صاحب التطبيق.',
    weakPassword: 'كلمة المرور ٨ حروف على الأقل.',
    requestNotFound: 'لا يوجد طلب استعادة لهذا البريد.',
    tooManyTries: 'حاولت مرات كثيرة. انتظر قليلًا وجرّب مجددًا.',
    resetRequestMissing: 'لا يوجد طلب لاستعادة هذا البريد.',
    resetCodeWrong: 'الكود غلط أو انتهت صلاحيته. اطلب كود جديد من صاحب التطبيق.',
    passwordTooShort: 'كلمة المرور ٨ حروف على الأقل.',
  );

  static const AuthStrings en = AuthStrings(
    isArabic: false,
    loginTitle: 'Welcome back',
    loginSubtitleOwner: 'Sign in to follow your apps and builds',
    loginSubtitleAppTpl: 'Sign in to your account on {app}',
    byEmail: 'By email',
    byPhone: 'By phone',
    rememberMe: 'Remember me',
    forgotPassword: 'Forgot your password?',
    signIn: 'Sign in →',
    loginSwitchPrompt: 'No account yet?',
    loginSwitchAction: 'Create one',
    secureNote: 'A safe, encrypted session',
    socialSoon: 'Signing in with social accounts is coming soon.',
    registerTitleOwner: 'Create your account free',
    registerTitleApp: 'Create your account now',
    registerSubtitleOwner:
        'One minute and you start building your first app — no credit card',
    registerSubtitleAppTpl: 'One minute and you start using {app}',
    registerSwitchPrompt: 'Already have an account?',
    registerSwitchAction: 'Sign in',
    dataEncrypted: 'Your data is encrypted',
    firstAppMinutes: 'Your first app in minutes',
    noCreditCard: 'No credit card',
    nameLabel: 'Name',
    nameHint: 'Youssef Nader',
    nameRequired: 'Your name is required',
    createAndBuild: 'Create the account and start building →',
    createAccount: 'Create the account →',
    agreePrefix: 'By creating an account you agree to ',
    terms: 'the terms of use',
    andWord: ' and ',
    privacy: 'the privacy policy',
    forgotTitle: 'Forgot your password?',
    forgotSubtitle:
        'Write your email, and the app owner sends you a code to change it with.',
    forgotSwitchPrompt: 'Remember your password?',
    forgotSwitchAction: 'Sign in',
    codeTitle: 'The code and the new password',
    codeBodyTpl:
        'If {email} is registered with us, the app owner gets you a code. Write it here with the new password.',
    requestSent: 'Your request reached the store; the code comes from them.',
    codeLabel: 'Code',
    codeHint: '123456',
    codeRequired: 'The code is required',
    newPassword: 'The new password',
    doneTitle: 'The password was changed',
    doneBody:
        'Every device signed in with the old password is out. Sign in with the new one.',
    sendCode: 'Send the code →',
    changePassword: 'Change the password →',
    backToLogin: 'Back to signing in',
    emailRequired: 'Your email is required',
    emailInvalid: 'Write a valid email',
    phoneInvalid: 'Write a valid phone number',
    atLeast3: 'At least 3 letters',
    emailLabel: 'Email',
    phoneLabel: 'Phone number',
    usernameLabel: 'Username',
    identifierLabel: 'Identifier',
    countryCode: 'Country code',
    countriesTpl: '{n} countries',
    countrySearchHint: 'Look for the country or the code',
    noCountry: 'No country has that name or code',
    passwordLabel: 'Password',
    passwordRequired: 'Your password is required',
    atLeast8: 'At least 8 letters',
    orContinueWith: 'Or continue with',
    initialFallback: 'B',
    codeWrong:
        'The code is wrong or has expired. Ask the app owner for a new one.',
    weakPassword: 'The password needs at least 8 letters.',
    requestNotFound: 'There is no recovery request for that email.',
    tooManyTries: 'Too many tries. Wait a bit and try again.',
    resetRequestMissing: 'No reset was asked for this email.',
    resetCodeWrong: 'That code is wrong or expired. Ask the app owner for a new one.',
    passwordTooShort: 'A password is 8 characters or more.',
  );
}

/// The customer's words for a failure the repository reported. Arabic keeps
/// the repository's own sentence, letter for letter; an English app reads the
/// one the failure's code names. A failure with no code is the server's own
/// sentence and stays as it came.
String authFailureText(AuthException e) {
  if (AppMoney.language.isArabic) return e.message;
  final s = AuthStrings.forAppLanguage;
  return switch (e.code) {
    'reset_missing' => s.resetRequestMissing,
    'reset_code_wrong' => s.resetCodeWrong,
    'password_too_short' => s.passwordTooShort,
    _ => e.message,
  };
}
