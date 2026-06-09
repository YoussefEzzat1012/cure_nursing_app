import '../../../../core/utils/booking_store.dart';
import '../../domain/entities/booking.dart';
import '../models/booking_model.dart';

abstract class BookingRemoteDataSource {
  Future<List<NursingServiceModel>> getServices();
  Future<List<TimeSlotModel>> getAvailableSlots(String serviceId, DateTime date);
  Future<BookingModel> createBooking({
    required String serviceId,
    required String slotId,
    required String patientNotes,
  });
}

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  static final _services = [
    NursingServiceModel(
      id: 'svc-1',
      name: 'Post-Surgical Care',
      description: 'Wound dressing, vitals monitoring and medication administration after surgery.',
      pricePerHour: 120,
      iconCode: 'health_and_safety',
    ),
    NursingServiceModel(
      id: 'svc-2',
      name: 'Elderly Home Care',
      description: 'Daily assistance, mobility support and companionship for elderly patients.',
      pricePerHour: 80,
      iconCode: 'elderly',
    ),
    NursingServiceModel(
      id: 'svc-3',
      name: 'IV Therapy',
      description: 'In-home intravenous fluid and medication by certified nurses.',
      pricePerHour: 150,
      iconCode: 'medication_liquid',
    ),
    NursingServiceModel(
      id: 'svc-4',
      name: 'Physical Therapy',
      description: 'Guided rehabilitation exercises and mobility improvement sessions.',
      pricePerHour: 100,
      iconCode: 'accessibility_new',
    ),
    NursingServiceModel(
      id: 'svc-5',
      name: 'Wound Management',
      description: 'Professional wound assessment, cleaning and dressing changes.',
      pricePerHour: 90,
      iconCode: 'healing',
    ),
    NursingServiceModel(
      id: 'svc-6',
      name: 'Diabetes Management',
      description: 'Blood sugar monitoring, insulin administration and diet guidance.',
      pricePerHour: 95,
      iconCode: 'monitor_heart',
    ),
  ];

  @override
  Future<List<NursingServiceModel>> getServices() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _services;
  }

  @override
  Future<List<TimeSlotModel>> getAvailableSlots(
    String serviceId,
    DateTime date,
  ) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.generate(6, (i) {
      final hour = 8 + (i * 2);
      final start = DateTime(date.year, date.month, date.day, hour);
      return TimeSlotModel(
        id: 'slot-$serviceId-$hour',
        startTime: start,
        endTime: start.add(const Duration(hours: 2)),
        isAvailable: hour != 10 && hour != 14,
      );
    });
  }

  @override
  Future<BookingModel> createBooking({
    required String serviceId,
    required String slotId,
    required String patientNotes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final service = _services.firstWhere(
      (s) => s.id == serviceId,
      orElse: () => _services.first,
    );

    final slotHour = int.tryParse(slotId.split('-').last) ?? 9;
    final now = DateTime.now();
    final slotStart = DateTime(now.year, now.month, now.day + 1, slotHour);

    final booking = BookingModel(
      id: 'bk-${DateTime.now().millisecondsSinceEpoch}',
      service: service,
      slot: TimeSlotModel(
        id: slotId,
        startTime: slotStart,
        endTime: slotStart.add(const Duration(hours: 2)),
        isAvailable: true,
      ),
      patientNotes: patientNotes,
      status: BookingStatus.confirmed,
      createdAt: now,
    );

    BookingStore.instance.add(booking);

    return booking;
  }
}
