import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/booking.dart';
import '../cubit/booking_cubit.dart';

class BookingPage extends StatefulWidget {
  final String? preselectedServiceId;
  const BookingPage({super.key, this.preselectedServiceId});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => sl<BookingCubit>()..loadServices(),
      child: BlocConsumer<BookingCubit, BookingState>(
        listener: (ctx, state) {
          if (state is BookingError) {
            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red.shade700,
              behavior: SnackBarBehavior.floating,
            ));
          }
          if (state is BookingConfirmed) _showConfirmationDialog(ctx, state.booking);
        },
        builder: (ctx, state) => _buildBody(ctx, state),
      ),
    );
  }

  Widget _buildBody(BuildContext ctx, BookingState state) {
    if (state is ServicesLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (state is ServicesLoaded) return _ServicesScreen(services: state.services);
    if (state is SlotsLoading) return Scaffold(appBar: AppBar(title: Text(state.selectedService.name)), body: const Center(child: CircularProgressIndicator()));
    if (state is SlotsLoaded) return _SlotsScreen(service: state.selectedService, slots: state.slots, selectedDate: state.selectedDate);
    if (state is BookingReview) return _ReviewScreen(service: state.service, slot: state.slot, notesCtrl: _notesCtrl);
    if (state is BookingSubmitting) {
      return const Scaffold(
        body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Confirming your booking...'),
        ])),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Book a Service')),
      body: Center(child: FilledButton(onPressed: () => ctx.read<BookingCubit>().loadServices(), child: const Text('Retry'))),
    );
  }

  void _showConfirmationDialog(BuildContext ctx, Booking booking) {
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_outline, color: AppTheme.primary, size: 40),
              ),
              const SizedBox(height: 16),
              const Text('Booking Confirmed!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Your nurse has been scheduled', style: TextStyle(color: Colors.grey[500], fontSize: 14)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFF4F7F5), borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: [
                    _ConfirmRow(label: 'Service', value: booking.service.name),
                    const SizedBox(height: 8),
                    _ConfirmRow(label: 'Date', value: DateFormat('MMM d, yyyy').format(booking.slot.startTime)),
                    const SizedBox(height: 8),
                    _ConfirmRow(label: 'Time', value: DateFormat('h:mm a').format(booking.slot.startTime)),
                    const SizedBox(height: 8),
                    _ConfirmRow(label: 'ID', value: booking.id.substring(0, 12)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () { Navigator.pop(ctx); ctx.go('/dashboard'); },
                child: const Text('View Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final String label, value;
  const _ConfirmRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    ],
  );
}

// ---- Step 1: Services ----
class _ServicesScreen extends StatelessWidget {
  final List<NursingService> services;
  const _ServicesScreen({required this.services});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(title: const Text('Select a Service')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: services.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          final s = services[i];
          return GestureDetector(
            onTap: () => ctx.read<BookingCubit>().selectService(s, DateTime.now()),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEEF2F0)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.health_and_safety_outlined, color: AppTheme.primary, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0D1F1A))),
                        const SizedBox(height: 3),
                        Text(s.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('\$${s.pricePerHour.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.primary)),
                      Text('/hr', style: TextStyle(fontSize: 11, color: Colors.grey[400])),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---- Step 2: Slots ----
class _SlotsScreen extends StatelessWidget {
  final NursingService service;
  final List<TimeSlot> slots;
  final DateTime selectedDate;
  const _SlotsScreen({required this.service, required this.slots, required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    final available = slots.where((s) => s.isAvailable).toList();
    final unavailable = slots.where((s) => !s.isAvailable).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(title: Text(service.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEEF2F0))),
              child: Row(children: [
                const Icon(Icons.calendar_today_outlined, color: AppTheme.primary, size: 20),
                const SizedBox(width: 10),
                Text(DateFormat('EEEE, MMMM d').format(selectedDate), style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
            ),
            const SizedBox(height: 20),
            const Text('Available Slots', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 2.2, crossAxisSpacing: 10, mainAxisSpacing: 10),
              itemCount: available.length,
              itemBuilder: (ctx, i) {
                final slot = available[i];
                return GestureDetector(
                  onTap: () => ctx.read<BookingCubit>().selectSlot(service, slot),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        DateFormat('h:mm a').format(slot.startTime),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ),
                );
              },
            ),
            if (unavailable.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('Unavailable', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.grey)),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 2.2, crossAxisSpacing: 10, mainAxisSpacing: 10),
                itemCount: unavailable.length,
                itemBuilder: (_, i) => Container(
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
                  child: Center(
                    child: Text(DateFormat('h:mm a').format(unavailable[i].startTime), style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---- Step 3: Review ----
class _ReviewScreen extends StatelessWidget {
  final NursingService service;
  final TimeSlot slot;
  final TextEditingController notesCtrl;
  const _ReviewScreen({required this.service, required this.slot, required this.notesCtrl});

  @override
  Widget build(BuildContext context) {
    final duration = slot.endTime.difference(slot.startTime).inHours;
    final total = service.pricePerHour * duration;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(title: const Text('Review & Confirm')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEEF2F0))),
              child: Column(
                children: [
                  _ReviewRow(Icons.medical_services_outlined, 'Service', service.name),
                  const Divider(height: 20),
                  _ReviewRow(Icons.calendar_today_outlined, 'Date', DateFormat('EEE, MMM d').format(slot.startTime)),
                  const Divider(height: 20),
                  _ReviewRow(Icons.access_time_outlined, 'Time', '${DateFormat('h:mm a').format(slot.startTime)} – ${DateFormat('h:mm a').format(slot.endTime)}'),
                  const Divider(height: 20),
                  _ReviewRow(Icons.timelapse_outlined, 'Duration', '$duration hours'),
                  const Divider(height: 20),
                  Row(children: [
                    const Icon(Icons.attach_money_outlined, color: AppTheme.primary, size: 18),
                    const SizedBox(width: 10),
                    const Text('Total', style: TextStyle(color: Colors.grey, fontSize: 13)),
                    const Spacer(),
                    Text('\$${total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppTheme.primary)),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Patient Notes', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 10),
            TextField(
              controller: notesCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Describe any conditions, medications, or special requirements...',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => context.read<BookingCubit>().confirmBooking(
                    serviceId: service.id,
                    slotId: slot.id,
                    patientNotes: notesCtrl.text.trim(),
                  ),
              child: const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _ReviewRow(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: AppTheme.primary, size: 18),
      const SizedBox(width: 10),
      Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
      const Spacer(),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    ],
  );
}
