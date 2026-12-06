import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../apps_store.dart';
import '../payments_setup.dart';
import 'page_frame.dart';

/// The owner's own account: the details that belong to the person, not to one
/// app. The Paymob keys live here because the server keys them by user id.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.store});

  final AppsStore store;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'الحساب',
    children: [
      const SizedBox(height: 4),
      Text(
        'دي بياناتك انت في المنصة، مش بيانات تطبيق معيّن. '
        'أي حاجة هنا بتتطبق على كل تطبيقاتك.',
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12.5,
          height: 1.7,
          color: Midnight.muted,
        ),
      ),
      const SizedBox(height: 14),
      PaymobSetupCard(store: store),
    ],
  );
}
