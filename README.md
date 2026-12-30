# UniFind Pro — GCUF Campus Lost & Found App

![UniFind Pro Team](assets/images/team_strip.png)

A **100% offline** mobile application built for **CIT-646 (Mobile Application Development)** at **Government College University Faisalabad (GCUF)**, allowing students and campus admins to report, auto-match, track, and verify lost & found items with zero internet or paid backend dependencies.

## User Journey & App Screen Flow

![User Journey and App Screen Flow](docs/user_journey_flow.png)

## Key Features

- **Unlimited Local Accounts & Roles:** Offline Register & Login in SQLite (`Student` and `Admin`) with persistent sessions via `shared_preferences`.
- **Smart Auto-Match Engine (Pure Dart):** Calculates match percentages (`0-99%`) across opposite types (`Lost` vs `Found`) using **Category (40%) + Campus Zone (30%) + Keywords (30%)**.
- **Interactive GCUF Campus Zone Map:** Tappable 6-zone grid (`IT Block`, `Library`, `Cafeteria`, `Admin`, `Parking`, `Main Ground`) with Camera/Gallery photo picker (`image_picker`).
- **Verified Claim Tickets, PIN & Barcode:** Generates unique Ticket IDs (`UF-242148`), 4-digit secret Handover PINs, `CustomPainter` barcodes, and a 4-stage live stepper (`Reported -> Matched -> Claimed -> Handover`).
- **Admin Dashboard & Viva Safety:** Native `CustomPainter` bar chart (Lost, Found, Matched, Handover) plus one-tap **Restore Demo Data** button.
- **Light / Dark Mode:** Material 3 theming persisted across app restarts.

## Tech Stack

| Component | Technology | Version |
| :--- | :--- | :--- |
| Framework | Flutter | 3.50.1 |
| Language | Dart | 3.14.0 |
| Local Database | SQLite (`sqflite`) | 2.3.3+1 |
| File Paths | `path` | 1.9.1 |
| Photo Picker | `image_picker` | 1.2.4 |
| Session & Theme | `shared_preferences` | 2.3.2 |
| UI Graphics | Built-in `CustomPainter` & Material 3 | Native |

## Demo Accounts (Pre-Seeded in SQLite)

| Name | Roll No | Email | Password | Role |
| :--- | :--- | :--- | :--- | :--- |
| Maryam Ch | 242182 | `maryam@gcuf.edu.pk` | `1234` | Student |
| Muhammad Shehryar Khan | 242148 | `shehryar@gcuf.edu.pk` | `1234` | Admin |
| Bilal Tahir | 242181 | `bilal@gcuf.edu.pk` | `1234` | Student |

*Note: Unlimited new Student or Admin accounts can be registered inside the app.*

## Project Structure

```text
lib/
  main.dart                     # Entry point & theme loader ([APP], [THEME])
  core/app_theme.dart           # Palettes, Light/Dark themes, zones & categories
  models/app_models.dart        # AppUser, CampusItem & ClaimTicket models
  data/database_helper.dart     # SQLite tables, demo seed, Auth & CRUD ([DB], [AUTH], [PIN])
  services/match_engine.dart    # Pure Dart Smart Auto-Match algorithm ([MATCH])
  services/session_service.dart # SharedPreferences session & theme storage
  widgets/custom_painters.dart  # Barcode, Stats Chart & Team Photo Strip painters
  screens/
    auth_screen.dart            # Splash, Login & Register screen
    home_screen.dart            # Discover Feed with search, filters & Match % badges
    item_detail_screen.dart     # Hero photo, side-by-side match & Claim button
    report_item_screen.dart     # Lost/Found form, photo picker & Campus Zone Map
    tracker_admin_screen.dart   # Tickets, PIN, barcode, stepper, chart & demo reset
```

## Documentation & Build

- **Project PDF Report (3 Pages):** [`docs/UniFind_Pro_Documentation.pdf`](docs/UniFind_Pro_Documentation.pdf)
- **Android Package ID:** `com.gcuf.unifind.unifind_campus` (`android-arm64`, 172.74 MB release APK)
- **Build Command:** `flutter build apk --release --target-platform android-arm64`

## Team & Course Info

- **Maryam Ch** — Roll No: `242182`
- **Muhammad Shehryar Khan** — Roll No: `242148`
- **Bilal Tahir** — Roll No: `242181`
- **Class:** BS-IT Shifted 5th (Morning B), GCUF | **Course:** CIT-646 (MAD) | **Instructor:** Miss Iram Ch