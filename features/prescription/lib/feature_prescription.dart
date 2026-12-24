/// The prescription feature: a customer sends a photo of a prescription on
/// their order, and the app owner reads it from the dashboard. The image is
/// always bytes behind an authenticated route — never a URL.
library;

export 'src/data/repositories/fake_prescription_repository.dart';
export 'src/data/repositories/spring_boot_prescription_repository.dart';
export 'src/domain/entities/prescription.dart';
export 'src/domain/repositories/prescription_repository.dart';
export 'src/presentation/cubit/prescription_cubit.dart';
export 'src/prescription_feature.dart';
export 'src/prescription_strings.dart';
export 'src/presentation/screens/prescription_upload_screen.dart';
export 'src/presentation/widgets/prescription_entry_card.dart';
