import 'package:app_core/app_core.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late StoreSupportCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreSupportCubit(
      repository: FakeStoreSupportRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('the conversation loads the design transcript', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.status, StoreSupportStatus.ready);
    expect(cubit.state.messages, hasLength(4));
    expect(cubit.state.messages.first.sender, StoreSupportSender.agent);
    expect(cubit.state.messages[1].body, contains('SH-2841'));
  });

  test('sending appends the message and reply and emits the event', () async {
    await cubit.loadFor('u1');
    final sent = expectLater(
      eventBus.on<StoreSupportMessageSent>(),
      emits(isA<StoreSupportMessageSent>()),
    );
    final ok = await cubit.send('تتبع طلبي');
    await sent;
    expect(ok, isTrue);
    expect(cubit.state.messages, hasLength(6));
    expect(
      cubit.state.messages[cubit.state.messages.length - 2].body,
      'تتبع طلبي',
    );
    expect(cubit.state.messages.last.sender, StoreSupportSender.agent);
  });

  test('an empty message never leaves the composer', () async {
    await cubit.loadFor('u1');
    expect(await cubit.send('   '), isFalse);
    expect(cubit.state.messages, hasLength(4));
  });
}
