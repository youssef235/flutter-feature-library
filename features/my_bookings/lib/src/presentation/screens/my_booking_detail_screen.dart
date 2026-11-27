import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../my_bookings_config.dart';
import '../cubit/my_bookings_cubit.dart';
import '../widgets/my_bookings_format.dart';

/// تفاصيل الحجز (design b8): the countdown, the booking facts, the
/// actions and the free-cancellation note. Pure UI.
class MyBookingDetailScreen extends StatelessWidget {
  MyBookingDetailScreen({
    super.key,
    required this.config,
    required this.userId,
  });

  final MyBookingsConfig config;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.sky,
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(title: 'تفاصيل الحجز'),
            Expanded(
              child: BlocBuilder<MyBookingsCubit, MyBookingsState>(
                builder: (context, state) {
                  final b = state.detail;
                  if (state.detailStatus == MyBookingsStatus.failure) {
                    return Center(
                      child: Text(
                        state.errorMessage ?? 'حصل خطأ',
                        style: TextStyle(color: Midnight.muted),
                      ),
                    );
                  }
                  if (state.detailStatus != MyBookingsStatus.ready ||
                      b == null) {
                    return Center(child: CircularProgressIndicator());
                  }
                  final cubit = context.read<MyBookingsCubit>();
                  Widget pill(
                    String label,
                    VoidCallback? onTap, {
                    Color? fgColor,
                    Color? bgColor,
                  }) {
                    final fg = fgColor ?? _sky;
                    final bg =
                        bgColor ??
                        MidnightTint.sky.acc.withValues(alpha: 0.122);
                    return Expanded(
                      child: GestureDetector(
                        onTap: onTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: fg.withValues(alpha: .4)),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: fg,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      GlassCard(
                        radius: 18,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: MidnightTint.sky.acc.withValues(
                                  alpha: 0.141,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.calendar_month_outlined,
                                size: 22,
                                color: _sky,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.whenLabel,
                                    style: TextStyle(
                                      color: Midnight.ink,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${b.title} — ${b.venueName}',
                                    style: TextStyle(
                                      color: Midnight.muted,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (b.cancelable && b.countdownHours != null) ...[
                        const SizedBox(height: 12),
                        GlassCard(
                          radius: 18,
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: Column(
                            children: [
                              Text(
                                'فاضل على ميعادك',
                                style: TextStyle(
                                  color: Midnight.muted,
                                  fontSize: 10.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _CountBox(
                                    value: myBookingsDigits(
                                      '${b.countdownHours}',
                                    ),
                                    unit: 'ساعة',
                                  ),
                                  const SizedBox(width: 10),
                                  _CountBox(
                                    value: myBookingsDigits(
                                      '${b.countdownMinutes ?? 0}',
                                    ),
                                    unit: 'دقيقة',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Padding(
                        padding: EdgeInsets.only(bottom: 11),
                        child: Text(
                          'التفاصيل',
                          style: TextStyle(
                            color: Midnight.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      GlassCard(
                        radius: 17,
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                        child: Column(
                          children: [
                            _Line('رقم الحجز', '${b.number}#'),
                            _Line(
                              'العربون المطلوب',
                              myBookingsPrice(b.payNowEgp),
                            ),
                            _Line(
                              'الباقي في الصالون',
                              myBookingsPrice(b.remainingEgp),
                            ),
                            if (b.address.isNotEmpty)
                              _Line('العنوان', b.address),
                          ],
                        ),
                      ),
                      if (b.cancelable) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            if (b.reschedulable) ...[
                              pill(
                                'إعادة جدولة',
                                () => cubit.requestReschedule(b.id),
                              ),
                              const SizedBox(width: 10),
                            ],
                            if (config.cancelEnabled) ...[
                              pill(
                                state.canceling ? 'بنلغي...' : 'إلغاء الحجز',
                                state.canceling
                                    ? null
                                    : () => cubit.cancel(userId, b.id),
                                fgColor: const Color(0xFFF87171),
                                bgColor: const Color(0x14F87171),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                        GlassCard(
                          radius: 15,
                          padding: EdgeInsets.all(14),
                          child: Text(
                            'تقدر تلغي حجزك من هنا في أي وقت قبل الموعد.',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: Midnight.label,
                              height: 1.8,
                            ),
                          ),
                        ),
                      ] else if (b.rateable) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            pill('قيّم الحجز', () => cubit.requestRate(b.id)),
                          ],
                        ),
                      ] else if (b.note != null) ...[
                        const SizedBox(height: 14),
                        Text(b.note!, style: TextStyle(color: Midnight.label)),
                      ],
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          state.errorMessage!,
                          style: const TextStyle(color: Color(0xFFF87171)),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color get _sky => MidnightTint.sky.acc;

class _CountBox extends StatelessWidget {
  const _CountBox({required this.value, required this.unit});

  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) => Container(
    width: 66,
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: Midnight.glass2,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Midnight.line),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: _sky,
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(unit, style: TextStyle(color: Midnight.muted, fontSize: 9)),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Text(label, style: TextStyle(fontSize: 11.5, color: Midnight.muted)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 11.5,
            color: Midnight.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
