import 'package:app_core/app_core.dart';
import 'package:feature_support/feature_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late SupportCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = SupportCubit(
      repository: FakeSupportRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('loadFor loads the seeded design conversation', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.status, SupportStatus.ready);
    expect(cubit.state.messages, hasLength(4));
    expect(cubit.state.messages.first.sender, SupportSender.agent);
    expect(cubit.state.messages[1].body, contains('١٠٤٣'));
  });

  test('send appends the message and the canned reply, and emits '
      'SupportMessageSent', () async {
    await cubit.loadFor('u1');
    final sent = expectLater(
      eventBus.on<SupportMessageSent>(),
      emits(isA<SupportMessageSent>()),
    );
    expect(await cubit.send('الطلب اتأخر تاني'), isTrue);
    expect(cubit.state.messages, hasLength(6));
    expect(cubit.state.messages[4].isFromUser, isTrue);
    expect(cubit.state.messages[5].sender, SupportSender.agent);
    expect(cubit.state.messages[5].body, contains('الطلب'));
    await sent;
  });

  test('a blank message is not sent', () async {
    await cubit.loadFor('u1');
    expect(await cubit.send('   '), isFalse);
    expect(cubit.state.messages, hasLength(4));
  });

  test('payment questions get the payment reply', () async {
    await cubit.loadFor('u1');
    await cubit.send('مشكلة في الدفع');
    expect(cubit.state.messages.last.body, contains('أيام عمل'));
  });
}
