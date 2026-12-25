import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:banna_app/auth/google_identity.dart';
import 'package:banna_app/auth/google_sign_in.dart';
import 'package:banna_app/ui/platform_auth_language.dart';
import 'package:banna_app/ui/platform_auth_shell.dart';
import 'package:banna_app/ui/platform_login_page.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

/// Google, with the parts a test needs to steer.
final class _FakeGoogle implements GoogleSignInPort {
  _FakeGoogle({this.initFailure, this.usesSdk = false});

  /// What [initialize] throws, if anything.
  final Object? initFailure;
  final bool usesSdk;
  final _tokens = StreamController<String>.broadcast();

  int initializations = 0;

  @override
  Future<void> initialize() async {
    initializations++;
    final failure = initFailure;
    if (failure != null) throw failure;
  }

  @override
  @override
  bool get usesSdkButton => usesSdk;

  /// The language of every drawing Google was asked for.
  final locales = <String?>[];

  @override
  Widget sdkButton({double? width, String? locale}) {
    locales.add(locale);
    return const SizedBox(height: 40);
  }

  @override
  Stream<String> get idTokens => _tokens.stream;

  @override
  Future<String?> signInHere() async => null;

  void token(String value) => _tokens.add(value);
}

/// A repository that hangs, refuses, or answers, so the page's patience can be
/// tested without a server.
class _Repo implements AuthRepository {
  _Repo({this.hang = false});

  final bool hang;

  @override
  Future<AuthSession> signInWithGoogleIdToken(String idToken) {
    if (hang) return Completer<AuthSession>().future;
    return Future.value(
      const AuthSession(
        userId: 'u-1',
        email: 'youssef@banna.app',
        displayName: 'يوسف',
        token: 'token',
      ),
    );
  }

