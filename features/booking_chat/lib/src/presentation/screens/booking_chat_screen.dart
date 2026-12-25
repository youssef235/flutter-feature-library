import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_chat_config.dart';
import '../cubit/booking_chat_cubit.dart';
import '../../booking_chat_strings.dart';

/// استفسار (design bo2). Pure UI (rule 12).
class BookingChatScreen extends StatefulWidget {
  const BookingChatScreen({
    super.key,
    required this.config,
    required this.userId,
    this.strings,
  });

  final BookingChatConfig config;

  /// Null reads the app's own language at build time.
  final BookingChatStrings? strings;
  final String userId;

  @override
  State<BookingChatScreen> createState() => _BookingChatScreenState();
}

class _BookingChatScreenState extends State<BookingChatScreen> {
  BookingChatStrings get _s =>
      widget.strings ?? BookingChatStrings.forAppLanguage;

  final _controller = TextEditingController();
  final _scroll = ScrollController();
  int _shownMessages = 0;

  @override
  void initState() {
    super.initState();
    // The thread is loaded once for the session; opening the chat again
    // re-reads it, so a reply the venue sent while the app was open shows up
    // without restarting the app.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BookingChatCubit>().refresh(widget.userId);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The newest message is the one a customer opens the chat for: land on it
  /// instead of on the oldest, which left the venue's reply off screen.
  void _showNewest(int count) {
    if (count == _shownMessages) return;
    _shownMessages = count;
    void toBottom() {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    }

    // Two passes: the frame that adds the messages is the one that grows the
    // list, so the first jump lands just short of the new bottom.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      toBottom();
      WidgetsBinding.instance.addPostFrameCallback((_) => toBottom());
    });
  }

  void _send(BookingChatCubit cubit, String text) {
    cubit.send(widget.userId, text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: BlocBuilder<BookingChatCubit, BookingChatState>(
          builder: (context, state) {
            final cubit = context.read<BookingChatCubit>();
            final t = state.thread;
            if (state.status == BookingChatStatus.failure && t == null) {
              return ErrorRetry(
                message: state.errorMessage ?? _s.error,
                onRetry: context.read<BookingChatCubit>().retry,
              );
            }
            if (t == null) {
              return const Center(child: CircularProgressIndicator());
            }
            _showNewest(t.messages.length);
            return Column(
              children: [
                MidnightAppBar(title: _s.title),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: GlassCard(
                    radius: 2,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: Midnight.line),
                          ),
                          child: AppIcon(
                            'booking_chat',
                            size: 19,
                            color: _accent,
                          ),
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
                                      t.status,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Midnight.muted,
                                        fontSize: 11,
                                      ),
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
                ),
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    children: [
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            _s.today,
                            style: TextStyle(
                              fontSize: 11,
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
                              color: m.fromUser
                                  ? Midnight.action
                                  : Midnight.glass2,
                              border: Border.all(
                                color: m.fromUser
                                    ? Midnight.action
                                    : Midnight.line,
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppMoney.serverText(m.text),
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.7,
                                    fontWeight: m.fromUser
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: m.fromUser
                                        ? Midnight.bg
                                        : Midnight.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppMoney.serverText(m.timeLabel),
                                  style: TextStyle(
                                    // Arabic-Indic digits need the extra size:
                                    // the zero is a dot and vanishes at 9px.
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: m.fromUser
                                        ? Midnight.bg.withValues(alpha: 0.750)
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
                    style: const TextStyle(color: SemanticColors.danger),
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
                                color: Midnight.glass,
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(color: Midnight.line),
                              ),
                              child: Text(
                                q,
                                style: TextStyle(
                                  color: Midnight.ink,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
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
                            hintText: _s.hint,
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
                              borderRadius: BorderRadius.circular(2),
                              borderSide: BorderSide(color: Midnight.line),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(2),
                              borderSide: BorderSide(color: Midnight.line),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(2),
                              borderSide: BorderSide(color: _accent),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Sending is this one square: with no name on the node a
                      // screen reader announces a bare «زر» and the customer
                      // cannot tell it from the text field beside it.
                      Semantics(
                        label: _s.send,
                        button: true,
                        enabled: !state.sending,
                        onTap: state.sending
                            ? null
                            : () => _send(cubit, _controller.text),
                        excludeSemantics: true,
                        child: GestureDetector(
                          key: const Key('send_button'),
                          onTap: state.sending
                              ? null
                              : () => _send(cubit, _controller.text),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Midnight.action,
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Icon(
                              Icons.send_outlined,
                              size: 20,
                              color: Midnight.bg,
                            ),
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

Color get _accent => Midnight.action;
