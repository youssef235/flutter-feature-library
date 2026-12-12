import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../apps_store.dart';
import '../payments_setup.dart';
import '../ui/dash/shell.dart';
import '../ui/dash/template_page.dart';

/// The owner's own account: the details that belong to the person, not to one
/// app. The Paymob keys live here because the server keys them by user id.
///
/// Drawn inside the dashboard shell, so the sidebar stays put and the crumb
/// says where you are.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.store, required this.features});

  final AppsStore store;
  final List<FeatureModule> features;

  @override
  Widget build(BuildContext context) {
    final auth = features.whereType<AuthFeature>().firstOrNull;
    final t = Dash.of(context);
    return BlocBuilder<AuthCubit, AuthState>(
      bloc: auth?.cubit,
      builder: (context, state) {
        final session = state is AuthSignedIn ? state.session : null;
        final name = (session?.displayName.isNotEmpty ?? false)
            ? session!.displayName
            : (session?.email ?? '');
        return DashShell(
          name: name,
          crumbs: const ['لوحة التحكم', 'حسابي'],
          active: 'account',
          store: store,
          onNewApp: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  DashTemplatePage(features: features, store: store),
            ),
          ),
          onHome: () => Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/home', (_) => false),
          onApps: () => Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/apps', (_) => false),
          // This page is the account: its own rail item has nowhere to go.
          onAccount: () {},
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('حسابي', style: t.a(30)),
              const SizedBox(height: 10),
              Text(
                'دي بياناتك انت في المنصة، مش بيانات تطبيق معيّن. '
                'أي حاجة هنا بتتطبق على كل تطبيقاتك.',
                style: t.p(12.5, FontWeight.w400, t.muted),
              ),
              const SizedBox(height: 22),
              PaymobSetupCard(store: store),
            ],
          ),
        );
      },
    );
  }
}
