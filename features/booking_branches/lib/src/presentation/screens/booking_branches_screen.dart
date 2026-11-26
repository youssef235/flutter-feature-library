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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('الفروع على الخريطة')),
        body: SafeArea(
          child: BlocBuilder<BookingBranchesCubit, BookingBranchesState>(
            builder: (context, state) {
              if (state.status == BookingBranchesStatus.failure) {
                return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
              }
              if (state.status == BookingBranchesStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              final cubit = context.read<BookingBranchesCubit>();
              final sel = state.selected;
              return Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => Stack(
                        children: [
                          Container(color: const Color(0xFFE8F0EE)),
                          for (var i = 0; i < state.branches.length; i++)
                            Positioned(
                              left: state.branches[i].mapX * (box.maxWidth - 40),
                              top: state.branches[i].mapY * (box.maxHeight - 40),
                              child: GestureDetector(
                                key: Key('pin_${state.branches[i].id}'),
                                onTap: () => cubit.select(state.branches[i].id),
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor:
                                      state.branches[i].id == state.selectedId
                                          ? const Color(0xFF0F766E)
                                          : Colors.grey,
                                  child: Text(_digits('${i + 1}'),
                                      style: const TextStyle(
                                          color: Colors.white)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (sel != null)
                    Card(
                      margin: const EdgeInsets.all(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(sel.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15)),
                            Text(sel.open ? 'مفتوح' : 'مقفول',
                                style: TextStyle(
                                    color: sel.open
                                        ? const Color(0xFF0F766E)
                                        : Colors.red)),
                            Text(
                                '${sel.address} — يبعد ${_digits('${sel.distanceKm}')} كم — يقفل ${sel.closesAt}',
                                style: const TextStyle(fontSize: 12)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    onPressed: cubit.requestBooking,
                                    child: const Text('احجز في الفرع ده'),
                                  ),
                                ),
                                if (config.directionsEnabled) ...[
                                  const SizedBox(width: 8),
                                  OutlinedButton(
                                    onPressed: cubit.requestDirections,
                                    child: const Text('الاتجاهات'),
                                  ),
                                ],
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
      ),
    );
  }
}
