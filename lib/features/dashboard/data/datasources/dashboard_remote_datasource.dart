import '../../../../core/utils/booking_store.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/domain/entities/booking.dart';
import '../../domain/entities/dashboard_data.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardData> getDashboard();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  static final _seedBookings = [
    BookingModel(
      id: 'bk-seed-1',
      service: NursingServiceModel(
        id: 'svc-2',
        name: 'Elderly Home Care',
        description: '',
        pricePerHour: 80,
        iconCode: 'elderly',
      ),
      slot: TimeSlotModel(
        id: 'slot-seed-1',
        startTime: DateTime.now().subtract(const Duration(days: 3, hours: 2)),
        endTime: DateTime.now().subtract(const Duration(days: 3)),
        isAvailable: false,
      ),
      patientNotes: 'Morning routine assistance.',
      status: BookingStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    BookingModel(
      id: 'bk-seed-2',
      service: NursingServiceModel(
        id: 'svc-1',
        name: 'Post-Surgical Care',
        description: '',
        pricePerHour: 120,
        iconCode: 'health_and_safety',
      ),
      slot: TimeSlotModel(
        id: 'slot-seed-2',
        startTime: DateTime.now().subtract(const Duration(days: 7)),
        endTime: DateTime.now().subtract(const Duration(days: 6, hours: 22)),
        isAvailable: false,
      ),
      patientNotes: 'Post knee surgery wound check.',
      status: BookingStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
  ];

  @override
  Future<DashboardData> getDashboard() async {
    await Future.delayed(const Duration(milliseconds: 500));

    final storeBookings = BookingStore.instance.all;
    final allBookings = [...storeBookings, ..._seedBookings];

    final activeCount = allBookings
        .where((b) =>
            b.status == BookingStatus.confirmed ||
            b.status == BookingStatus.pending)
        .length;

    return DashboardData(
      userName: 'Youssef',
      totalBookings: allBookings.length,
      activeBookings: activeCount,
      recentBookings: allBookings.take(10).toList(),
    );
  }
}
