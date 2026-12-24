import 'package:app_core/app_core.dart';

/// The words the profile screens draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class ProfileStrings {
  const ProfileStrings({
    required this.title,
    required this.editTitle,
    required this.error,
    required this.name,
    required this.nameHint,
    required this.nameRequired,
    required this.phone,
    required this.phoneHint,
    required this.bio,
    required this.bioHint,
    required this.save,
    required this.addPhone,
    required this.addBio,
    required this.noPhoneYet,
    required this.noBioYet,
    required this.editProfile,
    required this.signOut,
    required this.add,
    required this.noName,
  });

  final String title;
  final String editTitle;
  final String error;
  final String name;
  final String nameHint;
  final String nameRequired;
  final String phone;
  final String phoneHint;
  final String bio;
  final String bioHint;
  final String save;
  final String addPhone;
  final String addBio;
  final String noPhoneYet;
  final String noBioYet;
  final String editProfile;
  final String signOut;
  final String add;
  final String noName;

  /// The strings for the app's own language.
  static ProfileStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  static const ProfileStrings ar = ProfileStrings(
    title: 'الملف الشخصي',
    editTitle: 'تعديل الملف الشخصي',
    error: 'حصل خطأ. جرّب مرة تانية.',
    name: 'الاسم',
    nameHint: 'اسمك كما يظهر للعملاء',
    nameRequired: 'الاسم مطلوب',
    phone: 'رقم الهاتف',
    phoneHint: 'أضف رقم هاتفك',
    bio: 'نبذة',
    bioHint: 'اكتب سطرين عنك',
    save: 'حفظ',
    addPhone: 'أضف رقم موبايل',
    addBio: 'أضف نبذة',
    noPhoneYet: 'لم تضف رقم هاتف بعد',
    noBioYet: 'لم تكتب نبذة بعد',
    editProfile: 'تعديل الملف الشخصي',
    signOut: 'تسجيل الخروج',
    add: 'أضف',
    noName: 'مستخدم بدون اسم',
  );

  static const ProfileStrings en = ProfileStrings(
    title: 'Profile',
    editTitle: 'Edit the profile',
    error: 'Something went wrong. Try again.',
    name: 'Name',
    nameHint: 'Your name as customers see it',
    nameRequired: 'The name is required',
    phone: 'Phone number',
    phoneHint: 'Add your phone number',
    bio: 'About',
    bioHint: 'Write a couple of lines about yourself',
    save: 'Save',
    addPhone: 'Add a mobile number',
    addBio: 'Add an about line',
    noPhoneYet: 'You have not added a phone number yet',
    noBioYet: 'You have not written an about line yet',
    editProfile: 'Edit the profile',
    signOut: 'Sign out',
    add: 'Add',
    noName: 'A user with no name',
  );
}
