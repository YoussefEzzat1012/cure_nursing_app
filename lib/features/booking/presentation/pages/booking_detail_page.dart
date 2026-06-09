import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/booking_store.dart';
import '../../domain/entities/booking.dart';

class BookingDetailPage extends StatefulWidget {
  final Booking booking;
  const BookingDetailPage({super.key, required this.booking});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  late Booking _booking;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
  }

  @override
  Widget build(BuildContext context) {
    final statusInfo = _statusInfo(_booking.status);
    final duration = _booking.slot.endTime.difference(_booking.slot.startTime).inHours;
    final total = _booking.service.pricePerHour * duration;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A9B6E), Color(0xFF0A6E4E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 52),
                    Container(
                      width: 68, height: 68,
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                      child: const Icon(Icons.health_and_safety_outlined, color: Colors.white, size: 34),
                    ),
                    const SizedBox(height: 10),
                    Text(_booking.service.name,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusInfo.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusInfo.color.withOpacity(0.5)),
                      ),
                      child: Text(statusInfo.label,
                          style: TextStyle(color: statusInfo.color, fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // booking id
                  _InfoCard(child: Row(children: [
                    const Icon(Icons.tag, size: 16, color: AppTheme.primary),
                    const SizedBox(width: 8),
                    Text('Booking ID', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                    const Spacer(),
                    Text(_booking.id, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ])),
                  const SizedBox(height: 16),

                  const _SectionTitle('Appointment'),
                  const SizedBox(height: 10),
                  _InfoCard(child: Column(children: [
                    _Row(Icons.calendar_today_outlined, 'Date',
                        DateFormat('EEEE, MMMM d, yyyy').format(_booking.slot.startTime)),
                    const Divider(height: 20),
                    _Row(Icons.access_time_outlined, 'Time',
                        '${DateFormat('h:mm a').format(_booking.slot.startTime)} – ${DateFormat('h:mm a').format(_booking.slot.endTime)}'),
                    const Divider(height: 20),
                    _Row(Icons.timelapse_outlined, 'Duration', '$duration hours'),
                  ])),
                  const SizedBox(height: 16),

                  const _SectionTitle('Service & Payment'),
                  const SizedBox(height: 10),
                  _InfoCard(child: Column(children: [
                    _Row(Icons.medical_services_outlined, 'Service', _booking.service.name),
                    const Divider(height: 20),
                    _Row(Icons.attach_money_outlined, 'Rate',
                        '\$${_booking.service.pricePerHour.toStringAsFixed(0)}/hr'),
                    const Divider(height: 20),
                    Row(children: [
                      const Icon(Icons.receipt_long_outlined, size: 18, color: AppTheme.primary),
                      const SizedBox(width: 12),
                      Text('Total', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                      const Spacer(),
                      Text('\$${total.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppTheme.primary)),
                    ]),
                  ])),
                  const SizedBox(height: 16),

                  if (_booking.patientNotes.isNotEmpty) ...[
                    const _SectionTitle('Patient Notes'),
                    const SizedBox(height: 10),
                    _InfoCard(child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.notes_outlined, size: 18, color: AppTheme.primary),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_booking.patientNotes,
                            style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.5))),
                      ],
                    )),
                    const SizedBox(height: 16),
                  ],

                  _InfoCard(child: _Row(Icons.history_outlined, 'Booked on',
                      DateFormat('MMM d, yyyy • h:mm a').format(_booking.createdAt))),
                  const SizedBox(height: 32),

                  // cancel button
                  if (_booking.status == BookingStatus.pending ||
                      _booking.status == BookingStatus.confirmed)
                    OutlinedButton.icon(
                      onPressed: () => _confirmCancel(context),
                      icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                      label: const Text('Cancel Booking', style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Icon(Icons.warning_amber_rounded, size: 52, color: Colors.orange),
            const SizedBox(height: 12),
            const Text('Cancel Booking?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500], height: 1.5)),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Keep it'))),
              const SizedBox(width: 12),
              Expanded(child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  // update store
                  BookingStore.instance.cancel(_booking.id);
                  Navigator.pop(context); // close sheet
                  // update local state so UI reflects immediately
                  setState(() {
                    _booking = BookingStore.instance.all
                        .firstWhere((b) => b.id == _booking.id, orElse: () => _booking);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('Booking cancelled'),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ));
                },
                child: const Text('Yes, Cancel'),
              )),
            ]),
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

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) =>
      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF0D1F1A)));
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  const _InfoCard({required this.child});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEF2F0)),
        ),
        child: child,
      );
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _Row(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
        const Spacer(),
        Flexible(
          child: Text(value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF0D1F1A)),
              textAlign: TextAlign.right),
        ),
      ]);
}
