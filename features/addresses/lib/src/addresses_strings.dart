import 'package:app_core/app_core.dart';

/// The words the saved-addresses screens draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class AddressesStrings {
  const AddressesStrings({
    required this.title,
    required this.savedTitle,
    required this.empty,
    required this.addNew,
    required this.defaultBadge,
    required this.phoneTpl,
    required this.makeDefault,
    required this.edit,
    required this.delete,
    required this.saveFailed,
    required this.loadFailed,
    required this.editTitle,
    required this.city,
    required this.labelField,
    required this.detailsField,
    required this.fillHint,
    required this.cancel,
    required this.save,
    required this.deleteTitle,
    required this.deleteBodyTpl,
    required this.notFound,
    required this.limitReached,
  });

  final String title;

  /// The screen's own title when the host passes none.
  final String savedTitle;
  final String empty;
  final String addNew;
  final String defaultBadge;
  final String phoneTpl;
  final String makeDefault;
  final String edit;
  final String delete;
  final String saveFailed;

  /// A load that ended in something we did not expect. The screen used to
  /// stay on its spinner for this, with no way out (31 Dec 2026).
  final String loadFailed;
  final String editTitle;
  final String city;
  final String labelField;
  final String detailsField;
  final String fillHint;
  final String cancel;
  final String save;
  final String deleteTitle;
  final String deleteBodyTpl;
  final String notFound;
  final String limitReached;

  /// The strings for the app's own language.
  static AddressesStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String phone(String p) => phoneTpl.replaceAll('{p}', p);
  String deleteBody(String name) =>
      deleteBodyTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));

  static const AddressesStrings ar = AddressesStrings(
    title: 'العناوين المحفوظة',
    savedTitle: 'العناوين المحفوظة',
    empty: 'لا توجد عناوين محفوظة بعد',
    addNew: 'إضافة عنوان جديد',
    defaultBadge: 'الافتراضي',
    phoneTpl: 'موبايل: {p}',
    makeDefault: 'تعيين كافتراضي',
    edit: 'تعديل',
    delete: 'حذف',
    saveFailed: 'تعذّر حفظ العنوان. جرّب مجددًا.',
    loadFailed: 'تعذّر جلب العناوين. جرّب مجددًا.',
    editTitle: 'تعديل العنوان',
    city: 'المدينة',
    labelField: 'اسم العنوان',
    detailsField: 'العنوان بالتفصيل',
    fillHint: 'اكتب اسم العنوان والعنوان بالتفصيل لتتمكن من الحفظ',
    cancel: 'إلغاء',
    save: 'حفظ',
    deleteTitle: 'حذف العنوان',
    deleteBodyTpl: 'هل أنت متأكد من حذف "{name}"؟',
    notFound: 'هذا العنوان غير موجود',
    limitReached: 'وصلت للحد الأقصى من العناوين المحفوظة',
  );

  static const AddressesStrings en = AddressesStrings(
    title: 'Saved addresses',
    savedTitle: 'Saved addresses',
    empty: 'No saved addresses yet',
    addNew: 'Add a new address',
    defaultBadge: 'Default',
    phoneTpl: 'Mobile: {p}',
    makeDefault: 'Set as default',
    edit: 'Edit',
    delete: 'Delete',
    saveFailed: 'We could not save the address. Try again.',
    loadFailed: 'We could not load your addresses. Try again.',
    editTitle: 'Edit the address',
    city: 'City',
    labelField: 'Address name',
    detailsField: 'The address in detail',
    fillHint: 'Write the address name and the details so it can be saved',
    cancel: 'Cancel',
    save: 'Save',
    deleteTitle: 'Delete the address',
    deleteBodyTpl: 'Delete "{name}" for good?',
    notFound: 'That address does not exist',
    limitReached: 'You have reached the most saved addresses allowed',
  );
}
