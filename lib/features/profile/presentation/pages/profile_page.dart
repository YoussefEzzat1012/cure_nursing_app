import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/booking_store.dart';
import '../../../../core/utils/session_store.dart';
import '../../../booking/domain/entities/booking.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = SessionStore.instance.user;
    final name = user?.name ?? 'User';
    final email = user?.email ?? '';
    final phone = user?.phone ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    final allBookings = BookingStore.instance.all.toList();
    final completed = allBookings.where((b) => b.status == BookingStatus.completed).length + 2; // +2 seeds
    final active = allBookings.where((b) =>
        b.status == BookingStatus.confirmed || b.status == BookingStatus.pending).length;
    final total = allBookings.length + 3; // +3 seeds

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: CustomScrollView(
        slivers: [
          // hero header
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 64, 24, 32),
              child: Column(
                children: [
                  // avatar
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 88, height: 88,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
                        ),
                        child: Center(
                          child: Text(initial, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white)),
                        ),
                      ),
                      Container(
                        width: 28, height: 28,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.edit_outlined, size: 15, color: AppTheme.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(email, style: const TextStyle(color: Colors.white60, fontSize: 13)),
                  const SizedBox(height: 24),

                  // stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StatBubble(label: 'Total', value: '$total'),
                      Container(width: 1, height: 36, color: Colors.white24),
                      _StatBubble(label: 'Active', value: '$active'),
                      Container(width: 1, height: 36, color: Colors.white24),
                      _StatBubble(label: 'Done', value: '$completed'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // personal info
                  _Label('Personal Information'),
                  const SizedBox(height: 10),
                  _Card(children: [
                    _InfoTile(icon: Icons.person_outline, label: 'Full Name', value: name),
                    _InfoTile(icon: Icons.email_outlined, label: 'Email', value: email.isEmpty ? '—' : email),
                    _InfoTile(icon: Icons.phone_outlined, label: 'Phone', value: phone.isEmpty ? '—' : phone),
                    _InfoTile(icon: Icons.badge_outlined, label: 'Patient ID', value: user?.id ?? '—', last: true),
                  ]),
                  const SizedBox(height: 24),

                  // history quick access
                  _Label('Medical Activity'),
                  const SizedBox(height: 10),
                  _HistoryPreview(onViewAll: () => context.push('/history')),
                  const SizedBox(height: 24),

                  // settings
                  _Label('Settings'),
                  const SizedBox(height: 10),
                  _Card(children: [
                    _ActionTile(icon: Icons.history_outlined, label: 'Full Booking History',
                        color: AppTheme.primary, onTap: () => context.push('/history')),
                    _ActionTile(icon: Icons.notifications_outlined, label: 'Notifications', color: Colors.orange),
                    _ActionTile(icon: Icons.security_outlined, label: 'Privacy & Security', color: Colors.blue),
                    _ActionTile(icon: Icons.help_outline, label: 'Help & Support', color: Colors.teal, last: true),
                  ]),
                  const SizedBox(height: 16),

                  _Card(children: [
                    _InfoTile(icon: Icons.info_outline, label: 'App Version', value: '1.0.0'),
                    _ActionTile(icon: Icons.logout, label: 'Sign Out', color: Colors.red, last: true,
                        onTap: () => _confirmLogout(context)),
                  ]),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Icon(Icons.logout_rounded, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            const Text('Sign Out?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('You will need to log in again to access your account.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[500], height: 1.5, fontSize: 14)),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
              const SizedBox(width: 12),
              Expanded(child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  SessionStore.instance.clear();
                  Navigator.pop(context);
                  context.go('/login');
                },
                child: const Text('Sign Out'),
              )),
            ]),
          ],
        ),
      ),
    );
  }
}

// ---- History Preview widget on profile ----
class _HistoryPreview extends StatelessWidget {
  final VoidCallback onViewAll;
  const _HistoryPreview({required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final bookings = BookingStore.instance.all.take(2).toList();
    // add seed if store empty
    final now = DateTime.now();
    if (bookings.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEEF2F0)),
        ),
        child: Row(children: [
          const Icon(Icons.history_outlined, color: AppTheme.primary),
          const SizedBox(width: 12),
          const Expanded(child: Text('View your full booking history', style: TextStyle(fontWeight: FontWeight.w500))),
          TextButton(onPressed: onViewAll, child: const Text('View All')),
        ]),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEF2F0)),
      ),
      child: Column(
        children: [
          ...bookings.map((b) => _PreviewTile(booking: b)),
          InkWell(
            onTap: onViewAll,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text('View All History', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  final Booking booking;
  const _PreviewTile({required this.booking});

  @override
  Widget build(BuildContext context) {
    final s = _status(booking.status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEF2F0)))),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: s.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(Icons.health_and_safety_outlined, size: 18, color: s.color),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(booking.service.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Text(DateFormat('MMM d, h:mm a').format(booking.slot.startTime),
              style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: s.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Text(s.label, style: TextStyle(color: s.color, fontSize: 10, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }

  ({Color color, String label}) _status(BookingStatus s) => switch (s) {
        BookingStatus.pending => (color: Colors.orange, label: 'Pending'),
        BookingStatus.confirmed => (color: Colors.blue, label: 'Confirmed'),
        BookingStatus.inProgress => (color: Colors.green, label: 'In Progress'),
        BookingStatus.completed => (color: Colors.grey, label: 'Completed'),
        BookingStatus.cancelled => (color: Colors.red, label: 'Cancelled'),
      };
}

// ---- helpers ----
class _StatBubble extends StatelessWidget {
  final String label, value;
  const _StatBubble({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(children: [
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
    ]),
  );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF6B8C7E), letterSpacing: 0.3));
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEF2F0))),
    child: Column(children: children),
  );
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final bool last;
  const _InfoTile({required this.icon, required this.label, required this.value, this.last = false});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, size: 20, color: AppTheme.primary),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 13)),
          const Spacer(),
          Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF0D1F1A)),
              textAlign: TextAlign.right, overflow: TextOverflow.ellipsis)),
        ]),
      ),
      if (!last) const Divider(height: 1, indent: 50),
    ],
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool last;
  const _ActionTile({required this.icon, required this.label, required this.color, this.onTap, this.last = false});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF0D1F1A)))),
            Icon(Icons.chevron_right, color: Colors.grey[300], size: 20),
          ]),
        ),
      ),
      if (!last) const Divider(height: 1, indent: 64),
    ],
  );
}
