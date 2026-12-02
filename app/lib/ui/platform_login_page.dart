import 'dart:math' as math;

import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';

/// Sign-in page of the builder platform (route `/auth/login`, builder only).
/// Same sky, lime and navy as the landing page (Aeline direction). It is a
/// platform page: generated apps never import it and keep the login screen of
/// the auth feature. It talks to the feature's cubit like that screen does
/// and keeps its keys and its heading text.
abstract final class PlatformPalette {
  static const Color sky = Color(0xFF1E88E5);
  static const Color skyDeep = Color(0xFF0B5FD0);
  static const Color navy = Color(0xFF0B2A5B);
  static const Color lime = Color(0xFFD7F75B);
  static const Color ink = Color(0xFF111418);
  static const Color body = Color(0xFF5B6270);
  static const String font = 'Cairo';
}

class PlatformSky extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            PlatformPalette.skyDeep,
            PlatformPalette.sky,
            Color(0xFF5BB4F5),
          ],
        ).createShader(Offset.zero & s),
    );
    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    final r = math.Random(7);
    for (var i = 0; i < 14; i++) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(
            r.nextDouble() * s.width,
            s.height * (0.55 + r.nextDouble() * 0.45),
          ),
          width: 120 + r.nextDouble() * 220,
          height: 40 + r.nextDouble() * 60,
        ),
        cloud,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class PlatformLoginPage extends StatefulWidget {
  const PlatformLoginPage({super.key, required this.auth});

  final AuthFeature auth;

  @override
  State<PlatformLoginPage> createState() => _PlatformLoginPageState();
}

class _PlatformLoginPageState extends State<PlatformLoginPage> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true;

  @override
  void dispose() {
    _id.dispose();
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

  String? _pwError(String? v) => (v ?? '').isEmpty ? 'اكتب كلمة المرور.' : null;

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    widget.auth.cubit.signIn(_id.text, _pw.text);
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
                                        'أهلًا بعودتك',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: PlatformPalette.ink,
                                          fontSize: 26,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'سجّل الدخول لمتابعة تطبيقاتك وبناءاتك',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: PlatformPalette.body,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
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
                                            : const Text('تسجيل الدخول ←'),
                                      ),
                                      const SizedBox(height: 14),
                                      TextButton(
                                        key: const Key('auth.toRegister'),
                                        onPressed: () => Navigator.of(
                                          context,
                                        ).pushNamed(AuthFeature.registerRoute),
                                        child: const Text(
                                          'جديد على بَنّاء؟ أنشئ حسابك مجانًا',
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
