import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../store_payment_strings.dart';
import '../cubit/store_payment_cubit.dart';

/// What the screen shows while a payment intent is open: waiting for the
/// gateway, then the final state. Pure UI (rule 12): the cubit owns the
/// polling, this widget only renders its phase.
///
/// The app never waits for the gateway's webhook — the state comes from the
/// GET the cubit runs — so a slow webhook can only make this panel arrive
/// late, never lie.
class PaymentStatusPanel extends StatelessWidget {
  const PaymentStatusPanel({
    super.key,
    required this.phase,
    this.error,
    this.onRetry,
    this.strings,
  });

  /// Null reads the app's own language.
  final StorePaymentStrings? strings;

  final PaymentIntentPhase phase;

  /// A failed intent call's Arabic message, shown under the state.
  final String? error;

  /// "حاول تاني" — creates a fresh intent.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = strings ?? StorePaymentStrings.forAppLanguage;
    final accent = MidnightTint.app.acc;
    final failedToStart = phase == PaymentIntentPhase.none && error != null;
    final (icon, title, note) = switch (phase) {
      PaymentIntentPhase.none when failedToStart => (
        Icons.error_outline,
        t.paymentFailed,
        t.nothingCharged,
      ),
      PaymentIntentPhase.none => (
        Icons.credit_card_outlined,
        t.noPaymentYet,
        t.chooseAndPay,
      ),
      PaymentIntentPhase.creating => (
        Icons.hourglass_empty,
        t.preparing,
        t.oneSecond,
      ),
      PaymentIntentPhase.waiting => (
        Icons.schedule,
        t.payingNow,
        t.waitingGateway,
      ),
      PaymentIntentPhase.paid => (
        Icons.check_circle_outline,
        t.paidConfirmed,
        t.orderConfirmedShort,
      ),
      PaymentIntentPhase.failed => (
        Icons.error_outline,
        t.paymentRejected,
        t.gatewayRejected,
      ),
      PaymentIntentPhase.canceled => (
        Icons.cancel_outlined,
        t.paymentCanceled,
        t.noAmountCharged,
      ),
      PaymentIntentPhase.timedOut => (
        Icons.hourglass_bottom,
        t.stillWaiting,
        t.checkOrders,
      ),
    };
    final busy =
        phase == PaymentIntentPhase.creating ||
        phase == PaymentIntentPhase.waiting;
    // The card follows the app's mode. In light it keeps the lavender panel
    // the designs show; in dark it becomes a tinted glass surface, because a
    // fixed light card was the one block that stayed light in dark mode.
    final light = MidnightThemeConfig.light;
    final cardBg = light
        ? const Color(0xFFF6F3FF)
        : MidnightTint.app.acc.withValues(alpha: 0.12);
    final cardBorder = light ? const Color(0xFFE2DBFA) : Midnight.line;
    final titleInk = Midnight.ink;
    final noteInk = Midnight.muted;
    return Container(
      key: const Key('payment-status'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: accent,
                      ),
                    )
                  : Icon(icon, size: 20, color: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  key: const Key('payment-status-title'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: titleInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(note, style: TextStyle(fontSize: 12, color: noteInk)),
          if (error != null) ...[
            const SizedBox(height: 6),
            Text(
              error!,
              key: const Key('payment-status-error'),
              // The danger token reads on both the light and dark card.
              style: TextStyle(fontSize: 12, color: SemanticColors.danger),
            ),
          ],
          if (phase == PaymentIntentPhase.failed ||
              phase == PaymentIntentPhase.canceled ||
              failedToStart) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              key: const Key('payment-retry'),
              onPressed: onRetry,
              child: Text(t.retry),
            ),
          ],
        ],
      ),
    );
  }
}
