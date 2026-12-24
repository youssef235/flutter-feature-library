import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_branches_config.dart';
import '../../domain/entities/branch.dart';
import '../../domain/pin_spots.dart';
import '../cubit/booking_branches_cubit.dart';
import '../../booking_branches_strings.dart';

/// الفروع على الخريطة (design bo1): a pin canvas plus the selected branch
/// card. Pure UI (rule 12); a real map is a host concern.
class BookingBranchesScreen extends StatefulWidget {
  const BookingBranchesScreen({
    super.key,
    required this.config,
    this.mapEnabled,
    this.strings,
  });

  final BookingBranchesConfig config;

  /// Null reads the app's own language at build time.
  final BookingBranchesStrings? strings;

  /// Whether the real tile map is drawn. Off on web, where the browser cannot
  /// set the User-Agent the tiles ask for, and off for good after a tile
  /// fails: the branch list takes the map's place instead of a box of error
  /// tiles. Tests pin it either way.
  final bool? mapEnabled;

  @override
  State<BookingBranchesScreen> createState() => _BookingBranchesScreenState();
}

class _BookingBranchesScreenState extends State<BookingBranchesScreen> {
  bool _tilesFailed = false;

  BookingBranchesStrings get _s =>
      widget.strings ?? BookingBranchesStrings.forAppLanguage;

  String _digits(String s) => _s.digits(s).replaceAll('.', _s.decimalSeparator);

