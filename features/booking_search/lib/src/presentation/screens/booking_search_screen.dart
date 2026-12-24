import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_search_config.dart';
import '../../domain/entities/search_venue.dart';
import '../cubit/booking_search_cubit.dart';
import '../widgets/search_format.dart';
import '../../booking_search_strings.dart';

/// البحث (design b11). Pure UI (rule 12).
class BookingSearchScreen extends StatelessWidget {
  const BookingSearchScreen({super.key, required this.config, this.strings});

  final BookingSearchConfig config;

  /// Null reads the app's own language at build time.
  final BookingSearchStrings? strings;

  static Map<SearchSort, String> _sortLabels(BookingSearchStrings s) => {
    SearchSort.nearest: s.sortNearest,
    SearchSort.rating: s.sortRating,
    SearchSort.cheapest: s.sortCheapest,
    SearchSort.open: s.sortOpen,
  };

  @override
  Widget build(BuildContext context) {
    final s = strings ?? BookingSearchStrings.forAppLanguage;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(title: s.title),
            Expanded(
              child: BlocBuilder<BookingSearchCubit, BookingSearchState>(
                builder: (context, state) {
                  final cubit = context.read<BookingSearchCubit>();
                  // Measured live: opening the screen from «المزيد» showed a
                  // search box, four chips and nothing else — no venues, no
                  // message, no spinner — until a chip was tapped. The first
                  // frame runs the default search (nearest, empty query); a
                  // host that already asked for one leaves the status past
                  // idle, so this runs once and never overrides it.
                  if (state.status == BookingSearchStatus.idle) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!cubit.isClosed) cubit.searchFor('');
                    });
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Midnight.glass,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: _accent.withValues(alpha: .6),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search, size: 18, color: _accent),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _SearchField(
                                query: state.query,
                                helper:
                                    state.status == BookingSearchStatus.ready
                                    ? s.results(
                                        AppMoney.digits(
                                          '${state.total > 0 ? state.total : state.venues.length}',
                                        ),
                                      )
                                    : null,
                                strings: s,
                                onChanged: cubit.onQueryChanged,
                                onSubmitted: cubit.searchFor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (config.sortEnabled)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final e in _sortLabels(s).entries)
                              GestureDetector(
                                onTap: () => cubit.setSort(e.key),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: state.sort == e.key
                                        ? Midnight.action.withValues(
                                            alpha: 0.141,
                                          )
                                        : Midnight.glass2,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: state.sort == e.key
                                          ? _accent
                                          : Midnight.line,
                                    ),
                                  ),
                                  child: Text(
                                    e.value,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: state.sort == e.key
                                          ? _accent
                                          : Midnight.label,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      const SizedBox(height: 12),
                      if (state.status == BookingSearchStatus.loading ||
                          state.status == BookingSearchStatus.idle)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      if (state.status == BookingSearchStatus.ready &&
                          state.venues.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 26),
                          child: Text(
                            state.query.trim().isEmpty
                                ? s.emptyNearby
                                : s.emptyQuery(state.query.trim()),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Midnight.muted,
                            ),
                          ),
                        ),
                      if (state.status == BookingSearchStatus.failure)
                        ErrorRetry(
                          message: state.errorMessage ?? s.error,
                          onRetry: cubit.retry,
                        ),
                      for (final v in state.venues)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 11),
                          child: GlassCard(
                            radius: 18,
                            onTap: () => cubit.select(v),
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: Midnight.action.withValues(
                                      alpha: 0.141,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: ContentImage(
                                    imageUrl: v.imageUrl,
                                    iconKey: v.iconKey,
                                    iconSize: 22,
                                    color: _accent,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        v.name,
                                        style: TextStyle(
                                          color: Midnight.ink,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        // No rating yet means no star: a fake
                                        // «٠٫٠» reads as a bad venue.
                                        [
                                          v.category,
                                          if (v.rating > 0)
                                            ratingLabel(v.rating, strings: s),
                                          distanceLabel(
                                            v.distanceM,
                                            strings: s,
                                          ),
                                        ].join(' — '),
                                        style: TextStyle(
                                          color: Midnight.muted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      s.from(AppMoney.price(v.fromEgp)),
                                      style: TextStyle(
                                        color: _accent,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      v.availability,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Midnight.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color get _accent => Midnight.action;

/// The search box. Owns one controller for its whole life so typing is never
/// reset by the list rebuilding around it.
class _SearchField extends StatefulWidget {
  const _SearchField({
    this.strings,
    required this.query,
    required this.helper,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String query;
  final String? helper;

  /// Null reads the app's own language.
  final BookingSearchStrings? strings;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.query,
  );
  final _focus = FocusNode();

  @override
  void didUpdateWidget(_SearchField old) {
    super.didUpdateWidget(old);
    // A query set from outside (the host pre-filling it) shows up, but
    // never while the user is typing.
    if (!_focus.hasFocus && widget.query != _controller.text) {
      _controller.text = widget.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('search_field'),
      controller: _controller,
      focusNode: _focus,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: TextInputAction.search,
      style: TextStyle(
        color: Midnight.ink,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        hintText: (widget.strings ?? BookingSearchStrings.forAppLanguage).hint,
        hintStyle: TextStyle(color: Midnight.muted, fontSize: 12),
        helperText: widget.helper,
        helperStyle: TextStyle(color: Midnight.muted, fontSize: 11),
      ),
    );
  }
}
