import 'package:equatable/equatable.dart';

class NursingService extends Equatable {
  final String id;
  final String name;
  final String description;
  final double pricePerHour;
  final String iconCode; // e.g. 'medication', 'elderly'

  const NursingService({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerHour,
    required this.iconCode,
  });

  @override
  List<Object?> get props => [id];
}

class TimeSlot extends Equatable {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAvailable;

  const TimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  @override
  List<Object?> get props => [id];
}

enum BookingStatus { pending, confirmed, inProgress, completed, cancelled }

class Booking extends Equatable {
  final String id;
  final NursingService service;
  final TimeSlot slot;
  final String patientNotes;
  final BookingStatus status;
  final DateTime createdAt;

  const Booking({
    required this.id,
    required this.service,
    required this.slot,
    required this.patientNotes,
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id];
}
