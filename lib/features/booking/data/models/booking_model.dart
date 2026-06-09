import '../../domain/entities/booking.dart';

class NursingServiceModel extends NursingService {
  const NursingServiceModel({
    required super.id,
    required super.name,
    required super.description,
    required super.pricePerHour,
    required super.iconCode,
  });

  factory NursingServiceModel.fromJson(Map<String, dynamic> json) =>
      NursingServiceModel(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        pricePerHour: (json['price_per_hour'] as num).toDouble(),
        iconCode: json['icon_code'] ?? 'health_and_safety',
      );
}

class TimeSlotModel extends TimeSlot {
  const TimeSlotModel({
    required super.id,
    required super.startTime,
    required super.endTime,
    required super.isAvailable,
  });

  factory TimeSlotModel.fromJson(Map<String, dynamic> json) => TimeSlotModel(
        id: json['id'],
        startTime: DateTime.parse(json['start_time']),
        endTime: DateTime.parse(json['end_time']),
        isAvailable: json['is_available'] as bool,
      );
}

class BookingModel extends Booking {
  const BookingModel({
    required super.id,
    required super.service,
    required super.slot,
    required super.patientNotes,
    required super.status,
    required super.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final statusMap = {
      'pending': BookingStatus.pending,
      'confirmed': BookingStatus.confirmed,
      'in_progress': BookingStatus.inProgress,
      'completed': BookingStatus.completed,
      'cancelled': BookingStatus.cancelled,
    };
    return BookingModel(
      id: json['id'],
      service: NursingServiceModel.fromJson(json['service']),
      slot: TimeSlotModel.fromJson(json['slot']),
      patientNotes: json['patient_notes'] ?? '',
      status: statusMap[json['status']] ?? BookingStatus.pending,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
