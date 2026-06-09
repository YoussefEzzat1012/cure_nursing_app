import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class GetServicesUseCase {
  final BookingRepository _repo;
  GetServicesUseCase(this._repo);

  Future<List<NursingService>> call() => _repo.getServices();
}

class GetSlotsUseCase {
  final BookingRepository _repo;
  GetSlotsUseCase(this._repo);

  Future<List<TimeSlot>> call(String serviceId, DateTime date) =>
      _repo.getAvailableSlots(serviceId, date);
}

class CreateBookingUseCase {
  final BookingRepository _repo;
  CreateBookingUseCase(this._repo);

  Future<Booking> call({
    required String serviceId,
    required String slotId,
    required String patientNotes,
  }) =>
      _repo.createBooking(
        serviceId: serviceId,
        slotId: slotId,
        patientNotes: patientNotes,
      );
}
