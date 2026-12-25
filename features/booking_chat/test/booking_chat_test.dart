import 'package:app_core/app_core.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late BookingChatCubit cubit;

  test('a thread without venue name, status or quick replies still parses', () {
    final thread = ChatDto.fromJson(const {
      'messages': [
        {
          'id': 'm1',
          'from': 'user',
          'text': 'أهلاً',
          'timeLabel': '٤:٣٠ م',
        },
      ],
    });
    expect(thread.venueName, '');
    expect(thread.status, '');
    expect(thread.quickReplies, isEmpty);
    expect(thread.messages.single.text, 'أهلاً');
  });

  test('a label the dashboard wrote in Latin digits reads in Arabic-Indic', () {
    final thread = ChatDto.fromJson(const {
      'messages': [
        {'id': 'm1', 'from': 'user', 'text': 'أ', 'timeLabel': '٩:٠٦ م'},
        {'id': 'm2', 'from': 'venue', 'text': 'ب', 'timeLabel': '9:09 م'},
      ],
    });
    expect(thread.messages.first.timeLabel, '٩:٠٦ م');
    expect(thread.messages.last.timeLabel, '٩:٠٩ م');
  });

  setUp(() {
    eventBus = EventBus();
    cubit = BookingChatCubit(
      repository: FakeBookingChatRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('a reply that arrived while the app was open shows on the next open', () async {
    final repository = _LateReplyRepository();
    final cubit = BookingChatCubit(repository: repository, eventBus: eventBus);
    await cubit.loadFor('u-1');
    expect(cubit.state.thread!.messages.length, 1);

    // The venue answers while the customer is somewhere else in the app.
    repository.addReply('الفرع فاتح بكرة من ١٠ لـ ١٠');
    await cubit.refresh('u-1');

    expect(cubit.state.thread!.messages.last.text, 'الفرع فاتح بكرة من ١٠ لـ ١٠');
    expect(cubit.state.thread!.messages.last.fromUser, isFalse);
    await cubit.close();
  });

  test('config defaults and fromMap', () {
    expect(const BookingChatConfig().quickRepliesEnabled, isTrue);
    expect(
      BookingChatConfig.fromMap(const {
        'quick_replies_enabled': 'no',
      }).quickRepliesEnabled,
      isFalse,
    );
    expect(
      () => BookingChatConfig.fromMap(const {'quick_replies_enabled': 'x'}),
      throwsArgumentError,
    );
  });

  test('DTO maps the backend shape', () {
    final t = ChatDto.fromJson({
      'venueName': 'v',
      'status': 's',
      'quickReplies': ['الأسعار'],
      'messages': [
        {'id': 'm-1', 'from': 'user', 'text': 't', 'timeLabel': '٥:٤٠ م'},
        {'id': 'm-2', 'from': 'venue', 'text': 'r', 'timeLabel': '٥:٤٠ م'},
      ],
    });
    expect(t.messages.first.fromUser, isTrue);
    expect(t.messages.last.fromUser, isFalse);
  });

  test('send appends the message and the reply and emits', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.thread!.messages, hasLength(2));
    final sent = expectLater(
      eventBus.on<BookingChatMessageSent>(),
      emits(
        isA<BookingChatMessageSent>().having((e) => e.text, 'text', 'الأسعار'),
      ),
    );
    await cubit.send('u1', 'الأسعار');
    await sent;
    expect(cubit.state.thread!.messages, hasLength(4));
  });

  test('a blank message is ignored', () async {
    await cubit.loadFor('u1');
    await cubit.send('u1', '   ');
    expect(cubit.state.thread!.messages, hasLength(2));
  });

  testWidgets('bo2 shows the thread, chips and input', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingChatScreen(
            config: BookingChatConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();
    // The screen re-reads the thread when it opens; let that finish.
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    expect(find.text('استفسار'), findsOneWidget);
    expect(find.text('عندكم مكان لركن العربية؟'), findsOneWidget);
    expect(find.text('مواعيد الشغل'), findsOneWidget);
    expect(find.text('اكتب استفسارك...'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('الأسعار'));
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pump();
    expect(cubit.state.thread!.messages, hasLength(4));
  });

  testWidgets('the chat opens on the newest message, not the oldest', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _LateReplyRepository();
    for (var i = 0; i < 12; i++) {
      repository.addReply('رسالة $i');
    }
    final chat = BookingChatCubit(repository: repository, eventBus: eventBus);
    await tester.runAsync(() => chat.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: chat,
          child: const BookingChatScreen(
            config: BookingChatConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    await tester.pump();

    final controller = tester
        .widget<ListView>(find.byType(ListView))
        .controller!;
    expect(controller.offset, controller.position.maxScrollExtent);
    // The newest message is the twelfth. The server wrote «رسالة 11», and the
    // Arabic app shows the server's words exactly as it wrote them.
    expect(find.text('رسالة 11'), findsOneWidget);
    await chat.close();
  });

  testWidgets('quick replies off hides the chips', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingChatScreen(
            config: BookingChatConfig(quickRepliesEnabled: false),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();
    // The screen re-reads the thread when it opens; let that finish.
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    expect(find.text('الأسعار'), findsNothing);
  });

  testWidgets('the send square is named for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const BookingChatScreen(
            config: BookingChatConfig(),
            userId: 'u1',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump();
    // An icon-only square with no label announces «زر» and nothing else, so
    // the customer hears the same word as the field beside it.
    expect(find.bySemanticsLabel('إرسال'), findsOneWidget);
    semantics.dispose();
  });
}


/// A venue that answers only when the test says so.
final class _LateReplyRepository implements BookingChatRepository {
  final List<ChatMessage> _messages = [
    const ChatMessage(
      id: 'm-1',
      fromUser: true,
      text: 'مواعيد الفرع بكرة؟',
      timeLabel: '٣:٣٧ ص',
    ),
  ];

  void addReply(String text) => _messages.add(
    ChatMessage(
      id: 'm-${_messages.length + 1}',
      fromUser: false,
      text: text,
      timeLabel: '٣:٣٨ ص',
    ),
  );

  @override
  Future<ChatThread> load(String userId) async => ChatThread(
    venueName: 'صالون إليجانس — الدقي',
    status: 'متاحين',
    quickReplies: const [],
    messages: List.of(_messages),
  );

  @override
  Future<ChatThread> send(String userId, String text) async {
    _messages.add(
      ChatMessage(
        id: 'm-${_messages.length + 1}',
        fromUser: true,
        text: text,
        timeLabel: '٣:٣٩ ص',
      ),
    );
    return load(userId);
  }
}
