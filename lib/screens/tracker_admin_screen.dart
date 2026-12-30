// File: lib/screens/tracker_admin_screen.dart
// Purpose: Verified Claim Tickets (Ticket ID + 4-digit PIN + Barcode + Stepper)
//          plus Admin CustomPainter Chart & Restore Demo Data safety button.
// Sections: [PIN] Claim Tickets | [ADMIN] Stats Chart | [DB] Restore Demo

import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/database_helper.dart';
import '../models/app_models.dart';
import '../widgets/custom_painters.dart';

class TrackerAdminScreen extends StatefulWidget {
  final AppUser currentUser;
  const TrackerAdminScreen({super.key, required this.currentUser});

  @override
  State<TrackerAdminScreen> createState() => _TrackerAdminScreenState();
}

class _TrackerAdminScreenState extends State<TrackerAdminScreen> {
  List<ClaimTicket> _claims = [];
  List<CampusItem> _items = [];
  int _userCount = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    final claims = await DatabaseHelper.instance.getAllClaims();
    final items = await DatabaseHelper.instance.getAllItems();
    final uCount = await DatabaseHelper.instance.getUserCount();
    if (!mounted) return;
    setState(() {
      _claims = claims;
      _items = items;
      _userCount = uCount;
    });
  }

  // ===== [DB] RESTORE DEMO DATA =====
  Future<void> _restoreDemo() async {
    await DatabaseHelper.instance.restoreDemoData();
    await _loadDashboard();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Clean demo data restored!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lostCount = _items.where((i) => i.type == 'lost').length;
    final foundCount = _items.where((i) => i.type == 'found').length;
    final matchedCount = _items.where((i) => i.status == 'Matched').length;
    final handoverCount = _items.where((i) => i.status == 'Handover').length;

    return Scaffold(
      appBar: AppBar(title: const Text('Claim Tracker & Admin')),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // ===== [ADMIN] STATS CHART =====
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Campus Summary (Offline SQLite)',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        Text(
                          'Users: $_userCount',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.navy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    StatsBarChart(
                      lostCount: lostCount,
                      foundCount: foundCount,
                      matchedCount: matchedCount,
                      handoverCount: handoverCount,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Verified Handover Tickets',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 8),
            // ===== [PIN] CLAIM TICKET CARDS =====
            if (_claims.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('No claims yet. Claim an item from details.')),
                ),
              )
            else
              ..._claims.map((c) {
                const stages = ['Reported', 'Matched', 'Claimed', 'Handover'];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              c.ticketCode,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: AppTheme.navy,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.gold.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'PIN: ${c.handoverPin}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(c.itemTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${c.zone} • ${c.claimantName} (${c.claimantRoll})',
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 10),
                        // Live progress stepper row
                        Row(
                          children: List.generate(4, (i) {
                            final active = i <= c.stage;
                            return Expanded(
                              child: Column(
                                children: [
                                  Icon(
                                    active
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    size: 18,
                                    color: active ? AppTheme.foundGreen : Colors.grey,
                                  ),
                                  Text(
                                    stages[i],
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 10),
                        TicketBarcode(code: c.ticketCode),
                        if (c.stage < 3) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await DatabaseHelper.instance
                                    .updateClaimStage(c.id ?? 0, c.itemId, 3);
                                _loadDashboard();
                              },
                              icon: const Icon(Icons.done_all_rounded),
                              label: const Text('Mark Handover Complete'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 8),
            const TeamPhotoStrip(height: 100),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _restoreDemo,
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Restore Demo Data (Viva Safety)'),
            ),
          ],
        ),
      ),
    );
  }
}