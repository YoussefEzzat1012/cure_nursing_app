import 'package:equatable/equatable.dart';
import '../../../booking/domain/entities/booking.dart';

class DashboardData extends Equatable {
  final String userName;
  final int totalBookings;
  final int activeBookings;
  final List<Booking> recentBookings;

  const DashboardData({
    required this.userName,
    required this.totalBookings,
    required this.activeBookings,
    required this.recentBookings,
  });

  @override
  List<Object?> get props => [userName, totalBookings];
}
