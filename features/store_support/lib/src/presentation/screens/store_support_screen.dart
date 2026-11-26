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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الدعم الفني'),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Column(
            children: [
              const _AgentHeader(),
              Expanded(
                child: BlocBuilder<StoreSupportCubit, StoreSupportState>(
                  builder: (context, state) {
                    if (state.status == StoreSupportStatus.loading &&
                        state.messages.isEmpty) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }
                    if (state.status == StoreSupportStatus.failure &&
                        state.messages.isEmpty) {
                      return Center(
                          child: Text(state.errorMessage ?? 'حصل خطأ'));
                    }
                    return ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      children: [
                        const Center(
                          child: Chip(
                            label: Text('النهاردة',
                                style: TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        for (final m in state.messages)
                          _MessageBubble(message: m),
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
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: storeQuickReplies.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => ActionChip(
                      label: Text(storeQuickReplies[i],
                          style: const TextStyle(fontSize: 12)),
                      onPressed: () => _send(storeQuickReplies[i]),
                    ),
                  ),
                ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _composer,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _send,
                        decoration: const InputDecoration(
                          hintText: 'اكتب رسالتك...',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      icon: const Icon(Icons.send),
                      onPressed: () => _send(_composer.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        border: Border(
            bottom: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Colors.deepPurple,
            child: Text('ر',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ريهام — فريق الدعم',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                SizedBox(height: 2),
                Text('متاحة الآن — بترد في دقايق',
                    style: TextStyle(fontSize: 10, color: Colors.green)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One chat bubble (so3): agent bubbles hug the start edge, user
/// bubbles hug the end edge on the store purple with ✓✓.
class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final StoreSupportMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isFromUser;
    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78),
      decoration: BoxDecoration(
        color: isUser
            ? Colors.deepPurple.withValues(alpha: 0.22)
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(isUser ? 16 : 5),
          bottomRight: Radius.circular(isUser ? 5 : 16),
        ),
        border: Border.all(
          color: isUser
              ? Colors.deepPurple.withValues(alpha: 0.35)
              : Theme.of(context).dividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message.body,
              style: const TextStyle(fontSize: 13, height: 1.6)),
          const SizedBox(height: 4),
          Text(
            isUser
                ? '${_arabicTime(message.at)} ✓✓'
                : _arabicTime(message.at),
            style: TextStyle(
                fontSize: 9,
                color: Theme.of(context).textTheme.bodySmall?.color),
          ),
        ],
      ),
    );
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: bubble,
    );
  }
}
