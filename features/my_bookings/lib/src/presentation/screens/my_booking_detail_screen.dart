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
    return ScreenRefresh(
      onRefresh: () => context.read<MyBookingsCubit>().refresh(),
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(title: 'تفاصيل الحجز'),
            Expanded(
              child: BlocBuilder<MyBookingsCubit, MyBookingsState>(
                builder: (context, state) {
                  final b = state.detail;
                  if (state.detailStatus == MyBookingsStatus.failure) {
                    return ErrorRetry(
                      message: state.errorMessage ?? 'حصل خطأ',
                      onRetry: context.read<MyBookingsCubit>().retry,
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
                    final fg = fgColor ?? Midnight.ink;
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onTap,
                        child: Container(
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: fgColor ?? Midnight.line,
                            ),
                          ),
                          child: Text(
                            label,
                            style: MidnightType.bodyStrong.copyWith(
                              color: fg,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      Text(
                        b.whenLabel,
                        style: MidnightType.displayXl.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${b.title} — ${b.venueName}',
                        style: MidnightType.body.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                      if (b.cancelable && b.countdownHours != null) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Midnight.line),
                              bottom: BorderSide(color: Midnight.line),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'فاضل على ميعادك',
                                      style: MidnightType.label.copyWith(
                                        color: Midnight.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${myBookingsDigits('${b.countdownHours}')} ساعة '
                                      '${myBookingsDigits('${b.countdownMinutes ?? 0}')} دقيقة',
                                      style: MidnightType.bodyStrong.copyWith(
                                        fontSize: 17,
                                        color: Midnight.ink,
                                        fontFeatures: MidnightType.tabular,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'التفاصيل',
                          style: MidnightType.section.copyWith(
                            color: Midnight.ink,
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          _Line('رقم الحجز', b.number),
                          if (b.customerName.isNotEmpty ||
                              b.customerPhone.isNotEmpty) ...[
                            _Line(
                              'العميل',
                              b.customerName.isEmpty ? '—' : b.customerName,
                            ),
                            _Line(
                              'التليفون',
                              b.customerPhone.isEmpty ? '—' : b.customerPhone,
                            ),
                          ],
                          _Line('العربون المطلوب', myBookingsPrice(b.payNowEgp)),
                          _Line(
                            'الباقي في المكان',
                            myBookingsPrice(b.remainingEgp),
                          ),
                          if (b.address.isNotEmpty) _Line('العنوان', b.address),
                        ],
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
                                    : () => _askThenCancel(
                                        context,
                                        cubit,
                                        userId,
                                        b.id,
                                      ),
                                fgColor: Midnight.muted,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'تقدر تلغي حجزك من هنا في أي وقت قبل الموعد.',
                          style: MidnightType.label.copyWith(
                            color: Midnight.muted,
                            height: 1.8,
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
                          style: const TextStyle(color: SemanticColors.danger),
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
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Text(
          label,
          style: MidnightType.body.copyWith(
            fontSize: 11,
            color: Midnight.muted,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: MidnightType.bodyStrong.copyWith(
            color: Midnight.ink,
            fontFeatures: MidnightType.tabular,
          ),
        ),
      ],
    ),
  );
}

/// Asking first: cancelling is final, so one tap never does it.
///
/// Measured on the live clinic preview: a single tap on «إلغاء الحجز» cancelled
/// the booking with no question and no undo.
Future<void> _askThenCancel(
  BuildContext context,
  MyBookingsCubit cubit,
  String userId,
  String bookingId,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('تلغي الحجز؟'),
      content: const Text('الحجز هيتلغي نهائي ومش هينفع ترجعه.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('رجوع'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('أيوة، الغيه'),
        ),
      ],
    ),
  );
  if (confirmed == true) await cubit.cancel(userId, bookingId);
}
