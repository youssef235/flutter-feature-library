import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/support_message.dart';
import '../../support_config.dart';
import '../cubit/support_cubit.dart';

/// Western digits -> Arabic-Indic, matching the design's numbers.
String _arabicDigits(String value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

/// ٧:٠٢ م style clock, like the design's bubble timestamps.
String _arabicTime(DateTime at) {
  final hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
  final minute = at.minute.toString().padLeft(2, '0');
  final suffix = at.hour < 12 ? 'ص' : 'م';
  return '${_arabicDigits('$hour12:$minute')} $suffix';
}

/// The design's quick-reply chips (ro4).
const quickReplies = ['وين طلبي؟', 'مشكلة في الدفع', 'تعديل الطلب', 'إلغاء'];

/// The store support chat screen (design store/so3): the ريهام header
/// with presence, the النهاردة chip, in/out bubbles with Arabic
/// timestamps, quick replies, and a composer. Arabic-first RTL, pure UI
/// (rule 12).
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key, required this.config, this.nameOf});

  final SupportConfig config;

  /// The business this chat belongs to, read when the header builds: the
  /// host passes the name its catalog loaded, so the header never names a
  /// business the customer is not in.
  final String Function()? nameOf;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _composer = TextEditingController();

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
      )?.showSnackBar(const SnackBar(content: Text('اكتب رسالتك الأول')));
      return;
    }
    _send(_composer.text);
  }

  Future<void> _send(String body) async {
    if (body.trim().isEmpty) return;
    _composer.clear();
    await context.read<SupportCubit>().send(body);
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: Column(
        children: [
          const SizedBox(height: 12),
          _AgentHeader(nameOf: widget.nameOf),
          Expanded(
            child: BlocBuilder<SupportCubit, SupportState>(
              builder: (context, state) {
                if (state.status == SupportStatus.loading &&
                    state.messages.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == SupportStatus.failure &&
                    state.messages.isEmpty) {
                  return ErrorRetry(
                    message: state.errorMessage ?? 'حصل خطأ',
                    onRetry: context.read<SupportCubit>().retry,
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
                          'اليوم',
                          style: TextStyle(fontSize: 11, color: Midnight.muted),
                        ),
                      ),
                    ),
                    for (final m in state.messages) _MessageBubble(message: m),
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
                itemCount: quickReplies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => _send(quickReplies[i]),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Midnight.glass2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Midnight.action.withValues(alpha: 0.400),
                      ),
                    ),
                    child: Text(
                      quickReplies[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Midnight.action,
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
                    style: TextStyle(fontSize: 12, color: Midnight.ink),
                    decoration: InputDecoration(
                      hintText: 'اكتب رسالتك...',
                      hintStyle: TextStyle(fontSize: 12, color: Midnight.muted),
                      filled: true,
                      fillColor: Midnight.glass,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Midnight.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: Midnight.line),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Measured on the live restaurant template's support chat:
                // the send square reached the tree as a bare «button».
                Semantics(
                  label: 'إرسال',
                  button: true,
                  onTap: _sendFromComposer,
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: _sendFromComposer,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Midnight.action,
                        borderRadius: BorderRadius.circular(2),
                      ),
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

/// The agent header (ro4): دعم مطعم الشرق, and the
/// presence line متصل الآن — بيرد خلال دقيقة.
class _AgentHeader extends StatelessWidget {
  const _AgentHeader({this.nameOf});

  final String Function()? nameOf;

  /// «دعم <the business>», or «الدعم» when the host has no name yet: the
  /// header never guesses a business name.
  String get _title {
    final name = (nameOf?.call() ?? '').trim();
    return name.isEmpty ? 'الدعم' : 'دعم $name';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: GlassCard(
        radius: 18,
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Midnight.line),
              ),
              child: AppIcon('support', size: 18, color: Midnight.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Midnight.ink,
                    ),
                  ),
                  SizedBox(height: 3),
                  // Available is a status: a dot and a word, not a green line.
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Midnight.positive,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'متصل الآن — بيرد خلال دقيقة',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: Midnight.muted),
                        ),
                      ),
                    ],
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

/// One chat bubble (ro4): agent bubbles hug the start edge, user
/// bubbles hug the end edge on the amber gradient.
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;
    final fg = Midnight.ink;
    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.78,
      ),
      decoration: BoxDecoration(
        color: isUser
            ? Midnight.action.withValues(alpha: 0.220)
            : Midnight.glass,
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(16),
          topEnd: const Radius.circular(16),
          bottomStart: Radius.circular(isUser ? 16 : 4),
          bottomEnd: Radius.circular(isUser ? 4 : 16),
        ),
        border: Border.all(
          color: isUser
              ? Midnight.action.withValues(alpha: 0.349)
              : Midnight.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.body,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.6,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isUser ? '${_arabicTime(message.at)} ✓✓' : _arabicTime(message.at),
            style: TextStyle(fontSize: 11, color: Midnight.muted),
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
