import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth_config.dart';
import '../../auth_feature.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_fields.dart';

/// Identifier + password login, shaped by the mounted [AuthConfig]:
/// the identifier field follows `identifierMode`, and the social section
/// appears only when `socialLogin` is enabled (or the mode itself is
/// social). Navigation after a successful sign-in belongs to the host app,
/// which listens for `UserSignedIn` on the event bus.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.config = const AuthConfig()});

  final AuthConfig config;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  late IdentifierMode _mode = widget.config.identifierMode;
  bool _remember = true;

  bool get _canSwitchMode =>
      widget.config.identifierMode == IdentifierMode.email ||
      widget.config.identifierMode == IdentifierMode.phone;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().signIn(_identifier.text, _password.text);
  }

  void _socialNotAvailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('الدخول بالحسابات الاجتماعية قريبًا.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final socialOnly = widget.config.identifierMode == IdentifierMode.social;
    final app = widget.config.appName;
    return AuthShell(
      appName: app,
      switchKey: const Key('auth.toRegister'),
      switchPrompt: 'ليس عندك حساب؟',
      switchAction: 'أنشئ حسابًا',
      onSwitch: () =>
          Navigator.of(context).pushNamed(AuthFeature.registerRoute),
      notes: const [(Icons.shield_outlined, 'جلسة آمنة ومشفّرة')],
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
                  title: 'أهلًا بعودتك',
                  subtitle: app == null
                      ? 'سجّل الدخول لمتابعة تطبيقاتك وبناءاتك'
                      : 'سجّل الدخول لمتابعة حسابك في $app',
                ),
                if (!socialOnly) ...[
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
                  AuthIdentifierField(mode: _mode, controller: _identifier),
                  AuthPasswordField(
                    fieldKey: const Key('auth.password'),
                    controller: _password,
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _remember = !_remember),
                        child: Row(
                          children: [
                            Container(
                              width: 17,
                              height: 17,
                              decoration: BoxDecoration(
                                gradient: _remember ? authTint.gradient : null,
                                borderRadius: BorderRadius.circular(5),
                                border: _remember
                                    ? null
                                    : Border.all(color: Midnight.line),
                              ),
                              child: _remember
                                  ? Icon(
                                      Icons.check,
                                      size: 12,
                                      color: authTint.ink,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'تذكّرني',
                              style: TextStyle(
                                color: Midnight.label,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'نسيت كلمة المرور؟',
                        style: TextStyle(
                          color: authTint.acc,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
                if (error != null) AuthErrorBanner(message: error),
                const SizedBox(height: 14),
                if (!socialOnly)
                  AuthSubmitButton(
                    label: 'تسجيل الدخول ←',
                    submitting: submitting,
                    onPressed: _submit,
                  ),
                if (widget.config.socialLogin || socialOnly)
                  SocialSignInSection(onPressed: _socialNotAvailable),
                const SizedBox(height: 18),
                GestureDetector(
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AuthFeature.registerRoute),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'جديد على ${app ?? 'بَنّاء'}؟ ',
                          style: TextStyle(color: Midnight.muted),
                        ),
                        TextSpan(
                          text: app == null
                              ? 'أنشئ حسابك مجانًا'
                              : 'أنشئ حسابك',
                          style: TextStyle(
                            color: authTint.acc,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13),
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
