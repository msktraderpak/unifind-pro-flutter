// File: lib/models/app_models.dart
// Purpose: Data classes for Users, Lost/Found Items, and Handover Claim Tickets.
// Sections: [MODEL] AppUser | [MODEL] CampusItem | [MODEL] ClaimTicket

// ===== [MODEL] APP USER =====
// Represents a student or admin account stored in local SQLite
class AppUser {
  final int? id;
  final String fullName;
  final String rollNo;
  final String email;
  final String password;
  final String role; // "student" or "admin"

  const AppUser({
    this.id,
    required this.fullName,
    required this.rollNo,
    required this.email,
    required this.password,
    required this.role,
  });

  // Convert AppUser object into a SQLite row map
  Map<String, dynamic> toMap() => {
        'id': id,
        'full_name': fullName,
        'roll_no': rollNo,
        'email': email.trim().toLowerCase(),
        'password': password,
        'role': role,
      };

  // Build AppUser object from a SQLite row map
  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        id: map['id'] as int?,
        fullName: map['full_name'] as String,
        rollNo: map['roll_no'] as String,
        email: map['email'] as String,
        password: map['password'] as String,
        role: map['role'] as String,
      );
}

// ===== [MODEL] CAMPUS ITEM =====
// Represents a reported Lost or Found item on campus
class CampusItem {
  final int? id;
  final String type; // "lost" or "found"
  final String title;
  final String category;
  final String zone;
  final String description;
  final String dateText;
  final String reporterName;
  final String reporterRoll;
  final String? imagePath;
  final String status; // "Reported" | "Matched" | "Claimed" | "Handover"

  const CampusItem({
    this.id,
    required this.type,
    required this.title,
    required this.category,
    required this.zone,
    required this.description,
    required this.dateText,
    required this.reporterName,
    required this.reporterRoll,
    this.imagePath,
    this.status = 'Reported',
  });

  // Convert CampusItem object into a SQLite row map
  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'title': title,
        'category': category,
        'zone': zone,
        'description': description,
        'date_text': dateText,
        'reporter_name': reporterName,
        'reporter_roll': reporterRoll,
        'image_path': imagePath,
        'status': status,
      };

  // Build CampusItem object from a SQLite row map
  factory CampusItem.fromMap(Map<String, dynamic> map) => CampusItem(
        id: map['id'] as int?,
        type: map['type'] as String,
        title: map['title'] as String,
        category: map['category'] as String,
        zone: map['zone'] as String,
        description: map['description'] as String,
        dateText: map['date_text'] as String,
        reporterName: map['reporter_name'] as String,
        reporterRoll: map['reporter_roll'] as String,
        imagePath: map['image_path'] as String?,
        status: (map['status'] as String?) ?? 'Reported',
      );
}

// ===== [MODEL] CLAIM TICKET =====
// Verified handover ticket generated when a student claims a matching item
class ClaimTicket {
  final int? id;
  final String ticketCode; // e.g., UF-242148
  final String handoverPin; // 4-digit secret PIN
  final int itemId;
  final String itemTitle;
  final String zone;
  final String claimantName;
  final String claimantRoll;
  final int stage; // 0=Reported, 1=Matched, 2=Claimed, 3=Handover
  final String createdAt;

  const ClaimTicket({
    this.id,
    required this.ticketCode,
    required this.handoverPin,
    required this.itemId,
    required this.itemTitle,
    required this.zone,
    required this.claimantName,
    required this.claimantRoll,
    required this.stage,
    required this.createdAt,
  });

  // Convert ClaimTicket object into a SQLite row map
  Map<String, dynamic> toMap() => {
        'id': id,
        'ticket_code': ticketCode,
        'handover_pin': handoverPin,
        'item_id': itemId,
        'item_title': itemTitle,
        'zone': zone,
        'claimant_name': claimantName,
        'claimant_roll': claimantRoll,
        'stage': stage,
        'created_at': createdAt,
      };

  // Build ClaimTicket object from a SQLite row map
  factory ClaimTicket.fromMap(Map<String, dynamic> map) => ClaimTicket(
        id: map['id'] as int?,
        ticketCode: map['ticket_code'] as String,
        handoverPin: map['handover_pin'] as String,
        itemId: map['item_id'] as int,
        itemTitle: map['item_title'] as String,
        zone: map['zone'] as String,
        claimantName: map['claimant_name'] as String,
        claimantRoll: map['claimant_roll'] as String,
        stage: map['stage'] as int,
        createdAt: map['created_at'] as String,
      );
}