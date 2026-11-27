import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_fields.dart';

/// Name + identifier + password registration. The identifier field follows
/// the mounted [AuthConfig.identifierMode]; in `namePassword` mode the
/// username doubles as the display name, so no separate name field shows.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.config = const AuthConfig()});

  final AuthConfig config;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  late IdentifierMode _mode = widget.config.identifierMode;

  bool get _canSwitchMode =>
      widget.config.identifierMode == IdentifierMode.email ||
      widget.config.identifierMode == IdentifierMode.phone;

  @override
  void dispose() {
    _name.dispose();
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // Navigation on success belongs to the host: it listens for
    // `UserSignedIn` on the event bus and replaces the whole stack. The
    // screen must not pop itself - whether the host's listener runs before
    // or after this await resumes, a pop here could remove the wrong route.
    final name = _mode == IdentifierMode.namePassword
        ? _identifier.text
        : _name.text;
    await context.read<AuthCubit>().register(
      name,
      _identifier.text,
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final namePasswordMode = _mode == IdentifierMode.namePassword;
    final app = widget.config.appName;
    return AuthShell(
      appName: app,
      switchKey: const Key('auth.toLogin'),
      switchPrompt: 'عندك حساب؟',
      switchAction: 'سجّل الدخول',
      onSwitch: () => Navigator.of(context).maybePop(),
      notes: app != null
          ? const [(Icons.shield_outlined, 'بياناتك مشفّرة')]
          : const [
              (Icons.shield_outlined, 'بياناتك مشفّرة'),
              (Icons.schedule, 'أول تطبيق خلال دقائق'),
              (Icons.check, 'بدون بطاقة ائتمان'),
            ],
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final submitting = state is AuthSubmitting;
          final error = state is AuthSignedOut ? state.errorMessage : null;
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeading(
                  title: 'أنشئ حسابك',
                  gradientWord: app == null ? 'مجانًا' : 'الآن',
                  subtitle: app == null
                      ? 'دقيقة واحدة وتبدأ تبني أول تطبيق — بدون بطاقة ائتمان'
                      : 'دقيقة واحدة وتبدأ تستخدم $app',
                ),
                if (_canSwitchMode) ...[
                  GlassSegmented(
                    roomy: true,
                    labels: const ['بالإيميل', 'بالموبايل'],
                    index: _mode == IdentifierMode.email ? 0 : 1,
                    onChanged: (i) => setState(
                      () => _mode = i == 0
                          ? IdentifierMode.email
                          : IdentifierMode.phone,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (!namePasswordMode)
                  GlassField(
                    roomy: true,
                    fieldKey: const Key('auth.name'),
                    label: 'الاسم',
                    hint: 'يوسف نادر',
                    icon: Icons.person_outline,
                    controller: _name,
                    validator: (value) =>
                        (value?.trim().isEmpty ?? true) ? 'الاسم مطلوب' : null,
                  ),
                AuthIdentifierField(mode: _mode, controller: _identifier),
                AuthPasswordField(
                  fieldKey: const Key('auth.password'),
                  controller: _password,
                  validator: (value) =>
                      (value ?? '').length < 8 ? '٨ حروف على الأقل' : null,
                ),
                if (error != null) AuthErrorBanner(message: error),
                AuthSubmitButton(
                  label: app == null
                      ? 'إنشاء الحساب وبدء البناء ←'
                      : 'إنشاء الحساب ←',
                  submitting: submitting,
                  onPressed: _submit,
                ),
                if (widget.config.socialLogin)
                  SocialSignInSection(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('الدخول بالحسابات الاجتماعية قريبًا.'),
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'بإنشاء الحساب أنت توافق على '),
                      TextSpan(
                        text: 'شروط الاستخدام',
                        style: TextStyle(
                          color: Midnight.label,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: ' و'),
                      TextSpan(
                        text: 'سياسة الخصوصية',
                        style: TextStyle(
                          color: Midnight.label,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Midnight.muted,
                    fontSize: 10.5,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
