import '../../domain/entities/branch.dart';
import '../../domain/repositories/booking_branches_repository.dart';

/// Offline branches mirroring the backend sample data.
final class FakeBookingBranchesRepository implements BookingBranchesRepository {
  @override
  Future<List<Branch>> list() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return const [
      Branch(
          id: 'br-dokki',
          name: 'صالون إليجانس — فرع الدقي',
          address: '١٢ ش التحرير',
          distanceKm: 1.2,
          closesAt: '١١ م',
          open: true,
          mapX: 0.72,
          mapY: 0.32),
      Branch(
          id: 'br-mohandessin',
          name: 'صالون إليجانس — فرع المهندسين',
          address: '٢٤ ش جامعة الدول',
          distanceKm: 3.4,
          closesAt: '١٠ م',
          open: true,
          mapX: 0.34,
          mapY: 0.78),
    ];
  }
}
