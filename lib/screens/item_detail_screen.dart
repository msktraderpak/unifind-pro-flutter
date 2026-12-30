// File: lib/screens/item_detail_screen.dart
// Purpose: Show item details with Hero photo, Smart Auto-Match comparison,
//          and one-tap Claim Item ticket generator.
// Sections: [MATCH] Comparison Card | [PIN] Generate Claim Ticket

import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/database_helper.dart';
import '../models/app_models.dart';
import '../services/match_engine.dart';
import 'tracker_admin_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  final CampusItem item;
  final MatchResult match;
  final AppUser currentUser;

  const ItemDetailScreen({
    super.key,
    required this.item,
    required this.match,
    required this.currentUser,
  });

  // ===== [PIN] GENERATE CLAIM TICKET =====
  Future<void> _claimItem(BuildContext context) async {
    final pin = (1000 + Random().nextInt(9000)).toString();
    final ticketCode = 'UF-${currentUser.rollNo}-${pin.substring(2)}';
    final ticket = ClaimTicket(
      ticketCode: ticketCode,
      handoverPin: pin,
      itemId: item.id ?? 0,
      itemTitle: item.title,
      zone: item.zone,
      claimantName: currentUser.fullName,
      claimantRoll: currentUser.rollNo,
      stage: 2, // Claimed
      createdAt: '30 Dec 2026',
    );
    await DatabaseHelper.instance.insertClaim(ticket);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ticket $ticketCode created! PIN: $pin')),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TrackerAdminScreen(currentUser: currentUser),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLost = item.type == 'lost';
    return Scaffold(
      appBar: AppBar(title: const Text('Item Details & Match')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: 'item_hero_${item.id ?? item.title}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: (item.imagePath != null && File(item.imagePath!).existsSync())
                    ? Image.file(
                        File(item.imagePath!),
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 170,
                        color: AppTheme.navy,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              AppTheme.categoryIcon(item.category),
                              size: 62,
                              color: AppTheme.cyan,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${item.category} • ${item.zone}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Chip(
                          backgroundColor: isLost ? AppTheme.lostRed : AppTheme.foundGreen,
                          label: Text(
                            isLost ? 'LOST ITEM' : 'FOUND ITEM',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          item.status,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(item.description, style: const TextStyle(fontSize: 14)),
                    const Divider(height: 22),
                    Text('Campus Zone: ${item.zone}'),
                    Text('Reported By: ${item.reporterName} (${item.reporterRoll})'),
                    Text('Date: ${item.dateText}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // ===== [MATCH] SIDE-BY-SIDE COMPARISON CARD =====
            if (match.matchedItem != null)
              Card(
                color: AppTheme.navy,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.auto_awesome, color: AppTheme.gold),
                          const SizedBox(width: 8),
                          Text(
                            'Smart Match: ${match.scorePercent}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        match.reason,
                        style: const TextStyle(color: AppTheme.cyan, fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _CompareBox(
                              label: item.type.toUpperCase(),
                              title: item.title,
                              zone: item.zone,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(Icons.compare_arrows, color: AppTheme.gold),
                          ),
                          Expanded(
                            child: _CompareBox(
                              label: match.matchedItem!.type.toUpperCase(),
                              title: match.matchedItem!.title,
                              zone: match.matchedItem!.zone,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.navy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _claimItem(context),
              icon: const Icon(Icons.verified_user_rounded),
              label: const Text('Claim Item & Generate Handover Ticket'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareBox extends StatelessWidget {
  final String label;
  final String title;
  final String zone;
  const _CompareBox({
    required this.label,
    required this.title,
    required this.zone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.navyLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.gold,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          Text(zone, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      ),
    );
  }
}