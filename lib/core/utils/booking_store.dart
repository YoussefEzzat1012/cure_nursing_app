import '../../features/booking/domain/entities/booking.dart';
import '../../features/booking/data/models/booking_model.dart';

class BookingStore {
  BookingStore._();
  static final instance = BookingStore._();

  final List<Booking> _bookings = [];

  List<Booking> get all => List.unmodifiable(_bookings);

  void add(Booking booking) => _bookings.insert(0, booking);

  // cancels a booking by id — replaces it with a cancelled copy
  void cancel(String bookingId) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    final old = _bookings[idx];
    _bookings[idx] = BookingModel(
      id: old.id,
      service: old.service as NursingServiceModel,
      slot: old.slot as TimeSlotModel,
      patientNotes: old.patientNotes,
      status: BookingStatus.cancelled,
      createdAt: old.createdAt,
    );
  }

  void clearNew() => _bookings.clear();

  int get total => _bookings.length;
}
