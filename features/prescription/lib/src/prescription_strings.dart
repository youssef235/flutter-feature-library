import 'package:app_core/app_core.dart';

/// The words the prescription screens draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class PrescriptionStrings {
  const PrescriptionStrings({
    required this.uploadTitle,
    required this.uploadBodyTpl,
    required this.sent,
    required this.uploadAgain,
    required this.uploadPhoto,
    required this.entryTitle,
    required this.entryWithOrder,
    required this.entryNoOrder,
    required this.entryActionUpload,
    required this.entryActionOrders,
    required this.noOrderTitle,
    required this.noOrderBody,
    required this.noPickerTitle,
    required this.noPickerBody,
    required this.fileType,
    required this.emptyFile,
    required this.tooBig,
    required this.uploadUnavailable,
    required this.readUnavailable,
    required this.orderMissing,
    required this.noPrescription,
    required this.notYourOrder,
    required this.notAllowed,
    required this.sessionMismatch,
    required this.badFile,
    required this.fileTooBig,
    required this.orderIncomplete,
    required this.generic,
  });

  final String uploadTitle;
  final String uploadBodyTpl;
  final String sent;
  final String uploadAgain;
  final String uploadPhoto;
  final String entryTitle;
  final String entryWithOrder;
  final String entryNoOrder;
  final String entryActionUpload;
  final String entryActionOrders;
  final String noOrderTitle;
  final String noOrderBody;
  final String noPickerTitle;
  final String noPickerBody;
  final String fileType;
  final String emptyFile;
  final String tooBig;
  final String uploadUnavailable;
  final String readUnavailable;
  final String orderMissing;
  final String noPrescription;
  final String notYourOrder;
  final String notAllowed;
  final String sessionMismatch;
  final String badFile;
  final String fileTooBig;
  final String orderIncomplete;
  final String generic;

  /// The strings for the app's own language.
  static PrescriptionStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// The upload line, with the order number in it.
  String uploadBody(String number) =>
      uploadBodyTpl.replaceAll('{number}', number);

  static const PrescriptionStrings ar = PrescriptionStrings(
    uploadTitle: 'صورة الروشتة',
    uploadBodyTpl:
        'ارفع صورة واضحة للروشتة على الطلب {number}، وسيراها الصيدلي ويجهّز الطلب.',
    sent: 'الروشتة وصلت للصيدلي.',
    uploadAgain: 'ارفع صورة تانية',
    uploadPhoto: 'ارفع صورة الروشتة',
    entryTitle: 'ارفع روشتة',
    entryWithOrder: 'صوّر الروشتة وابعتها على طلبك، والصيدلية تجهّزها.',
    entryNoOrder:
        'لا يوجد طلب بعد. أنشئ طلبًا من المتجر أولًا، ثم ارفع الروشتة عليه.',
    entryActionUpload: 'ارفع',
    entryActionOrders: 'طلباتي',
    noOrderTitle: 'افتح الشاشة من الطلب',
    noOrderBody:
        'تُرفع صورة الروشتة من داخل الطلب نفسه، لتُربط بالطلب الصحيح.',
    noPickerTitle: 'رفع الصور غير متاح في هذه النسخة',
    noPickerBody:
        'بُني هذا التطبيق دون اختيار الصور، فلا توجد طريقة لرفع الروشتة منه. اطلب من صاحب المتجر نسخة تدعم الرفع.',
    fileType: 'الملف لازم يكون صورة (JPG أو PNG أو WEBP).',
    emptyFile: 'الملف فاضي.',
    tooBig: 'الصورة أكبر من ١٠ ميجا. صوّرها أوضح وأصغر.',
    uploadUnavailable: 'الرفع غير متاح في هذه النسخة من التطبيق.',
    readUnavailable: 'قراءة الروشتة غير متاحة في هذه النسخة من التطبيق.',
    orderMissing: 'الطلب غير موجود. حدّث الصفحة وجرّب مجددًا.',
    noPrescription: 'لا توجد روشتة على هذا الطلب.',
    notYourOrder: 'هذا الطلب ليس لك.',
    notAllowed: 'غير مسموح لك بعرض هذه الطلبات.',
    sessionMismatch: 'هذه الجلسة لا تناسب هذا الطلب. سجّل دخولك مجددًا.',
    badFile:
        'الملف لازم يكون صورة (JPG أو PNG أو GIF أو WEBP أو HEIC)، وأقل من ١٠ ميجا.',
    fileTooBig: 'الصورة كبيرة على الرفع. صوّرها بجودة أقل وجرّب مجددًا.',
    orderIncomplete: 'الطلب ناقص شيئًا. حدّث الصفحة وجرّب مجددًا.',
    generic: 'لا يمكننا المتابعة الآن. جرّب مجددًا.',
  );

  static const PrescriptionStrings en = PrescriptionStrings(
    uploadTitle: 'The prescription photo',
    uploadBodyTpl:
        'Upload a clear photo of the prescription on order {number}, and the pharmacist sees it and prepares the order.',
    sent: 'The prescription reached the pharmacist.',
    uploadAgain: 'Upload another photo',
    uploadPhoto: 'Upload the prescription photo',
    entryTitle: 'Upload a prescription',
    entryWithOrder:
        'Photograph the prescription and send it on your order, and the pharmacy prepares it.',
    entryNoOrder:
        'No order yet. Place one from the store first, then upload the prescription on it.',
    entryActionUpload: 'Upload',
    entryActionOrders: 'My orders',
    noOrderTitle: 'Open this screen from the order',
    noOrderBody:
        'The prescription photo is uploaded from inside the order itself, so it lands on the right order.',
    noPickerTitle: 'Photo upload is not available in this build',
    noPickerBody:
        'This app was built without an image picker, so there is no way to upload the prescription from it. Ask the store owner for a build that has upload.',
    fileType: 'The file has to be an image (JPG, PNG or WEBP).',
    emptyFile: 'The file is empty.',
    tooBig: 'The photo is bigger than 10 MB. Take a clearer, smaller one.',
    uploadUnavailable: 'Upload is not available in this build of the app.',
    readUnavailable:
        'Reading the prescription is not available in this build of the app.',
    orderMissing: 'That order is not there. Refresh the page and try again.',
    noPrescription: 'There is no prescription on that order.',
    notYourOrder: 'That order is not yours.',
    notAllowed: 'You are not allowed to see those orders.',
    sessionMismatch: 'This session does not fit that order. Sign in again.',
    badFile:
        'The file has to be an image (JPG, PNG, GIF, WEBP or HEIC), under 10 MB.',
    fileTooBig:
        'The photo is too big to upload. Take it at a lower quality and try again.',
    orderIncomplete:
        'The order is missing something. Refresh the page and try again.',
    generic: 'We cannot finish right now. Try again.',
  );
}
