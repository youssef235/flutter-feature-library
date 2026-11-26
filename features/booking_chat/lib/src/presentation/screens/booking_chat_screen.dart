import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_chat_config.dart';
import '../cubit/booking_chat_cubit.dart';

/// استفسار (design bo2). Pure UI (rule 12).
class BookingChatScreen extends StatefulWidget {
  const BookingChatScreen(
      {super.key, required this.config, required this.userId});

  final BookingChatConfig config;
  final String userId;

  @override
  State<BookingChatScreen> createState() => _BookingChatScreenState();
}

class _BookingChatScreenState extends State<BookingChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send(BookingChatCubit cubit, String text) {
    cubit.send(widget.userId, text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<BookingChatCubit, BookingChatState>(
            builder: (context, s) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('استفسار'),
                if (s.thread != null)
                  Text('${s.thread!.venueName} — ${s.thread!.status}',
                      style: const TextStyle(fontSize: 11)),
              ],
            ),
          ),
        ),
        body: SafeArea(
          child: BlocBuilder<BookingChatCubit, BookingChatState>(
            builder: (context, state) {
              final cubit = context.read<BookingChatCubit>();
              final t = state.thread;
              if (state.status == BookingChatStatus.failure && t == null) {
                return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
              }
              if (t == null) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        const Center(child: Text('النهاردة')),
                        for (final m in t.messages)
                          Align(
                            alignment: m.fromUser
                                ? AlignmentDirectional.centerStart
                                : AlignmentDirectional.centerEnd,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.all(10),
                              constraints: const BoxConstraints(maxWidth: 280),
                              decoration: BoxDecoration(
                                color: m.fromUser
                                    ? const Color(0xFF0F766E)
                                    : const Color(0xFFF1F5F4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.text,
                                      style: TextStyle(
                                          color: m.fromUser
                                              ? Colors.white
                                              : Colors.black87)),
                                  Text(m.timeLabel,
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: m.fromUser
                                              ? Colors.white70
                                              : Colors.grey)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (state.errorMessage != null)
                    Text(state.errorMessage!,
                        style: const TextStyle(color: Colors.red)),
                  if (widget.config.quickRepliesEnabled)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final q in t.quickReplies)
                          ActionChip(
                              label: Text(q), onPressed: () => _send(cubit, q)),
                      ],
                    ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            onSubmitted: (v) => _send(cubit, v),
                            decoration: const InputDecoration(
                                hintText: 'اكتب استفسارك...',
                                border: OutlineInputBorder()),
                          ),
                        ),
                        IconButton(
                          key: const Key('send_button'),
                          onPressed: state.sending
                              ? null
                              : () => _send(cubit, _controller.text),
                          icon: const Icon(Icons.send),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
