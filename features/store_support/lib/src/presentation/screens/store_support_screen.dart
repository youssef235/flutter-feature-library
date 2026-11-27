import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_support_message.dart';
import '../../store_support_config.dart';
import '../cubit/store_support_cubit.dart';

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

/// The design's quick-reply chips (so3).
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
  const StoreSupportScreen({super.key, required this.config});

  final StoreSupportConfig config;

  @override
  State<StoreSupportScreen> createState() => _StoreSupportScreenState();
}

class _StoreSupportScreenState extends State<StoreSupportScreen> {
  final TextEditingController _composer = TextEditingController();

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  Future<void> _send(String body) async {
    if (body.trim().isEmpty) return;
    _composer.clear();
    await context.read<StoreSupportCubit>().send(body);
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.violet,
      child: Column(
        children: [
          const MidnightAppBar(title: 'الدعم الفني'),
          const _AgentHeader(),
          Expanded(
            child: BlocBuilder<StoreSupportCubit, StoreSupportState>(
              builder: (context, state) {
                if (state.status == StoreSupportStatus.loading &&
                    state.messages.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == StoreSupportStatus.failure &&
                    state.messages.isEmpty) {
                  return Center(
                    child: Text(
                      state.errorMessage ?? 'حصل خطأ',
                      style: TextStyle(color: Midnight.muted),
                    ),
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
                          'النهاردة',
                          style: TextStyle(fontSize: 10, color: Midnight.muted),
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
                itemCount: storeQuickReplies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => _send(storeQuickReplies[i]),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Midnight.glass2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: MidnightTint.violet.acc.withValues(alpha: 0.333),
                      ),
                    ),
                    child: Text(
                      storeQuickReplies[i],
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFC4B5FD),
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
                GestureDetector(
                  onTap: () => _send(_composer.text),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: MidnightTint.violet.gradient,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      Icons.send,
                      size: 18,
                      color: MidnightTint.violet.ink,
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
  const _AgentHeader();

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
                shape: BoxShape.circle,
                gradient: MidnightTint.violet.gradient,
              ),
              child: Text(
                'ر',
                style: TextStyle(
                  color: MidnightTint.violet.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ريهام — فريق الدعم',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: Midnight.ink,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'متاحة الآن — بترد في دقايق',
                    style: TextStyle(fontSize: 10, color: Color(0xFF34D399)),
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
  const _MessageBubble({required this.message});

  final StoreSupportMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;
    final fg = isUser ? MidnightTint.violet.ink : Midnight.ink;
    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.78,
      ),
      decoration: BoxDecoration(
        gradient: isUser ? MidnightTint.violet.gradient : null,
        color: isUser ? null : Midnight.glass,
        borderRadius: BorderRadiusDirectional.only(
          topStart: const Radius.circular(16),
          topEnd: const Radius.circular(16),
          bottomStart: Radius.circular(isUser ? 16 : 4),
          bottomEnd: Radius.circular(isUser ? 4 : 16),
        ),
        border: isUser ? null : Border.all(color: Midnight.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.body,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.6,
              fontWeight: isUser ? FontWeight.w800 : FontWeight.w500,
              color: fg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isUser ? '${_arabicTime(message.at)} ✓✓' : _arabicTime(message.at),
            style: TextStyle(
              fontSize: 9,
              color: isUser ? const Color(0x99000000) : Midnight.muted,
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
