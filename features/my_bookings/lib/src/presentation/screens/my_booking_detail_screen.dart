import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../my_bookings_config.dart';
import '../cubit/my_bookings_cubit.dart';
import '../widgets/my_bookings_format.dart';

/// تفاصيل الحجز (design b8): the countdown, the booking facts, the
/// actions and the free-cancellation note. Pure UI.
class MyBookingDetailScreen extends StatelessWidget {
  const MyBookingDetailScreen(
      {super.key, required this.config, required this.userId});

  final MyBookingsConfig config;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الحجز')),
        body: SafeArea(
          child: BlocBuilder<MyBookingsCubit, MyBookingsState>(
            builder: (context, state) {
              final b = state.detail;
              if (state.detailStatus == MyBookingsStatus.failure) {
                return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
              }
              if (state.detailStatus != MyBookingsStatus.ready || b == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final cubit = context.read<MyBookingsCubit>();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(b.whenLabel,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 18)),
                  const SizedBox(height: 4),
                  Text('${b.title} — ${b.venueName}',
                      style: const TextStyle(fontSize: 13)),
                  if (b.cancelable && b.countdownHours != null) ...[
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            const Text('فاضل على ميعادك'),
                            const SizedBox(height: 4),
                            Text(
                              '${myBookingsDigits('${b.countdownHours}')} ساعة  '
                              '${myBookingsDigits('${b.countdownMinutes ?? 0}')} دقيقة',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900, fontSize: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('التفاصيل',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14)),
                          const SizedBox(height: 8),
                          _Line('رقم الحجز', '${b.number}#'),
                          _Line('العربون المدفوع',
                              myBookingsPrice(b.payNowEgp)),
                          _Line('الباقي في الصالون',
                              myBookingsPrice(b.remainingEgp)),
                          if (b.address.isNotEmpty)
                            _Line('العنوان', b.address),
                        ],
                      ),
                    ),
                  ),
                  if (b.cancelable) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => cubit.requestReschedule(b.id),
                            child: const Text('إعادة جدولة'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: OutlinedButton(
                              onPressed: null, child: Text('الاتجاهات')),
                        ),
                      ],
                    ),
                    if (config.cancelEnabled) ...[
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: state.canceling
                            ? null
                            : () => cubit.cancel(userId, b.id),
                        child: Text(
                            state.canceling ? 'بنلغي...' : 'إلغاء الحجز'),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Text(
                      'الإلغاء مجاني لحد ٣ ساعات قبل الموعد والعربون بيرجع لمحفظتك خلال ٢٤ ساعة. بعد كده الإلغاء بيخصم العربون.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ] else if (b.note != null) ...[
                    const SizedBox(height: 12),
                    Text(b.note!),
                  ],
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(state.errorMessage!,
                        style: const TextStyle(color: Colors.red)),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Text(label,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const Spacer(),
            Text(value,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}