  @override
  Widget build(BuildContext context) {
    final mapOn = widget.mapEnabled ?? !kIsWeb;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(title: _s.title),
            Expanded(
              child: BlocBuilder<BookingBranchesCubit, BookingBranchesState>(
                builder: (context, state) {
                  if (state.status == BookingBranchesStatus.failure) {
                    return Center(
                      child: Text(
                        state.errorMessage ?? _s.error,
                        style: TextStyle(color: Midnight.muted),
                      ),
                    );
                  }
                  if (state.status == BookingBranchesStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final cubit = context.read<BookingBranchesCubit>();
                  final sel = state.selected;
                  final showMap =
                      mapOn &&
                      !_tilesFailed &&
                      state.branches.any((b) => b.hasPin);
                  // The box hugs its rows: a branch list of two must not
                  // stretch into a half-screen white panel.
                  return Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Midnight.glass,
                            border: Border.all(color: Midnight.line),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: showMap
                              ? LayoutBuilder(
                                  builder: (context, box) =>
                                      _mapArea(context, box, state, cubit, sel),
                                )
                              : _BranchList(
                                  branches: state.branches,
                                  selectedId: state.selectedId,
                                  selected: sel,
                                  onSelect: cubit.select,
                                  digits: _digits,
                                  s: _s,
                                  directionsEnabled:
                                      widget.config.directionsEnabled,
                                  onBook: cubit.requestBooking,
                                  onDirections: cubit.requestDirections,
                                  // The map is on but no branch has a pin:
                                  // say so instead of an empty box.
                                  note:
                                      mapOn &&
                                          !state.branches.any((b) => b.hasPin)
                                      ? _s.noPins
                                      : null,
                                ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mapArea(
    BuildContext context,
    BoxConstraints box,
    BookingBranchesState state,
    BookingBranchesCubit cubit,
    Branch? sel,
  ) {
    final spots = branchPinSpots(state.branches);
    return Stack(
      children: [
        // The drawn grid stays underneath: if the tiles cannot load, the pins
        // still sit on something instead of a blank screen.
        Positioned.fill(child: CustomPaint(painter: _GridPainter())),
        if (state.branches.any((b) => b.hasPin))
          Positioned.fill(
            child: _BranchMap(
              branches: state.branches,
              selectedId: state.selectedId,
              onSelect: cubit.select,
              digits: _digits,
              onFailed: () {
                if (mounted && !_tilesFailed) {
                  setState(() => _tilesFailed = true);
                }
              },
            ),
          ),
        Positioned(
          left: box.maxWidth * .5 - 20,
          top: box.maxHeight * .44,
          child: _Pin(label: _s.you, color: Midnight.muted, halo: true),
        ),
        for (var i = 0; i < state.branches.length; i++)
          if (!state.branches.any((b) => b.hasPin))
            Positioned(
              left:
                  (spots[state.branches[i].id]?.x ?? state.branches[i].mapX) *
                  (box.maxWidth - 40),
              top:
                  (spots[state.branches[i].id]?.y ?? state.branches[i].mapY) *
                  (box.maxHeight - 120),
              child: GestureDetector(
                key: Key('pin_${state.branches[i].id}'),
                onTap: () => cubit.select(state.branches[i].id),
                child: _Pin(
                  label: _digits('${i + 1}'),
                  color: state.branches[i].id == state.selectedId
                      ? Midnight.action
                      : Midnight.muted,
                ),
              ),
            ),
        if (sel != null)
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: _SelectedBranchCard(
              s: _s,
              sel: sel,
              directionsEnabled: widget.config.directionsEnabled,
              onBook: cubit.requestBooking,
              onDirections: cubit.requestDirections,
            ),
          ),
      ],
    );
  }
}

/// The branches as rows, for when the map cannot be drawn: name, address and
/// the distance the owner typed, with the selected branch's actions below.
class _BranchList extends StatelessWidget {
  const _BranchList({
    required this.branches,
    required this.selectedId,
    required this.selected,
    required this.onSelect,
    required this.digits,
    required this.s,
    required this.directionsEnabled,
    required this.onBook,
    required this.onDirections,
    this.note,
  });

  /// One short line above the rows when the map cannot show a pin.
  final String? note;

  final List<Branch> branches;
  final String? selectedId;
  final Branch? selected;
  final void Function(String id) onSelect;
  final String Function(String) digits;

  /// The words this list draws.
  final BookingBranchesStrings s;
  final bool directionsEnabled;
  final VoidCallback onBook;
  final VoidCallback onDirections;

  String _meta(Branch b) {
    // The distance is a number the owner types in the dashboard; the screen
    // leaves it out until there is one.
    final distance = b.distanceKm > 0
        ? s.distance(b.distanceKm.toStringAsFixed(1))
        : null;
    // An address the owner never wrote is left out instead of leaving a
    // separator with nothing in front of it.
    return [
      if (b.address.trim().isNotEmpty) b.address,
      if (distance != null) distance,
    ].join(' — ');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 2),
            child: Text(
              note!,
              key: const Key('branches.map_note'),
              style: TextStyle(fontSize: 11, color: Midnight.muted),
            ),
          ),
        // The rows size to their content: a list of two branches must not
        // stretch into a half-screen white box with a border around it.
        ListView.separated(
          key: const Key('branches.list'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: branches.length,
          separatorBuilder: (context, index) =>
              Divider(height: 1, thickness: 1, color: Midnight.line),
          itemBuilder: (context, i) {
            final b = branches[i];
            final on = b.id == selectedId;
            return InkWell(
              key: Key('branch_row_${b.id}'),
              onTap: () => onSelect(b.id),
              child: Container(
                color: on ? Midnight.glass : null,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.name,
                            style: TextStyle(
                              color: Midnight.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _meta(b),
                            style: TextStyle(
                              fontSize: 11,
                              color: Midnight.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: b.open ? Midnight.positive : Midnight.danger,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      b.open ? s.open : s.closed,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Midnight.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (selected != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: _SelectedBranchCard(
              s: s,
              sel: selected!,
              directionsEnabled: directionsEnabled,
              onBook: onBook,
              onDirections: onDirections,
            ),
          ),
      ],
    );
  }
}

/// The chosen branch: its state, its hours and the two actions.
class _SelectedBranchCard extends StatelessWidget {
  const _SelectedBranchCard({
    required this.sel,
    required this.s,
    required this.directionsEnabled,
    required this.onBook,
    required this.onDirections,
  });

  final Branch sel;
  final BookingBranchesStrings s;
  final bool directionsEnabled;
  final VoidCallback onBook;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 2,
      color: Midnight.glass,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  sel.name,
                  style: TextStyle(
                    color: Midnight.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // A dot and a word: the state reads without a filled chip.
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sel.open ? Midnight.positive : Midnight.danger,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    sel.open ? s.open : s.closed,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Midnight.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            sel.address.trim().isEmpty
                ? s.closes(sel.closesAt)
                : s.addressCloses(sel.address, sel.closesAt),
            style: TextStyle(fontSize: 11, color: Midnight.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(label: s.bookHere, onPressed: onBook),
              ),
              // No address and no pin: a maps button would open nothing.
              if (directionsEnabled &&
                  (sel.address.trim().isNotEmpty || sel.hasPin)) ...[
                const SizedBox(width: 8),
                SizedBox(
                  width: 86,
                  child: GhostButton(
                    label: s.directions,
                    onPressed: onDirections,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The branches on a real OpenStreetMap: free tiles, no key, no account.
/// Markers come from the branch's own lat/lon; the attribution line is part
/// of the licence, so it is always drawn.
class _BranchMap extends StatefulWidget {
  const _BranchMap({
    required this.branches,
    required this.selectedId,
    required this.onSelect,
    required this.digits,
    required this.onFailed,
  });

  final List<Branch> branches;
  final String? selectedId;
  final void Function(String id) onSelect;
  final String Function(String) digits;
  final VoidCallback onFailed;

  @override
  State<_BranchMap> createState() => _BranchMapState();
}

class _BranchMapState extends State<_BranchMap> {
  /// The first tile that fails takes the whole map away, so the branch list
  /// shows instead of a screen of error tiles.
  bool _tilesFailed = false;

  @override
  Widget build(BuildContext context) {
    if (_tilesFailed) return const SizedBox.shrink();
    final branches = widget.branches;
    final selectedId = widget.selectedId;
    final onSelect = widget.onSelect;
    final digits = widget.digits;
    final pinned = [
      for (final b in branches)
        if (b.hasPin) b,
    ];
    if (pinned.isEmpty) return const SizedBox.shrink();
    var lat = 0.0;
    var lon = 0.0;
    for (final b in pinned) {
      lat += b.lat!;
      lon += b.lon!;
    }
    final center = LatLng(lat / pinned.length, lon / pinned.length);
    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: pinned.length > 1 ? 12.4 : 14,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              // OpenStreetMap's own raster tiles: no key and no account. Their
              // servers refuse requests without a real User-Agent, which is why
              // userAgentPackageName below is set for the APK; a browser cannot
              // change its User-Agent, so on web the map is off entirely and
              // the branch list is the design.
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.banna.app',
              // A failed tile drops the map so the list takes its place.
              errorTileCallback: (tile, error, stack) {
                if (!_tilesFailed && mounted) {
                  setState(() => _tilesFailed = true);
                  widget.onFailed();
                }
              },
            ),
            MarkerLayer(
              markers: [
                for (var i = 0; i < pinned.length; i++)
                  Marker(
                    point: LatLng(pinned[i].lat!, pinned[i].lon!),
                    width: 34,
                    height: 34,
                    child: GestureDetector(
                      key: Key('pin_${pinned[i].id}'),
                      onTap: () => onSelect(pinned[i].id),
                      child: _Pin(
                        label: digits('${i + 1}'),
                        color: pinned[i].id == selectedId
                            ? Midnight.action
                            : Midnight.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          left: 8,
          top: 8,
          child: Text(
            '© OpenStreetMap',
            key: const Key('branches.attribution'),
            style: TextStyle(
              fontSize: 11,
              color: Midnight.ink,
              backgroundColor: Midnight.glass,
            ),
          ),
        ),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.label, required this.color, this.halo = false});

  final String label;
  final Color color;
  final bool halo;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      // The chosen branch is the accent block; the visitor's own position is
      // the darkest ink block, so it is the first thing the eye lands on.
      color: halo ? Midnight.ink : color,
      borderRadius: BorderRadius.circular(2),
    ),
    alignment: Alignment.center,
    child: Text(
      label,
      style: TextStyle(
        color: Midnight.bg,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Midnight.line;
    for (final x in [.2, .43, .63, .9]) {
      canvas.drawRect(
        Rect.fromLTWH(size.width * x - 5, 0, x == .43 ? 24 : 10, size.height),
        p,
      );
    }
    for (final y in [.17, .38, .59]) {
      canvas.drawRect(
        Rect.fromLTWH(0, size.height * y - 5, size.width, y == .38 ? 24 : 10),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