  @override
  Future<AuthSession> signIn({
    required String identifier,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<AuthSession> register({
    required String displayName,
    required String identifier,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {}

  @override
  Future<void> signOut() async {}
}

AuthFeature _auth(AuthRepository repository) => AuthFeature(
  repository: repository,
)..init(FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()));

Future<void> _pumpLogin(
  WidgetTester tester, {
  required AuthRepository repository,
  required GoogleSignInPort google,
  Stream<bool> Function()? chooserFocus,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: PlatformLoginPage(
        auth: _auth(repository),
        google: google,
        chooserFocus: chooserFocus,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  /// Google refusing the page's origin is the one failure an operator can
  /// fix, and it used to arrive as "unknown": the person saw a generic
  /// failure while the real cause was an origin missing from the OAuth
  /// client. It is now named, in the words that say what to register.
  test('an origin Google refuses is named, not folded into unknown', () {
    final failure = GoogleIdentitySignIn.failureFor(
      GoogleSignInException(
        code: GoogleSignInExceptionCode.unknownError,
        description: 'origin_mismatch',
      ),
    );

    expect(failure.problem, GoogleSignInProblem.unauthorizedOrigin);
    expect(
      const AuthCopy(true).googleFailure(failure),
      contains('Authorized JavaScript origins'),
    );
  });

  test('a client configuration error is the origin problem too', () {
    final failure = GoogleIdentitySignIn.failureFor(
      GoogleSignInException(
        code: GoogleSignInExceptionCode.clientConfigurationError,
      ),
    );

    expect(failure.problem, GoogleSignInProblem.unauthorizedOrigin);
  });

  test('a refusal that is not about the origin still says unknown', () {
    final failure = GoogleIdentitySignIn.failureFor(
      GoogleSignInException(
        code: GoogleSignInExceptionCode.unknownError,
        description: 'something else entirely',
      ),
    );

    expect(failure.problem, GoogleSignInProblem.unknown);
  });

  testWidgets('Google sits under the sign-in button, after the divider', (
    tester,
  ) async {
    await _pumpLogin(tester, repository: _Repo(), google: _FakeGoogle());

    final signIn = tester.getTopLeft(find.byKey(const Key('auth.submit'))).dy;
    final divider = tester.getTopLeft(find.byType(AuthOrDivider)).dy;
    final googleButton = tester
        .getTopLeft(find.byKey(const Key('auth.social.google.platform')))
        .dy;

    expect(
      signIn < divider,
      isTrue,
      reason: 'the divider moved with Google, under the sign-in button',
    );
    expect(divider < googleButton, isTrue);
    expect(find.text(const AuthCopy(true).orSeparator), findsOneWidget);
  });

  testWidgets('a Google button that cannot start says nothing to the person', (
    tester,
  ) async {
    await _pumpLogin(
      tester,
      repository: _Repo(),
      google: _FakeGoogle(
        initFailure: const GoogleSignInFailure(
          GoogleSignInProblem.unknown,
          'client/init',
          'Bad state: init() has already been called. Calling init() more than '
              'once results in undefined behavior.',
        ),
      ),
    );

    expect(
      find.textContaining('init() has already been called'),
      findsNothing,
      reason: 'the SDK error is for the console, never for the page',
    );
    expect(
      find.text(const AuthCopy(true).googleButtonUnavailable),
      findsNothing,
    );
    expect(find.byType(SnackBar), findsNothing);
    expect(
      find.byKey(const Key('auth.identifier')),
      findsOneWidget,
      reason: 'the email form still signs people in',
    );
  });

  testWidgets('a session slower than 20 seconds says so and offers a retry', (
    tester,
  ) async {
    final google = _FakeGoogle();
    await _pumpLogin(tester, repository: _Repo(hang: true), google: google);

    google.token('id-token');
    await tester.pump();
    await tester.pump();

    expect(
      find.byKey(const Key('auth.social.google.busy')),
      findsOneWidget,
      reason: 'the press shows «بندخل…» while the session is made',
    );

    await tester.pump(const Duration(seconds: 21));
    await tester.pump();

    expect(
      find.textContaining(const AuthCopy(true).googleTimeout),
      findsOneWidget,
    );
    expect(find.byKey(const Key('auth.social.google.retry')), findsOneWidget);
    expect(
      find.byKey(const Key('auth.social.google.busy')),
      findsNothing,
      reason: 'a step that ran out of time stops looking busy',
    );

    final retry = find.byKey(const Key('auth.social.google.retry'));
    await tester.ensureVisible(retry);
    await tester.pump();
    await tester.tap(retry);
    await tester.pump();
    await tester.pump();

    expect(
      find.textContaining(const AuthCopy(true).googleTimeout),
      findsNothing,
    );
  });

  /// The live page used to put «بندخل…» on the button whenever the window lost
  /// focus - a click into Google's frame, another app, the Windows key - and
  /// leave it there when the focus never came back. The cover now has a
  /// ceiling: a focus change that no token follows ends in words and a retry.
  testWidgets('a focus change with no token ends the busy cover', (
    tester,
  ) async {
    final chooser = StreamController<bool>.broadcast();
    addTearDown(chooser.close);
    final google = _FakeGoogle(usesSdk: true);
    await _pumpLogin(
      tester,
      repository: _Repo(),
      google: google,
      chooserFocus: () => chooser.stream,
    );

    chooser.add(true);
    await tester.pump();
    await tester.pump();

    expect(
      find.byKey(const Key('auth.social.google.busy')),
      findsOneWidget,
      reason: 'a press shows «بندخل…» while Google has the focus',
    );

    await tester.pump(const Duration(seconds: 21));
    await tester.pump();

    expect(
      find.byKey(const Key('auth.social.google.busy')),
      findsNothing,
      reason: 'no token arrived, so the cover comes off',
    );
    expect(
      find.textContaining(const AuthCopy(true).googleTimeout),
      findsOneWidget,
    );
    expect(find.byKey(const Key('auth.social.google.retry')), findsOneWidget);
  });

  testWidgets('the focus coming back takes the cover off by itself', (
    tester,
  ) async {
    final chooser = StreamController<bool>.broadcast();
    addTearDown(chooser.close);
    final google = _FakeGoogle(usesSdk: true);
    await _pumpLogin(
      tester,
      repository: _Repo(),
      google: google,
      chooserFocus: () => chooser.stream,
    );

    chooser.add(true);
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('auth.social.google.busy')), findsOneWidget);

    chooser.add(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();

    expect(
      find.byKey(const Key('auth.social.google.busy')),
      findsNothing,
      reason: 'a chooser that closed without a token is not a sign-in',
    );
  });

  testWidgets('on the web the busy cover sits over Google\'s own button', (
    tester,
  ) async {
    final google = _FakeGoogle(usesSdk: true);
    await _pumpLogin(tester, repository: _Repo(hang: true), google: google);

    google.token('id-token');
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('auth.social.google.busy')), findsOneWidget);
    expect(find.text(const AuthCopy(true).googleWorking), findsOneWidget);
    expect(
      find.byKey(const Key('auth.social.google.platform')),
      findsNothing,
      reason: 'the web draws Google\'s button, not ours',
    );

    // Let the step run out of time, so no timer outlives the test.
    await tester.pump(const Duration(seconds: 21));
    await tester.pump();
    expect(
      find.textContaining(const AuthCopy(true).googleTimeout),
      findsOneWidget,
    );
  });

  testWidgets('one token makes one session, not two', (tester) async {
    final google = _FakeGoogle();
    var calls = 0;
    final auth = AuthFeature(repository: _CountingRepo(() => calls++))
      ..init(
        FeatureContext(eventBus: EventBus(), storage: InMemoryKeyValueStore()),
      );
    await tester.pumpWidget(
      MaterialApp(
        home: PlatformLoginPage(auth: auth, google: google),
      ),
    );
    await tester.pump();

    google.token('id-token');
    google.token('id-token');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(calls, 1);
  });

  /// Google's own button keeps the drawing it made: it was drawn in Arabic
  /// and stayed Arabic after the page switched to English, on a page where
  /// every other word had changed. The button is redrawn when the language
  /// changes, so its words follow the page.
  testWidgets("switching the page to English redraws the Google button", (
    tester,
  ) async {
    platformAuthEnglish.value = false;
    addTearDown(() => platformAuthEnglish.value = false);
    final google = _FakeGoogle(usesSdk: true);
    await _pumpLogin(tester, repository: _Repo(), google: google);

    expect(google.locales.last, 'ar');
    final before = _googleKey(tester);
    expect(before, contains('-ar'));

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(google.locales.last, 'en');
    expect(_googleKey(tester), contains('-en'));
    expect(_googleKey(tester), isNot(before));
  });

  /// A switch is remembered for the visit and redraws the page, because
  /// Google's button keeps the drawing it made in the old language.
  testWidgets('picking a language is stored and reloads the page', (
    tester,
  ) async {
    platformAuthEnglish.value = false;
    final port = _FakeLanguagePort();
    final was = platformAuthLanguage;
    platformAuthLanguage = port;
    addTearDown(() {
      platformAuthLanguage = was;
      platformAuthEnglish.value = false;
    });
    final google = _FakeGoogle(usesSdk: true);
    await _pumpLogin(tester, repository: _Repo(), google: google);

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(platformAuthEnglish.value, isTrue);
    expect(port.stored, isTrue);
    expect(port.applied, isTrue);
    expect(port.reloads, 1);
  });
}

final class _CountingRepo extends _Repo {
  _CountingRepo(this.onCall);

  final void Function() onCall;

  @override
  Future<AuthSession> signInWithGoogleIdToken(String idToken) {
    onCall();
    return super.signInWithGoogleIdToken(idToken);
  }
}

/// A page that remembers the language and reloads on a switch, without a
/// browser to do it in.
final class _FakeLanguagePort implements PlatformAuthLanguagePort {
  bool stored = false;
  int reloads = 0;

  @override
  bool read() => stored;

  @override
  void write(bool english) => stored = english;

  @override
  void reload() => reloads++;

  bool? applied;

  @override
  void apply(bool english) => applied = english;
}

/// The key Google's button is drawn under, which is what makes it redraw.
String _googleKey(WidgetTester tester) {
  for (final w in tester.widgetList<KeyedSubtree>(find.byType(KeyedSubtree))) {
    final k = w.key?.toString() ?? '';
    if (k.contains('google-')) return k;
  }
  return '';
}
