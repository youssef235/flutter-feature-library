import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'platform_login_page.dart';

/// Registration page of the builder platform (route `/auth/register`, builder
/// only). Same look as [PlatformLoginPage]; generated apps keep the auth
/// feature's own register screen. Same keys as that screen.
class PlatformRegisterPage extends StatefulWidget {
  const PlatformRegisterPage({super.key, required this.auth});

  final AuthFeature auth;

  @override
  State<PlatformRegisterPage> createState() => _PlatformRegisterPageState();
}

class _PlatformRegisterPageState extends State<PlatformRegisterPage> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _name = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _id.dispose();
    _name.dispose();
    _pw.dispose();
    super.dispose();
  }

  String? _idError(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'اكتب بريدك الإلكتروني.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'البريد ده شكله غلط.';
    }
    return null;
  }

  String? _nameError(String? v) =>
      (v ?? '').trim().isEmpty ? 'الاسم مطلوب.' : null;

  String? _pwError(String? v) =>
      (v ?? '').length < 8 ? '٨ حروف على الأقل.' : null;

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    widget.auth.cubit.register(_name.text.trim(), _id.text.trim(), _pw.text);
  }

  InputDecoration _dec(String label, {Widget? suffix}) => InputDecoration(
    labelText: label,
    suffixIcon: suffix,
    filled: true,
    fillColor: const Color(0xFFF1F2F4),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cubit = widget.auth.cubit;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          fontFamily: PlatformPalette.font,
          colorScheme: const ColorScheme.light(primary: PlatformPalette.sky),
        ),
        child: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: PlatformSky())),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, viewport) => SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: viewport.maxHeight - 40,
                        minWidth: double.infinity,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x26000000),
                                  blurRadius: 30,
                                ),
                              ],
                            ),
                            child: StreamBuilder<AuthState>(
                              stream: cubit.stream,
                              initialData: cubit.state,
                              builder: (context, snap) {
                                final state = snap.data;
                                final submitting = state is AuthSubmitting;
                                final error = state is AuthSignedOut
                                    ? state.errorMessage
                                    : null;
                                return Form(
                                  key: _form,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const Text(
                                        'منصة بَنّاء',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: PlatformPalette.sky,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      const Text(
                                        'أنشئ حسابك',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: PlatformPalette.ink,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'دقيقة واحدة وتبدأ تبني أول تطبيق، بدون بطاقة ائتمان',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: PlatformPalette.body,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      TextFormField(
                                        key: const Key('auth.name'),
                                        controller: _name,
                                        validator: _nameError,
                                        decoration: _dec('الاسم'),
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        key: const Key('auth.identifier'),
                                        controller: _id,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textDirection: TextDirection.ltr,
                                        validator: _idError,
                                        decoration: _dec('البريد الإلكتروني'),
                                      ),
                                      const SizedBox(height: 12),
                                      TextFormField(
                                        key: const Key('auth.password'),
                                        controller: _pw,
                                        obscureText: _hide,
                                        textDirection: TextDirection.ltr,
                                        validator: _pwError,
                                        onFieldSubmitted: (_) => _submit(),
                                        decoration: _dec(
                                          'كلمة المرور',
                                          suffix: IconButton(
                                            icon: Icon(
                                              _hide
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                        .visibility_off_outlined,
                                            ),
                                            onPressed: () =>
                                                setState(() => _hide = !_hide),
                                          ),
                                        ),
                                      ),
                                      if (error != null) ...[
                                        const SizedBox(height: 12),
                                        Container(
                                          key: const Key('auth.error'),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFDECEC),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            error,
                                            style: const TextStyle(
                                              color: Color(0xFFB3261E),
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 16),
                                      FilledButton(
                                        key: const Key('auth.submit'),
                                        onPressed: submitting ? null : _submit,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: PlatformPalette.lime,
                                          foregroundColor: PlatformPalette.ink,
                                          minimumSize: const Size.fromHeight(
                                            50,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              26,
                                            ),
                                          ),
                                          textStyle: const TextStyle(
                                            fontFamily: PlatformPalette.font,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                          ),
                                        ),
                                        child: submitting
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2.4,
                                                    ),
                                              )
                                            : const Text(
                                                'إنشاء الحساب وبدء البناء ←',
                                              ),
                                      ),
                                      const SizedBox(height: 14),
                                      TextButton(
                                        key: const Key('auth.toLogin'),
                                        onPressed: () =>
                                            Navigator.of(context).maybePop(),
                                        child: const Text(
                                          'عندك حساب؟ سجّل الدخول',
                                          style: TextStyle(
                                            color: PlatformPalette.navy,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
