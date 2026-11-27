import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_chat_config.dart';
import '../cubit/booking_chat_cubit.dart';

/// استفسار (design bo2). Pure UI (rule 12).
class BookingChatScreen extends StatefulWidget {
  const BookingChatScreen({
    super.key,
    required this.config,
    required this.userId,
  });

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
    return MidnightScaffold(
      tint: MidnightTint.sky,
      child: SafeArea(
        child: BlocBuilder<BookingChatCubit, BookingChatState>(
          builder: (context, state) {
            final cubit = context.read<BookingChatCubit>();
            final t = state.thread;
            if (state.status == BookingChatStatus.failure && t == null) {
              return Center(
                child: Text(
                  state.errorMessage ?? 'حصل خطأ',
                  style: TextStyle(color: Midnight.muted),
                ),
              );
            }
            if (t == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                const MidnightAppBar(title: 'استفسار'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: GlassCard(
                    radius: 18,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: MidnightTint.sky.acc.withValues(
                              alpha: 0.141,
                            ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(Icons.content_cut, size: 19, color: _sky),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.venueName,
                                style: TextStyle(
                                  color: Midnight.ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.status,
                                style: const TextStyle(
                                  color: Color(0xFF4ADE80),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    children: [
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'النهاردة',
                            style: TextStyle(
                              fontSize: 9.5,
                              color: Midnight.muted,
                            ),
                          ),
                        ),
                      ),
                      for (final m in t.messages)
                        Align(
                          alignment: m.fromUser
                              ? AlignmentDirectional.centerStart
                              : AlignmentDirectional.centerEnd,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 9),
                            constraints: const BoxConstraints(maxWidth: 290),
                            decoration: BoxDecoration(
                              gradient: m.fromUser
                                  ? MidnightTint.sky.gradient
                                  : null,
                              color: m.fromUser ? null : Midnight.glass2,
                              border: m.fromUser
                                  ? null
                                  : Border.all(color: Midnight.line),
                              borderRadius: BorderRadiusDirectional.only(
                                topStart: const Radius.circular(18),
                                topEnd: const Radius.circular(18),
                                bottomEnd: Radius.circular(m.fromUser ? 4 : 18),
                                bottomStart: Radius.circular(
                                  m.fromUser ? 18 : 4,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.text,
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.7,
                                    fontWeight: m.fromUser
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: m.fromUser
                                        ? MidnightTint.sky.ink
                                        : Midnight.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  m.timeLabel,
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: m.fromUser
                                        ? MidnightTint.sky.ink.withValues(
                                            alpha: 0.600,
                                          )
                                        : Midnight.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (state.errorMessage != null)
                  Text(
                    state.errorMessage!,
                    style: const TextStyle(color: Color(0xFFF87171)),
                  ),
                if (widget.config.quickRepliesEnabled)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final q in t.quickReplies)
                          GestureDetector(
                            onTap: () => _send(cubit, q),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: MidnightTint.sky.acc.withValues(
                                  alpha: 0.141,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _sky.withValues(alpha: .5),
                                ),
                              ),
                              child: Text(
                                q,
                                style: TextStyle(
                                  color: _sky,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          onSubmitted: (v) => _send(cubit, v),
                          style: TextStyle(color: Midnight.ink, fontSize: 12.5),
                          decoration: InputDecoration(
                            hintText: 'اكتب استفسارك...',
                            hintStyle: TextStyle(
                              color: Midnight.muted,
                              fontSize: 12,
                            ),
                            filled: true,
                            fillColor: Midnight.glass,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 15,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Midnight.line),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Midnight.line),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: _sky),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        key: const Key('send_button'),
                        onTap: state.sending
                            ? null
                            : () => _send(cubit, _controller.text),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: MidnightTint.sky.gradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.send_outlined,
                            size: 20,
                            color: MidnightTint.sky.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

Color get _sky => MidnightTint.sky.acc;
