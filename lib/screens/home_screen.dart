// File: lib/screens/home_screen.dart
// Purpose: Main Discover Feed with search, category chips, Lost/Found toggle,
//          dark mode switch, and Smart Auto-Match % badge.
// Sections: [FEED] State & Filters | [FEED] Item Cards | [FEED] Navigation

import 'dart:io';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/database_helper.dart';
import '../models/app_models.dart';
import '../services/match_engine.dart';
import '../services/session_service.dart';
import 'auth_screen.dart';
import 'item_detail_screen.dart';
import 'report_item_screen.dart';
import 'tracker_admin_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppUser currentUser;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.currentUser,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ===== [FEED] STATE & FILTERS =====
  List<CampusItem> _allItems = [];
  String _selectedType = 'all'; // all | lost | found
  String _selectedCategory = 'All';
  String _searchText = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  // Load items from local SQLite database
  Future<void> _loadItems() async {
    final items = await DatabaseHelper.instance.getAllItems();
    if (!mounted) return;
    setState(() {
      _allItems = items;
      _loading = false;
    });
  }

  // Apply search, Lost/Found toggle, and category filter
  List<CampusItem> get _filteredItems {
    return _allItems.where((item) {
      if (_selectedType != 'all' && item.type != _selectedType) return false;
      if (_selectedCategory != 'All' && item.category != _selectedCategory) {
        return false;
      }
      if (_searchText.trim().isNotEmpty) {
        final q = _searchText.toLowerCase();
        final hay = '${item.title} ${item.zone} ${item.category} ${item.description}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  // Log out and return to AuthScreen
  Future<void> _logout() async {
    await SessionService.clearUser();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          onToggleTheme: widget.onToggleTheme,
          isDarkMode: widget.isDarkMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('UniFind Pro', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(
              '${widget.currentUser.fullName} (${widget.currentUser.role.toUpperCase()})',
              style: const TextStyle(fontSize: 11.5, color: AppTheme.cyan),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Tracker & Admin',
            icon: const Icon(Icons.verified_rounded),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TrackerAdminScreen(currentUser: widget.currentUser),
                ),
              );
              _loadItems();
            },
          ),
          IconButton(
            tooltip: 'Toggle Dark/Light Mode',
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadItems,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // Search box
            TextField(
              onChanged: (v) => setState(() => _searchText = v),
              decoration: const InputDecoration(
                hintText: 'Search earbuds, ID card, IT Block...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 10),
            // Lost / Found toggle
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'all', label: Text('All')),
                ButtonSegment(value: 'lost', label: Text('Lost')),
                ButtonSegment(value: 'found', label: Text('Found')),
              ],
              selected: {_selectedType},
              onSelectionChanged: (s) => setState(() => _selectedType = s.first),
            ),
            const SizedBox(height: 10),
            // Category filter chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppTheme.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = AppTheme.categories[i];
                  final selected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('No items match your filter. Try tapping + Report.'),
                  ),
                ),
              )
            else
              // ===== [FEED] ITEM CARDS =====
              ...items.map((item) {
                final match = MatchEngine.findBestMatch(item, _allItems);
                final isLost = item.type == 'lost';
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ItemDetailScreen(
                            item: item,
                            match: match,
                            currentUser: widget.currentUser,
                          ),
                        ),
                      );
                      _loadItems();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Hero(
                            tag: 'item_hero_${item.id ?? item.title}',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: (item.imagePath != null &&
                                      File(item.imagePath!).existsSync())
                                  ? Image.file(
                                      File(item.imagePath!),
                                      width: 66,
                                      height: 66,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      width: 66,
                                      height: 66,
                                      color: (isLost
                                              ? AppTheme.lostRed
                                              : AppTheme.foundGreen)
                                          .withValues(alpha: 0.14),
                                      child: Icon(
                                        AppTheme.categoryIcon(item.category),
                                        color: isLost
                                            ? AppTheme.lostRed
                                            : AppTheme.foundGreen,
                                        size: 30,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isLost
                                            ? AppTheme.lostRed
                                            : AppTheme.foundGreen,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isLost ? 'LOST' : 'FOUND',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    if (match.scorePercent >= 40)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.gold.withValues(alpha: 0.22),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          '${match.scorePercent}% Match',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${item.zone} • ${item.dateText} • ${item.status}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
      // ===== [FEED] NAVIGATION TO REPORT SCREEN =====
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReportItemScreen(currentUser: widget.currentUser),
            ),
          );
          _loadItems();
        },
        icon: const Icon(Icons.add_circle_outline),
        label: const Text('Report Item'),
      ),
    );
  }
}