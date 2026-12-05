# Technika Volunteer Scanner Mobile App (Android & iOS)

Production-grade, offline-first mobile application for Technika event volunteers to authenticate, download strictly event-scoped data, scan participant QR codes, mark attendance in sub-300ms, declare competition winners, and receive broadcast notifications.

---

## 🏗️ Architecture & Technology Stack

- **Framework**: Flutter (Latest Stable) & Dart
- **State Management**: Flutter Riverpod (`flutter_riverpod`)
- **Navigation & Routing**: GoRouter (`go_router`)
- **Offline Storage**: Drift SQLite ORM (`drift`, `drift_flutter`)
- **Camera & Scanner**: Mobile Scanner (`mobile_scanner`)
- **Networking**: Dio (`dio`) with JWT Auth & Device Telemetry Interceptors
- **Security**: Flutter Secure Storage (`flutter_secure_storage`)
- **Crypto & QR**: AES-256 Decryption (`encrypt`, `crypto`)
- **UI System**: Material 3 OLED Dark Theme (High-contrast, large 60px touch targets)

```
lib/
├── core/
│   ├── api/            # Dio ApiClient with device telemetry headers
│   ├── config/         # Server URLs & app constants
│   ├── database/       # Drift SQLite (AppDatabase, tables, DAOs)
│   ├── services/       # SecureStorage, DeviceInfo, Connectivity, Haptics
│   ├── theme/          # Material 3 Dark Theme
│   └── utils/          # QR Decoder (Plain, JSON, AES-256)
├── features/
│   ├── auth/           # Login, telemetry, auto-scoped event bootstrap
│   ├── dashboard/      # Operational metrics & one-tap actions
│   ├── scanner/        # Distraction-free full-screen camera & auto-resume
│   ├── attendance/     # Idempotent offline marking & sync queuing
│   ├── winners/        # Present-only winner declaration & search
│   ├── notifications/  # Broadcast announcement board (no read receipts)
│   ├── sos/            # 1-tap call, copy, and WhatsApp emergency dial
│   ├── sync/           # Bi-directional sync queue processor
│   └── settings/       # Minimal settings & secure data wipe
└── shared/
    ├── routes/         # Authenticated GoRouter navigation shell
    └── widgets/        # Permanent Online/Offline Status Pill
```

---

## ⚡ Key Operational Workflows

### 1. Zero-Friction Authentication & Bootstrap
- On login (`POST /login`), the app transmits:
  - `volunteerId`, `password`
  - `deviceId`, `deviceModel`, `platform`, `appVersion`
- On success:
  - Securely stores JWT in encrypted hardware keychain.
  - Automatically clears previous local cache.
  - Downloads **only** the volunteer's assigned event and registered participants.
  - Automatically transitions to the Dashboard, ready for scanning!

### 2. High-Speed Distraction-Free Scanning
- Entire UI hides during scanning.
- Top bar displays `<Event Name>` and permanent `ONLINE` / `OFFLINE` status.
- Center displays high-contrast focus reticle.
- **Continuous Scan Mode**:
  - Automatically resumes camera after 1.4s snackbar confirmation.
  - **Green Snackbar**: `✔ Attendance Marked` (25ms light haptic pulse).
  - **Blue Snackbar**: `ℹ Already Present` (No haptic).
  - **Red Snackbar**: `✖ Invalid QR` (No haptic).
- **Sub-300ms verification** performed entirely from local Drift SQLite.

### 3. Local Search & Winner Declaration Flow
- Local real-time search within Drift SQLite.
- Filters and displays **only participants marked PRESENT**. Absent participants are strictly excluded.
- Position assignment (1st, 2nd, 3rd) with immediate local commit and sync queuing.

### 4. Offline First & One-Tap Sync
- All attendance scans and winner declarations write locally to Drift and enqueue in `SyncQueueTable`.
- Permanent `ONLINE` / `OFFLINE` pill with `Changes will sync automatically`.
- Tapping **`SYNC NOW`** performs a unified bi-directional sync (uploading pending outbox items and downloading server additions).

---

## 🧪 Verification & Tests

```bash
# Run static analysis
flutter analyze

# Run unit and widget test suite
flutter test
```
