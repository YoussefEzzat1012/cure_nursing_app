import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/booking_store.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/domain/entities/booking.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  BookingStatus? _filter; // null = all

  List<Booking> get _allBookings {
    final now = DateTime.now();
    final store = BookingStore.instance.all.toList();
    final seeds = [
      BookingModel(
        id: 'bk-seed-1',
        service: NursingServiceModel(id: 'svc-2', name: 'Elderly Home Care', description: 'Daily assistance and mobility support.', pricePerHour: 80, iconCode: ''),
        slot: TimeSlotModel(id: 'sl-1', startTime: now.subtract(const Duration(days: 3, hours: 2)), endTime: now.subtract(const Duration(days: 3)), isAvailable: false),
        patientNotes: 'Morning routine assistance.',
        status: BookingStatus.completed,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      BookingModel(
        id: 'bk-seed-2',
        service: NursingServiceModel(id: 'svc-1', name: 'Post-Surgical Care', description: 'Wound dressing and vitals monitoring.', pricePerHour: 120, iconCode: ''),
        slot: TimeSlotModel(id: 'sl-2', startTime: now.subtract(const Duration(days: 7)), endTime: now.subtract(const Duration(days: 6, hours: 22)), isAvailable: false),
        patientNotes: 'Post knee surgery wound check.',
        status: BookingStatus.completed,
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      BookingModel(
        id: 'bk-seed-3',
        service: NursingServiceModel(id: 'svc-3', name: 'IV Therapy', description: 'In-home intravenous fluid administration.', pricePerHour: 150, iconCode: ''),
        slot: TimeSlotModel(id: 'sl-3', startTime: now.subtract(const Duration(days: 14)), endTime: now.subtract(const Duration(days: 13, hours: 22)), isAvailable: false),
        patientNotes: '',
        status: BookingStatus.cancelled,
        createdAt: now.subtract(const Duration(days: 15)),
      ),
    ];
    return [...store, ...seeds];
  }

  List<Booking> get _filtered {
    if (_filter == null) return _allBookings;
    return _allBookings.where((b) => b.status == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bookings = _filtered;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        title: const Text('Booking History'),
        actions: [
          if (_filter != null)
            TextButton(
              onPressed: () => setState(() => _filter = null),
              child: const Text('Clear', style: TextStyle(color: AppTheme.primary)),
            ),
        ],
      ),
      body: Column(
        children: [
          // filter chips
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _Chip(label: 'All', selected: _filter == null, onTap: () => setState(() => _filter = null)),
                  const SizedBox(width: 8),
                  _Chip(label: 'Confirmed', selected: _filter == BookingStatus.confirmed, color: Colors.blue,
                      onTap: () => setState(() => _filter = BookingStatus.confirmed)),
                  const SizedBox(width: 8),
                  _Chip(label: 'Pending', selected: _filter == BookingStatus.pending, color: Colors.orange,
                      onTap: () => setState(() => _filter = BookingStatus.pending)),
                  const SizedBox(width: 8),
                  _Chip(label: 'Completed', selected: _filter == BookingStatus.completed, color: Colors.grey,
                      onTap: () => setState(() => _filter = BookingStatus.completed)),
                  const SizedBox(width: 8),
                  _Chip(label: 'Cancelled', selected: _filter == BookingStatus.cancelled, color: Colors.red,
                      onTap: () => setState(() => _filter = BookingStatus.cancelled)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 1),

          // count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(children: [
              Text('${bookings.length} booking${bookings.length != 1 ? 's' : ''}',
                  style: TextStyle(fontSize: 13, color: Colors.grey[500], fontWeight: FontWeight.w500)),
            ]),
          ),

          // list
          Expanded(
            child: bookings.isEmpty
                ? _EmptyState(filter: _filter)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: bookings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) => _HistoryCard(
                      booking: bookings[i],
                      onTap: () => ctx.push('/booking-detail', extra: bookings[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.selected, this.color = AppTheme.primary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : Colors.grey[300]!),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.grey[600],
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;
  const _HistoryCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = _statusInfo(booking.status);
    final duration = booking.slot.endTime.difference(booking.slot.startTime).inHours;
    final total = booking.service.pricePerHour * duration;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEF2F0)),
        ),
        child: Column(
          children: [
            // top row
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      color: s.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(Icons.health_and_safety_outlined, color: s.color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(booking.service.name,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0D1F1A))),
                        const SizedBox(height: 3),
                        Text(
                          DateFormat('EEE, MMM d, yyyy').format(booking.slot.startTime),
                          style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: s.color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text(s.label, style: TextStyle(color: s.color, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),

            // divider
            const Divider(height: 1),

            // bottom info row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  _MiniInfo(icon: Icons.access_time_outlined,
                      value: '${DateFormat('h:mm a').format(booking.slot.startTime)}'),
                  const SizedBox(width: 16),
                  _MiniInfo(icon: Icons.timelapse_outlined, value: '${duration}h'),
                  const Spacer(),
                  Text('\$${total.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.primary)),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                ],
              ),
            ),

            // notes badge if present
            if (booking.patientNotes.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF4F7F5),
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                ),
                child: Row(children: [
                  const Icon(Icons.notes_outlined, size: 14, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(booking.patientNotes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ),
                ]),
              ),
          ],
        ),
      ),
    );
  }

  ({Color color, String label}) _statusInfo(BookingStatus s) => switch (s) {
        BookingStatus.pending => (color: Colors.orange, label: 'Pending'),
        BookingStatus.confirmed => (color: Colors.blue, label: 'Confirmed'),
        BookingStatus.inProgress => (color: Colors.green, label: 'In Progress'),
        BookingStatus.completed => (color: Colors.grey, label: 'Completed'),
        BookingStatus.cancelled => (color: Colors.red, label: 'Cancelled'),
      };
}

class _MiniInfo extends StatelessWidget {
  final IconData icon;
  final String value;
  const _MiniInfo({required this.icon, required this.value});
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 14, color: Colors.grey[400]),
        const SizedBox(width: 4),
        Text(value, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ]);
}

class _EmptyState extends StatelessWidget {
  final BookingStatus? filter;
  const _EmptyState({this.filter});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.history_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            filter == null ? 'No bookings yet' : 'No ${filter!.name} bookings',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text('Your booking history will appear here', style: TextStyle(fontSize: 13, color: Colors.grey[400])),
        ]),
      );
}
