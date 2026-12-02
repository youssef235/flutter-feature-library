import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_branches_config.dart';
import '../cubit/booking_branches_cubit.dart';

/// الفروع على الخريطة (design bo1): a pin canvas plus the selected
/// branch card. Pure UI (rule 12); a real map is a host concern.
class BookingBranchesScreen extends StatelessWidget {
  const BookingBranchesScreen({super.key, required this.config});

  final BookingBranchesConfig config;

  static String _digits(String s) {
    const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return s
        .split('')
        .map((c) => RegExp(r'\d').hasMatch(c) ? d[int.parse(c)] : c)
        .join()
        .replaceAll('.', '٫');
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.sky,
      child: SafeArea(
        child: Column(
          children: [
            const MidnightAppBar(title: 'الفروع على الخريطة'),
            Expanded(
              child: BlocBuilder<BookingBranchesCubit, BookingBranchesState>(
                builder: (context, state) {
                  if (state.status == BookingBranchesStatus.failure) {
                    return Center(
                      child: Text(
                        state.errorMessage ?? 'حصل خطأ',
                        style: TextStyle(color: Midnight.onDarkMuted),
                      ),
                    );
                  }
                  if (state.status == BookingBranchesStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final cubit = context.read<BookingBranchesCubit>();
                  final sel = state.selected;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E1A2B),
                          border: Border.all(color: Midnight.line),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: LayoutBuilder(
                          builder: (context, box) => Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(painter: _GridPainter()),
                              ),
                              Positioned(
                                left: box.maxWidth * .5 - 20,
                                top: box.maxHeight * .44,
                                child: const _Pin(
                                  label: 'أنت',
                                  color: SemanticColors.successSoft,
                                  halo: true,
                                ),
                              ),
                              for (var i = 0; i < state.branches.length; i++)
                                Positioned(
                                  left:
                                      state.branches[i].mapX *
                                      (box.maxWidth - 40),
                                  top:
                                      state.branches[i].mapY *
                                      (box.maxHeight - 120),
                                  child: GestureDetector(
                                    key: Key('pin_${state.branches[i].id}'),
                                    onTap: () =>
                                        cubit.select(state.branches[i].id),
                                    child: _Pin(
                                      label: _digits('${i + 1}'),
                                      color:
                                          state.branches[i].id ==
                                              state.selectedId
                                          ? _sky
                                          : const Color(0xFF0EA5E9),
                                    ),
                                  ),
                                ),
                              if (sel != null)
                                Positioned(
                                  left: 12,
                                  right: 12,
                                  bottom: 12,
                                  child: GlassCard(
                                    radius: 20,
                                    color: const Color(0xEE111827),
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                sel.name,
                                                style: TextStyle(
                                                  color: Midnight.onDark,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 7,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    (sel.open
                                                            ? const Color(
                                                                0xFF4ADE80,
                                                              )
                                                            : const Color(
                                                                0xFFF87171,
                                                              ))
                                                        .withValues(alpha: .15),
                                                borderRadius:
                                                    BorderRadius.circular(9),
                                              ),
                                              child: Text(
                                                sel.open ? 'مفتوح' : 'مقفول',
                                                style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: sel.open
                                                      ? SemanticColors.successSoft
                                                      : SemanticColors.danger,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '${sel.address} — يبعد ${_digits('${sel.distanceKm}')} كم — يقفل ${sel.closesAt}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Midnight.onDarkMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: GradientButton(
                                                tint: MidnightTint.sky,
                                                label: 'احجز في الفرع ده',
                                                onPressed: cubit.requestBooking,
                                              ),
                                            ),
                                            if (config.directionsEnabled) ...[
                                              const SizedBox(width: 8),
                                              SizedBox(
                                                width: 86,
                                                child: GradientButton(
                                                  tint: MidnightTint.sky,
                                                  ghost: true,
                                                  label: 'الاتجاهات',
                                                  onPressed:
                                                      cubit.requestDirections,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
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
}

Color get _sky => MidnightTint.sky.acc;

class _Pin extends StatelessWidget {
  const _Pin({required this.label, required this.color, this.halo = false});

  final String label;
  final Color color;
  final bool halo;

  @override
  Widget build(BuildContext context) => Container(
    width: halo ? 40 : 34,
    height: halo ? 40 : 34,
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
        bottomRight: Radius.circular(20),
        bottomLeft: Radius.circular(3),
      ),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: .45),
          blurRadius: halo ? 18 : 12,
        ),
      ],
    ),
    alignment: Alignment.center,
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF06222F),
        fontSize: 11,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0x1AFFFFFF);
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
