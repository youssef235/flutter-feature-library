import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_support_message.dart';
import '../../store_support_config.dart';
import '../cubit/store_support_cubit.dart';
import '../../store_support_strings.dart';

/// The design's quick-reply chips (so3).
///
/// These are the words a message stores, so they stay as they are whatever
/// language the app speaks; the chip on screen reads
/// `StoreSupportStrings.quickReply`, which maps each stored word to the app's
/// own.
const storeQuickReplies = [
  'تتبع طلبي',
  'إرجاع منتج',
  'مشكلة في الدفع',
  'تغيير العنوان',
];

/// The store support chat screen (design store/so3): the ريهام header
/// with presence, the النهاردة chip, in/out bubbles with Arabic
/// timestamps, quick replies, and a composer. Arabic-first RTL, pure UI
/// (rule 12).
class StoreSupportScreen extends StatefulWidget {
  const StoreSupportScreen({super.key, required this.config, this.strings});

  final StoreSupportConfig config;

  /// Null reads the app's own language at build time.
  final StoreSupportStrings? strings;

  @override
  State<StoreSupportScreen> createState() => _StoreSupportScreenState();
}

class _StoreSupportScreenState extends State<StoreSupportScreen> {
  final TextEditingController _composer = TextEditingController();

  StoreSupportStrings get _s =>
      widget.strings ?? StoreSupportStrings.forAppLanguage;

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  /// Measured on the live restaurant's support chat: «إرسال» with an empty
  /// composer did nothing at all and said nothing, so the tap read as broken.
  /// A press that cannot send now says why.
  void _sendFromComposer() {
    if (_composer.text.trim().isEmpty) {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(_s.emptyMessage)));
      return;
    }
    _send(_composer.text);
  }

  Future<void> _send(String body) async {
    if (body.trim().isEmpty) return;
    _composer.clear();
    await context.read<StoreSupportCubit>().send(body);
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: Column(
        children: [
          MidnightAppBar(
            title: (widget.strings ?? StoreSupportStrings.forAppLanguage).title,
          ),
          _AgentHeader(s: _s),
          Expanded(
            child: BlocBuilder<StoreSupportCubit, StoreSupportState>(
              builder: (context, state) {
                if (state.status == StoreSupportStatus.loading &&
                    state.messages.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == StoreSupportStatus.failure &&
                    state.messages.isEmpty) {
                  return ErrorRetry(
                    message: state.errorMessage ?? _s.error,
                    onRetry: context.read<StoreSupportCubit>().retry,
                  );
                }
                return ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  children: [
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          _s.today,
                          style: MidnightType.micro.copyWith(
                            color: Midnight.muted,
                          ),
                        ),
                      ),
                    ),
                    for (final m in state.messages)
                      _MessageBubble(message: m, s: _s),
                  ],
                );
              },
            ),
          ),
          if (widget.config.quickRepliesEnabled)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: storeQuickReplies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => _send(_s.quickReply(storeQuickReplies[i])),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Midnight.line),
                    ),
                    child: Text(
                      _s.quickReply(storeQuickReplies[i]),
                      style: MidnightType.micro.copyWith(
                        color: Midnight.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _composer,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _send,
                    style: MidnightType.body.copyWith(color: Midnight.ink),
                    decoration: InputDecoration(
                      hintText: _s.hint,
                      hintStyle: MidnightType.body.copyWith(
                        color: Midnight.muted,
                      ),
                      filled: true,
                      fillColor: Midnight.bg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: Midnight.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: Midnight.line),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: Midnight.action),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Sending is this one square: with no name on the node a
                // screen reader announces a bare «زر» beside the field.
                Semantics(
                  label: _s.send,
                  button: true,
                  onTap: _sendFromComposer,
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: _sendFromComposer,
                    child: Container(
                      width: 48,
                      height: 48,
                      color: Midnight.action,
                      child: Icon(Icons.send, size: 18, color: Midnight.bg),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The agent header (so3): the ر avatar, ريهام — فريق الدعم, and the
/// presence line متاحة الآن — بترد في دقايق.
class _AgentHeader extends StatelessWidget {
  const _AgentHeader({required this.s});

  final StoreSupportStrings s;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Container(
        padding: const EdgeInsets.all(MidnightSpace.x3),
        decoration: BoxDecoration(border: Border.all(color: Midnight.line)),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Midnight.line),
              ),
              child: Text(
                s.agentInitial,
                style: MidnightType.bodyStrong.copyWith(color: Midnight.action),
              ),
            ),
            const SizedBox(width: MidnightSpace.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.agentName,
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    s.agentPresence,
                    style: MidnightType.micro.copyWith(
                      color: Midnight.positive,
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

/// One chat bubble (so3): agent bubbles hug the start edge, user
/// bubbles hug the end edge on the store violet gradient.
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.s});

  final StoreSupportMessage message;
  final StoreSupportStrings s;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;
    final fg = isUser ? Midnight.bg : Midnight.ink;
    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.78,
      ),
      decoration: BoxDecoration(
        color: isUser ? Midnight.action : Midnight.bg,
        border: isUser ? null : Border.all(color: Midnight.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isUser
                ? AppMoney.serverText(message.body)
                : PlatformText.of(message.body),
            style: MidnightType.body.copyWith(
              height: 1.6,
              fontWeight: isUser ? FontWeight.w600 : FontWeight.w400,
              color: fg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isUser ? '${s.clock(message.at)} ✓✓' : s.clock(message.at),
            style: MidnightType.micro.copyWith(
              color: isUser
                  ? Midnight.bg.withValues(alpha: .75)
                  : Midnight.muted,
            ),
          ),
        ],
      ),
    );
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: bubble,
    );
  }
}
