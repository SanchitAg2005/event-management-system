# Technika QR Scanner App — Comprehensive Workflow & Operations Guide

## 1. Executive Summary & Overview
The **Technika QR Scanner App** is an offline-first, cryptographic mobile application built with Flutter & Drift (SQLite) for the **Technika 2026** festival. It automates ticket/pass verification, festival gate access, competition attendance, food coupon redemptions, team winner announcements, and volunteer management.

---

## 2. Core Architecture & Offline-First Design

```mermaid
flowchart TD
    A[Scanner / Manual Search] --> B[Decryption & Validation Pipeline]
    B -->|Verified Check-in| C[(Local Drift SQLite DB)]
    C --> D[Atomic Commit: Attendance + Outbox]
    D --> E[Sync Queue Worker]
    E -->|Network Available| F[(Supabase Cloud Database)]
    E -->|Offline| G[Persistent Local Queue: Auto-retry]
```

### Key Components:
1. **Cryptographic Engine**:
   - Accepts AES-256-GCM encrypted QRs (`TQ1.<iv_b64>.<ciphertext_b64>.<tag_b64>`).
   - Backward-compatible with plain JSON and raw Registration ID strings.
2. **Local Drift SQLite Database (`app_database.dart`)**:
   - Pre-bootstrapped with participants, event metadata, and contacts on login.
   - Guaranteed local check-in latencies under 50ms without network dependence.
3. **Outbox Queue Pattern**:
   - Check-ins, spot registrations, and winner entries are committed locally in atomic transactions and batched asynchronously to Supabase.
4. **Food Counter Master-Hub Architecture**:
   - Single-Authority counter prevents offline double-redemption of meals across multiple phones on the same local network using a lightweight embedded HTTP sync hub.

---

## 3. Role-Based Workflows & User Journeys

```mermaid
flowchart LR
    A[Login Screen] -->|Role: volunteer| B[Volunteer Portal]
    A -->|Role: admin| C[Admin Control Hub]

    B --> D[Event Scanner & Manual Entry]
    B --> E[Winner Declaration]
    B --> F[Food Coupon Authority]

    C --> G[Volunteer Roster & Duty Assignment]
    C --> H[Spot / Walk-in Registration Hub]
    C --> I[Full Event Lifecycle Management]
    C --> J[Diagnostics & Audit Stream]
```

### 3.1. Authentication & Bootstrapping
1. Volunteer/Admin opens the app and enters their **Volunteer ID** (or Phone) and **Password/PIN**.
2. **Offline Credentials Check**: If previously logged in, credentials verify against local hashed stores.
3. **Online Sync**: App pulls assigned event specifications, participant registry, and emergency SOS contacts.

---

### 3.2. Volunteer Workflow: Gate & Competition Check-in

#### A. Camera Scanning & Verification
1. Navigate to **Scanner View**.
2. Scan participant badge QR.
3. Decrypts AES-256-GCM payload and checks:
   - **Festival Gate Pass**: Verifies `has_festival_pass == true`.
   - **Event Access**: Verifies registration or category eligibility.
   - **Duplicate Check**: Prevents repeated check-in for the same event session.
4. Visual feedback:
   - 🟩 **Green (Approved)**: Success sound + vibration + participant details displayed.
   - 🟥 **Red (Denied / Duplicate)**: Reason displayed (e.g., *Already Checked In at 10:14 AM*).

#### B. Non-Technical / Cultural / Creative Events (Attendance Logic Bypassed)
- For non-technical events (Creative, Cultural, Special), camera scanning is disabled to avoid gate bottlenecks.
- **Attendance Verification Bypassed**: Volunteers do not need to scan participants first to declare winners. In the Winner Declaration view, all registered participants are immediately selectable and eligible.
- **Zero Participation Points**: Non-technical events **do not award attendance points**. Only Technical competition events award the +1 pt attendance bonus.
- **Campus Entry / Gate Pass Untouched**: Campus entry gates remain technical/system verification points and require explicit scanning of festival passes.

#### C. Manual Participant Search
- If a badge QR is damaged or unreadable, tap **Manual Search**.
- Search by Registration ID, Participant Name, Phone Number, or College.
- Verify participant and tap **Check In**.

---

### 3.3. Volunteer & Admin Workflow: Leaderboard & Winner Declaration

