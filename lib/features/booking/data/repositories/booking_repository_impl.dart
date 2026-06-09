import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_datasource.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource _remote;
  BookingRepositoryImpl(this._remote);

  @override
  Future<List<NursingService>> getServices() => _remote.getServices();

  @override
  Future<List<TimeSlot>> getAvailableSlots(String serviceId, DateTime date) =>
      _remote.getAvailableSlots(serviceId, date);

  @override
  Future<Booking> createBooking({
    required String serviceId,
    required String slotId,
    required String patientNotes,
  }) =>
      _remote.createBooking(
        serviceId: serviceId,
        slotId: slotId,
        patientNotes: patientNotes,
      );
}
