import '../entities/booking.dart';

abstract class BookingRepository {
  Future<List<NursingService>> getServices();
  Future<List<TimeSlot>> getAvailableSlots(String serviceId, DateTime date);
  Future<Booking> createBooking({
    required String serviceId,
    required String slotId,
    required String patientNotes,
  });
}
