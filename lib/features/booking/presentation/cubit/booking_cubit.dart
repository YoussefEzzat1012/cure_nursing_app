import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/booking.dart';
import '../../domain/usecases/get_services_usecase.dart';
import '../../../../core/error/failures.dart';


abstract class BookingState extends Equatable {
  const BookingState();
  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {
  const BookingInitial();
}

class ServicesLoading extends BookingState {
  const ServicesLoading();
}

class ServicesLoaded extends BookingState {
  final List<NursingService> services;
  const ServicesLoaded(this.services);
  @override
  List<Object?> get props => [services];
}

class SlotsLoading extends BookingState {
  final NursingService selectedService;
  const SlotsLoading(this.selectedService);
  @override
  List<Object?> get props => [selectedService];
}

class SlotsLoaded extends BookingState {
  final NursingService selectedService;
  final List<TimeSlot> slots;
  final DateTime selectedDate;
  const SlotsLoaded({
    required this.selectedService,
    required this.slots,
    required this.selectedDate,
  });
  @override
  List<Object?> get props => [selectedService, slots, selectedDate];
}

// step 3 — user filling notes & confirming
class BookingReview extends BookingState {
  final NursingService service;
  final TimeSlot slot;
  const BookingReview({required this.service, required this.slot});
  @override
  List<Object?> get props => [service, slot];
}

class BookingSubmitting extends BookingState {
  const BookingSubmitting();
}

class BookingConfirmed extends BookingState {
  final Booking booking;
  const BookingConfirmed(this.booking);
  @override
  List<Object?> get props => [booking];
}

class BookingError extends BookingState {
  final String message;
  const BookingError(this.message);
  @override
  List<Object?> get props => [message];
}


class BookingCubit extends Cubit<BookingState> {
  final GetServicesUseCase _getServices;
  final GetSlotsUseCase _getSlots;
  final CreateBookingUseCase _createBooking;

  BookingCubit({
    required GetServicesUseCase getServices,
    required GetSlotsUseCase getSlots,
    required CreateBookingUseCase createBooking,
  })  : _getServices = getServices,
        _getSlots = getSlots,
        _createBooking = createBooking,
        super(const BookingInitial());

  Future<void> loadServices() async {
    emit(const ServicesLoading());
    try {
      final services = await _getServices();
      emit(ServicesLoaded(services));
    } on Failure catch (f) {
      emit(BookingError(f.message));
    }
  }

  Future<void> selectService(NursingService service, DateTime date) async {
    emit(SlotsLoading(service));
    try {
      final slots = await _getSlots(service.id, date);
      emit(SlotsLoaded(
        selectedService: service,
        slots: slots,
        selectedDate: date,
      ));
    } on Failure catch (f) {
      emit(BookingError(f.message));
    }
  }

  void selectSlot(NursingService service, TimeSlot slot) {
    emit(BookingReview(service: service, slot: slot));
  }

  Future<void> confirmBooking({
    required String serviceId,
    required String slotId,
    required String patientNotes,
  }) async {
    emit(const BookingSubmitting());
    try {
      final booking = await _createBooking(
        serviceId: serviceId,
        slotId: slotId,
        patientNotes: patientNotes,
      );
      emit(BookingConfirmed(booking));
    } on Failure catch (f) {
      emit(BookingError(f.message));
    }
  }

  void reset() => emit(const BookingInitial());
}
