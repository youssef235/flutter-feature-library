import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_search_config.dart';
import '../../domain/entities/search_venue.dart';
import '../cubit/booking_search_cubit.dart';
import '../widgets/search_format.dart';

/// البحث (design b11). Pure UI (rule 12).
class BookingSearchScreen extends StatelessWidget {
  const BookingSearchScreen({super.key, required this.config});

  final BookingSearchConfig config;

  static const _sortLabels = {
    SearchSort.nearest: 'الأقرب',
    SearchSort.rating: 'الأعلى تقييم',
    SearchSort.cheapest: 'الأرخص',
    SearchSort.open: 'مفتوح دلوقتي',
  };

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('البحث')),
        body: SafeArea(
          child: BlocBuilder<BookingSearchCubit, BookingSearchState>(
            builder: (context, state) {
              final cubit = context.read<BookingSearchCubit>();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    key: const Key('search_field'),
                    controller: TextEditingController(text: state.query)
                      ..selection = TextSelection.collapsed(
                          offset: state.query.length),
                    onSubmitted: cubit.searchFor,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder()),
                  ),
                  if (state.status == BookingSearchStatus.ready)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                          '${arabicDigits('${state.venues.length}')} نتايج قريبة منك',
                          style: const TextStyle(color: Colors.grey)),
                    ),
                  if (config.sortEnabled)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final e in _sortLabels.entries)
                          ChoiceChip(
                            label: Text(e.value),
                            selected: state.sort == e.key,
                            onSelected: (_) => cubit.setSort(e.key),
                          ),
                      ],
                    ),
                  if (state.status == BookingSearchStatus.loading)
                    const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator())),
                  if (state.status == BookingSearchStatus.failure)
                    Text(state.errorMessage ?? 'حصل خطأ',
                        style: const TextStyle(color: Colors.red)),
                  for (final v in state.venues)
                    Card(
                      child: ListTile(
                        onTap: () => cubit.select(v),
                        title: Text(v.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800)),
                        subtitle: Text(
                            '${v.category} — ${ratingLabel(v.rating)} — ${distanceLabel(v.distanceM)}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('من ${arabicDigits('${v.fromEgp}')} ج',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(v.availability,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF0F766E))),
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
