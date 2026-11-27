import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/orders_format.dart';

/// The live tracking screen (design restaurant/r10): dark map with the
/// courier pin, ETA banner, and a bottom sheet with the courier card and
/// the four-step timeline. Arabic-first RTL, pure UI (rule 12). The host
/// may wire [onCall] / [onChat] (rule 11).
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, this.onCall, this.onChat});

  final VoidCallback? onCall;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final order = state.selected;
        if (order == null) {
          return MidnightScaffold(
            tint: tint,
            child: Center(
              child: Text(
                'اختار طلب من السجل',
                style: TextStyle(color: Midnight.onDarkMuted),
              ),
            ),
          );
        }
        return Scaffold(
          backgroundColor: const Color(0xFF0B1220),
          body: Stack(
            children: [
              const Positioned.fill(child: _MapBackdrop()),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xEE0F172A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Midnight.line),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.two_wheeler, color: ordersAmber),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'الطيار في الطريق إليك',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Midnight.onDark,
                              ),
                            ),
                          ),
                          Text(
                            order.steps
                                    .where(
                                      (s) => s.state != TrackingStepState.done,
                                    )
                                    .map((s) => s.timeLabel)
                                    .firstOrNull ??
                                '',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: ordersAmber,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: _Sheet(order: order, onCall: onCall, onChat: onChat),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MapBackdrop extends StatelessWidget {
  const _MapBackdrop();

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _MapPainter(),
    child: Align(
      alignment: const Alignment(.1, -.25),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ordersAmber,
          boxShadow: [
            BoxShadow(color: ordersAmber.withValues(alpha: .5), blurRadius: 24),
          ],
        ),
        child: const Icon(Icons.two_wheeler, color: Color(0xFF2A1300)),
      ),
    ),
  );
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final road = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * .1, size.height * .55)
      ..quadraticBezierTo(
        size.width * .5,
        size.height * .2,
        size.width * .9,
        size.height * .35,
      );
    canvas.drawPath(path, road);
    canvas.drawPath(
      path,
      Paint()
        ..color = ordersAmber.withValues(alpha: .7)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.order, this.onCall, this.onChat});

  final Order order;
  final VoidCallback? onCall;
  final VoidCallback? onChat;

  Widget _round(IconData icon, VoidCallback? onTap, Key key) => GestureDetector(
    key: key,
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      margin: const EdgeInsetsDirectional.only(start: 8),
      decoration: BoxDecoration(
        color: Midnight.glass2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Midnight.line),
      ),
      child: Icon(icon, size: 20, color: ordersAmber),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final courier = order.courier;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Midnight.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            if (courier != null)
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: MidnightTint.amber.acc.withValues(
                      alpha: 0.200,
                    ),
                    child: Icon(Icons.person, color: ordersAmber),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          courier.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Midnight.onDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '★ ${ordersDigits('${courier.rating}')} • ${courier.vehicleLabel}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Midnight.onDarkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _round(Icons.call, onCall, const Key('orders.call')),
                  _round(
                    Icons.chat_bubble_outline,
                    onChat,
                    const Key('orders.chat'),
                  ),
                ],
              ),
            const SizedBox(height: 14),
            Divider(color: Midnight.line, height: 1),
            const SizedBox(height: 10),
            if (order.steps.isEmpty)
              Text(
                'مفيش تتبع متاح للطلب ده',
                style: TextStyle(color: Midnight.onDarkMuted),
              )
            else
              for (final step in order.steps)
                Padding(
                  key: Key('orders.step.${step.label}'),
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Icon(
                        switch (step.state) {
                          TrackingStepState.done => Icons.check_circle,
                          TrackingStepState.current =>
                            Icons.radio_button_checked,
                          TrackingStepState.upcoming => Icons.radio_button_off,
                        },
                        size: 20,
                        color: step.state == TrackingStepState.upcoming
                            ? Midnight.onDarkMuted
                            : (step.state == TrackingStepState.done
                                  ? ordersGreen
                                  : ordersAmber),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          step.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: step.state == TrackingStepState.current
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: step.state == TrackingStepState.upcoming
                                ? Midnight.onDarkMuted
                                : Midnight.onDark,
                          ),
                        ),
                      ),
                      Text(
                        step.timeLabel,
                        style: TextStyle(
                          fontSize: 10,
                          color: Midnight.onDarkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
