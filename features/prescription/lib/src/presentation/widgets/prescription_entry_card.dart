import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// The store home's way into the prescription: one card the host drops where
/// it wants it. The card never guesses an order: with one in hand it opens the
/// upload screen for it, and with none it says so plainly and points at the
/// customer's orders instead of opening a screen that cannot do anything.
class PrescriptionEntryCard extends StatelessWidget {
  const PrescriptionEntryCard({
    super.key,
    this.orderNumber,
    this.onUpload,
    this.onOpenOrders,
    this.note,
    this.title = 'ارفع روشتة',
  });

  /// The order the photo would go on. Null means the customer has no order
  /// yet, which the card says in words rather than hiding.
  final String? orderNumber;

  /// Opens the upload screen for [orderNumber]. Null draws no action when an
  /// order is there: a card that cannot open the screen is not a button.
  final VoidCallback? onUpload;

  /// The host's way to «طلباتي», used when there is no order to upload on.
  final VoidCallback? onOpenOrders;

  /// What to say when the host cannot tell whether there is an order (the
  /// orders never loaded, or the read failed). Null keeps the plain "no order
  /// yet" line, which is only true once the orders are known.
  final String? note;

  final String title;

  @override
  Widget build(BuildContext context) {
    final hasOrder = orderNumber != null && orderNumber!.isNotEmpty;
    final action = hasOrder ? onUpload : onOpenOrders;
    return Semantics(
      button: action != null,
      child: GestureDetector(
        key: const Key('prescription.entry'),
        behavior: HitTestBehavior.opaque,
        onTap: action,
        child: Container(
          padding: const EdgeInsets.all(MidnightSpace.x3),
          decoration: BoxDecoration(
            color: Midnight.tint,
            borderRadius: BorderRadius.circular(MidnightAppRadius.card),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Midnight.action.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(MidnightAppRadius.image),
                ),
                child: Icon(
                  Icons.upload_file_outlined,
                  size: 22,
                  color: Midnight.action,
                ),
              ),
              const SizedBox(width: MidnightSpace.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: MidnightType.cardName.copyWith(color: Midnight.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasOrder
                          ? 'صوّر الروشتة وابعتها على طلبك، والصيدلية تجهّزها.'
                          : note ??
                                'لسه مفيش طلب. اعمل طلب من المتجر الأول، وبعدها ارفع الروشتة عليه.',
                      style: MidnightType.meta.copyWith(color: Midnight.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: MidnightSpace.x2),
              Text(
                hasOrder ? 'ارفع' : 'طلباتي',
                key: const Key('prescription.entry.action'),
                style: MidnightType.link.copyWith(color: Midnight.action),
              ),
              Icon(Icons.chevron_left, size: 18, color: Midnight.action),
            ],
          ),
        ),
      ),
    );
  }
}
