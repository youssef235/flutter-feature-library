import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Product home screen of the demo platform.
///
/// Arabic-first (RTL) because that is the platform's primary audience. The
/// screen is host code: it reads the signed-in session from the auth
/// feature's public cubit and lists every composed feature module.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.features});

  final List<FeatureModule> features;

  static const Map<String, String> _arabicTitles = {
    'auth': 'الحسابات وتسجيل الدخول',
    'profile': 'الملف الشخصي',
    'settings': 'الإعدادات',
    'notifications': 'الإشعارات',
  };

  @override
  Widget build(BuildContext context) {
    final auth = features.whereType<AuthFeature>().firstOrNull;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الرئيسية'),
          centerTitle: true,
          actions: [
            if (auth != null)
              IconButton(
                key: const Key('home.signOut'),
                icon: const Icon(Icons.logout),
                tooltip: 'تسجيل الخروج',
                onPressed: auth.cubit.signOut,
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (auth != null)
              BlocBuilder<AuthCubit, AuthState>(
                bloc: auth.cubit,
                builder: (context, state) {
                  final session =
                      state is AuthSignedIn ? state.session : null;
                  final name = (session?.displayName.isNotEmpty ?? false)
                      ? session!.displayName
                      : (session?.email ?? '');
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'أهلًا بك${name.isEmpty ? '' : '، $name'}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'هذه منصتك. ميزات جديدة تُضاف إليها يومًا بعد يوم.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: AppSpacing.lg),
            Text('الميزات', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            for (final feature in features)
              Card(
                child: ListTile(
                  key: Key('home.feature.${feature.id}'),
                  leading: const Icon(Icons.extension),
                  title: Text(_arabicTitles[feature.id] ?? feature.title),
                  subtitle: Text(feature.id),
                  trailing: const Chip(label: Text('متاحة')),
                  onTap: () => Navigator.of(context)
                      .pushNamed(feature.initialRoute),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
