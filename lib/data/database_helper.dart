// File: lib/data/database_helper.dart
// Purpose: 100% offline SQLite database for Users, Items, and Claim Tickets.
// Sections: [DB] Setup & Tables | [DB] Demo Seed | [AUTH] Login/Register | [DB] Items CRUD | [PIN] Claims CRUD

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/app_models.dart';

// ===== [DB] SETUP & TABLES =====
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  // Return existing database connection or open it once
  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'unifind_campus_pro.db');
    _database = await openDatabase(
      dbPath,
      version: 1,
      onCreate: _createTables,
    );
    return _database!;
  }

  // Create SQLite tables on first launch
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        roll_no TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        zone TEXT NOT NULL,
        description TEXT NOT NULL,
        date_text TEXT NOT NULL,
        reporter_name TEXT NOT NULL,
        reporter_roll TEXT NOT NULL,
        image_path TEXT,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE claims(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ticket_code TEXT UNIQUE NOT NULL,
        handover_pin TEXT NOT NULL,
        item_id INTEGER NOT NULL,
        item_title TEXT NOT NULL,
        zone TEXT NOT NULL,
        claimant_name TEXT NOT NULL,
        claimant_roll TEXT NOT NULL,
        stage INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await _seedDemoData(db);
  }

  // ===== [DB] DEMO SEED =====
  // Pre-loads realistic GCUF team accounts, matching Lost/Found items, and 1 sample ticket
  Future<void> _seedDemoData(Database db) async {
    final demoUsers = [
      const AppUser(
        fullName: 'Muhammad Shehryar Khan',
        rollNo: '242148',
        email: 'shehryar@gcuf.edu.pk',
        password: '1234',
        role: 'admin',
      ),
      const AppUser(
        fullName: 'Maryam Ch',
        rollNo: '242182',
        email: 'maryam@gcuf.edu.pk',
        password: '1234',
        role: 'student',
      ),
      const AppUser(
        fullName: 'Bilal Tahir',
        rollNo: '242181',
        email: 'bilal@gcuf.edu.pk',
        password: '1234',
        role: 'student',
      ),
    ];

    for (final u in demoUsers) {
      await db.insert('users', u.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    final demoItems = [
      const CampusItem(
        type: 'lost',
        title: 'Black Infinix Earbuds Case',
        category: 'Electronics',
        zone: 'IT Block',
        description:
            'Matte black earbuds charging case lost near Lab 3 charging desk.',
        dateText: '30 Dec 2026',
        reporterName: 'Maryam Ch',
        reporterRoll: '242182',
        status: 'Matched',
      ),
      const CampusItem(
        type: 'found',
        title: 'Black Earbuds Charging Case',
        category: 'Electronics',
        zone: 'IT Block',
        description:
            'Found matte black earbuds case beside IT Block Lab 3 keyboard.',
        dateText: '30 Dec 2026',
        reporterName: 'Bilal Tahir',
        reporterRoll: '242181',
        status: 'Matched',
      ),
      const CampusItem(
        type: 'lost',
        title: 'GCUF Student ID Card',
        category: 'ID Card',
        zone: 'Library',
        description: 'BS-IT 5th Semester student card in blue lanyard holder.',
        dateText: '29 Dec 2026',
        reporterName: 'Bilal Tahir',
        reporterRoll: '242181',
        status: 'Matched',
      ),
      const CampusItem(
        type: 'found',
        title: 'Blue Lanyard Student ID Card',
        category: 'ID Card',
        zone: 'Library',
        description: 'Picked up student ID card in blue lanyard on reading table.',
        dateText: '29 Dec 2026',
        reporterName: 'Muhammad Shehryar Khan',
        reporterRoll: '242148',
        status: 'Claimed',
      ),
      const CampusItem(
        type: 'lost',
        title: 'Brown Leather Wallet',
        category: 'Wallet',
        zone: 'Cafeteria',
        description: 'Slim brown leather wallet containing bus card and coins.',
        dateText: '28 Dec 2026',
        reporterName: 'Muhammad Shehryar Khan',
        reporterRoll: '242148',
        status: 'Reported',
      ),
      const CampusItem(
        type: 'found',
        title: 'Honda Bike Keys with Red Tag',
        category: 'Keys',
        zone: 'Parking',
        description: 'Two silver motorcycle keys attached to red fabric tag.',
        dateText: '28 Dec 2026',
        reporterName: 'Maryam Ch',
        reporterRoll: '242182',
        status: 'Reported',
      ),
      const CampusItem(
        type: 'lost',
        title: 'Flutter Dart Textbook',
        category: 'Books',
        zone: 'Main Ground',
        description: 'Spiral bound mobile development notes with yellow sticky tabs.',
        dateText: '27 Dec 2026',
        reporterName: 'Bilal Tahir',
        reporterRoll: '242181',
        status: 'Reported',
      ),
      const CampusItem(
        type: 'found',
        title: 'Grey Lenovo Laptop Bag',
        category: 'Bag',
        zone: 'Admin',
        description: 'Compact grey zip backpack found near Admin corridor bench.',
        dateText: '27 Dec 2026',
        reporterName: 'Muhammad Shehryar Khan',
        reporterRoll: '242148',
        status: 'Reported',
      ),
    ];

    for (final item in demoItems) {
      await db.insert('items', item.toMap());
    }

    // One ready-to-demo Claim Ticket for live viva inspection
    await db.insert(
      'claims',
      const ClaimTicket(
        ticketCode: 'UF-242148',
        handoverPin: '4821',
        itemId: 4,
        itemTitle: 'Blue Lanyard Student ID Card',
        zone: 'Library',
        claimantName: 'Bilal Tahir',
        claimantRoll: '242181',
        stage: 2,
        createdAt: '30 Dec 2026',
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // Restore clean demo dataset during viva with one tap
  Future<void> restoreDemoData() async {
    final db = await database;
    await db.delete('claims');
    await db.delete('items');
    await db.delete('users');
    await _seedDemoData(db);
  }

  // ===== [AUTH] LOGIN & REGISTER =====
  // Verify user credentials from SQLite users table
  Future<AppUser?> loginUser(String email, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  // Register a brand-new local student or admin account (unlimited users)
  Future<String?> registerUser(AppUser user) async {
    final db = await database;
    final existing = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [user.email.trim().toLowerCase()],
    );
    if (existing.isNotEmpty) {
      return 'This email is already registered.';
    }
    await db.insert('users', user.toMap());
    return null;
  }

  // Return total registered users count for Admin Dashboard
  Future<int> getUserCount() async {
    final db = await database;
    final res = await db.rawQuery('SELECT COUNT(*) AS cnt FROM users');
    return Sqflite.firstIntValue(res) ?? 0;
  }

  // ===== [DB] INSERT & FETCH ITEMS =====
  // Fetch all Lost/Found items newest first
  Future<List<CampusItem>> getAllItems() async {
    final db = await database;
    final rows = await db.query('items', orderBy: 'id DESC');
    return rows.map(CampusItem.fromMap).toList();
  }

  // Insert a new Lost or Found report into SQLite
  Future<int> insertItem(CampusItem item) async {
    final db = await database;
    return db.insert('items', item.toMap());
  }

  // Update status label (e.g. Reported -> Claimed -> Handover)
  Future<void> updateItemStatus(int itemId, String status) async {
    final db = await database;
    await db.update(
      'items',
      {'status': status},
      where: 'id = ?',
      whereArgs: [itemId],
    );
  }

  // ===== [PIN] CLAIMS & HANDOVER TICKETS =====
  // Save a newly generated claim ticket with unique ID and 4-digit PIN
  Future<void> insertClaim(ClaimTicket ticket) async {
    final db = await database;
    await db.insert(
      'claims',
      ticket.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await updateItemStatus(ticket.itemId, 'Claimed');
  }

  // Fetch all handover claim tickets newest first
  Future<List<ClaimTicket>> getAllClaims() async {
    final db = await database;
    final rows = await db.query('claims', orderBy: 'id DESC');
    return rows.map(ClaimTicket.fromMap).toList();
  }

  // Advance a claim stepper stage (e.g., Claimed -> Handover Verified)
  Future<void> updateClaimStage(int claimId, int itemId, int newStage) async {
    final db = await database;
    await db.update(
      'claims',
      {'stage': newStage},
      where: 'id = ?',
      whereArgs: [claimId],
    );
    if (newStage >= 3) {
      await updateItemStatus(itemId, 'Handover');
    }
  }
}