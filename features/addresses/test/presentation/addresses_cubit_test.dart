import 'package:app_core/app_core.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AddressesCubit', () {
    late AddressesCubit cubit;
    late EventBus eventBus;

    setUp(() async {
      eventBus = EventBus();
      cubit = AddressesCubit(
        repository: FakeAddressesRepository(),
        eventBus: eventBus,
      );
      await cubit.loadFor('u-1');
    });

    test('loads an empty list first', () {
      expect(cubit.state.status, AddressesStatus.ready);
      expect(cubit.state.isEmpty, isTrue);
    });

    test(
      'the first address becomes default and emits DefaultAddressChanged',
      () async {
        final events = <DefaultAddressChanged>[];
        eventBus.on<DefaultAddressChanged>().listen(events.add);

        final ok = await cubit.add('المنزل', '١٢ شارع التحرير');

        expect(ok, isTrue);
        expect(cubit.state.addresses, hasLength(1));
        expect(cubit.state.defaultAddress?.label, 'المنزل');
        await Future<void>.delayed(Duration.zero);
        expect(events, hasLength(1));
        expect(events.single.label, 'المنزل');
      },
    );

    test('later addresses are not default unless made so', () async {
      await cubit.add('المنزل', 'أول');
      await cubit.add('الشغل', 'ثاني');
      expect(cubit.state.defaultAddress?.label, 'المنزل');

      await cubit.makeDefault(2);
      expect(cubit.state.defaultAddress?.label, 'الشغل');
      expect(cubit.state.addresses.where((a) => a.isDefault), hasLength(1));
    });

    test('edit updates label and details, keeping the default flag', () async {
      await cubit.add('المنزل', 'أول');
      final ok = await cubit.edit(1, 'بيت العيلة', 'عنوان جديد');
      expect(ok, isTrue);
      expect(cubit.state.addresses.single.label, 'بيت العيلة');
      expect(cubit.state.addresses.single.isDefault, isTrue);
    });

    test(
      'deleting the default promotes the newest remaining address',
      () async {
        await cubit.add('المنزل', 'أول');
        await cubit.add('الشغل', 'ثاني');
        await cubit.add('بيت العيلة', 'ثالث');
        await cubit.makeDefault(1); // المنزل default

        await cubit.remove(1);

        expect(cubit.state.addresses, hasLength(2));
        expect(cubit.state.defaultAddress?.label, 'بيت العيلة');
      },
    );

    test('the configured cap blocks adds with an Arabic message', () async {
      final capped = AddressesCubit(
        repository: FakeAddressesRepository(),
        eventBus: EventBus(),
        config: const AddressesConfig(maxAddresses: 5),
      );
      await capped.loadFor('u-1');
      for (var i = 0; i < 5; i++) {
        expect(await capped.add('عنوان $i', 'تفاصيل $i'), isTrue);
      }
      expect(await capped.add('زيادة', 'تفاصيل'), isFalse);
      expect(capped.state.status, AddressesStatus.failure);
      expect(capped.state.errorMessage, contains('للحد الأقصى'));
    });
  });
}