```mermaid
sequenceDiagram
    participant Admin as Volunteer / Admin
    participant App as QR App (Winner View)
    participant DB as SQLite Outbox
    participant Cloud as Supabase

    Admin->>App: Select Position (Winner / Runner-up)
    Admin->>App: Add Participant ID(s) (Solo or Multi-member Team)
    App->>DB: Atomic Upsert (event_id, position, registration_id)
    Admin->>App: Tap Sync Results
    DB->>Cloud: Batch Upsert to 'winners' Table
    Cloud-->>Admin: Leaderboard Updated (10pts Winner / 7pts Runner-up)
```

1. Select **Winner Declaration** from the bottom navigation or event dashboard.
2. The festival rules enforce two winning positions:
   - 🥇 **Winner**: 10 Points
   - 🥈 **Runner-up**: 7 Points
3. **Multi-Member Team Winner Entry**:
   - For team events (e.g., BGMI, Robo Wars, Group Dance), multiple participants can be assigned to the same winning position.
   - Add members using their Registration ID or search modal.
   - Remove accidental entries using the chip delete button (`X`).
4. **Attendance Points (+1 Point)**:
   - All participants marked present in Technical Events automatically gain +1 point for attendance on the master leaderboard.
5. Tap **Sync Results** to push winner declarations to Supabase.

---

### 3.4. Admin-Only Features

#### A. Volunteer Management & Duty Reassignment
- Navigate to **Volunteer Control**.
- **Live Search Bar**: Instantly filter volunteers by Name, Volunteer ID, Phone, or Assigned Event.
- **Assign Duty**: Select any event from the 47 festival events to reassign volunteer post.
- **Delete Volunteer**: Safely de-provision volunteers. Foreign keys use `SYSTEM_DELETED` fallback so historical scan logs are never orphaned.

#### B. Spot / Walk-In Registration Hub
- Exclusive to Admins (removed from volunteers to maintain data integrity).
- Input Name, College, Email, Phone, and Select Events.
- Generates a collision-resistant offline ID (`SPOT-XXXXXX`).
- Emits instantaneous badge confirmation and queues record for upload.

#### C. SOS & Emergency Response
- Instant floating SOS widget with direct calling to Police, Ambulance, Security Incharge, and Convener. Contacts dynamically sync from the Supabase `contacts` table.

---

## 4. Supabase Database Schema Synchronization

The complete schema is unified in `technika_master_unified_setup.sql`.

| Table | Primary Key | Key Rules & Constraints |
|---|---|---|
| `participants` | `registration_id` | Unique phone & email, stores college, payment, and QR payload |
| `events` | `event_id` | Stores category, team rules (`min_members`, `max_members`, `team_allowed`) |
| `attendance` | `id` (UUID) | Unique per `(event_id, registration_id)` |
| `winners` | `(event_id, position, registration_id)` | `position IN (1, 2)`; supports multiple members per team |
| `volunteers` | `id` (UUID) | Role: `admin` or `volunteer`; cascade safe |
| `food_redemptions` | `id` (UUID) | Strict atomic redemption tracking per meal session |

---

## 5. Build, Deployment & Operational Runbook

### Build Release APK
Run from PowerShell in the workspace root:
```powershell
cd 'c:\Users\agarw\Downloads\technika registration v.2\technika qr app'
& 'C:\Users\agarw\flutter\bin\flutter.bat' build apk --release
```
**Output Artifact:**
`technika qr app\build\app\outputs\flutter-apk\app-release.apk`

### Running Test Suite
```powershell
cd 'c:\Users\agarw\Downloads\technika registration v.2\technika qr app'
& 'C:\Users\agarw\flutter\bin\flutter.bat' test
```

### Pre-Event Checklist for Leads
1. **Supabase Verification**: Verify `technika_master_unified_setup.sql` has been executed on the live Supabase SQL Editor.
2. **Bootstrap Volunteers**: Pre-populate volunteer credentials and duties in Supabase `volunteers` table.
3. **Initial App Launch**: Ensure all volunteer devices connect to Wi-Fi/Mobile data once on morning of Day 1 to download all 47 events, participants, and encryption keys.
4. **Offline Mode**: App will operate completely offline during heavy network congestion.
5. **Evening Sync**: Connect devices to hotspot/Wi-Fi and tap **Sync All Outbox Data** to push all cached scans and winners to the live cloud leaderboard.

