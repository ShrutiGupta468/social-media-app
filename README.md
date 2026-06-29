# VibeNet - Production-Ready Flutter Social Media App

VibeNet is a fully-featured, production-ready Social Media application built using **Flutter (Stable)**, **Firebase**, **Riverpod**, and **GoRouter**. The architecture follows **Clean Architecture**, **MVVM (Model-View-ViewModel)**, and the **Repository Pattern** to deliver a scalable codebase capable of supporting millions of users.

---

## Architecture Blueprint

The project follows a **Feature-first** architecture with strict layer decoupling (Domain, Data, Presentation):

```
lib/
 ├── config/                  # App theme, constants, and routing profiles
 ├── core/                    # Shared providers, services, and visual styling configs
 └── features/                # Domain-driven features
      ├── auth/               # Login, Sign Up, OTP verify, password reset
      ├── post/               # Dynamic feed, story carousel, comments, waveforms
      ├── post_create/        # Upload composer, filter mocks, sound recorder
      ├── reels/              # Immersive vertical video feeds
      ├── chat/               # Realtime conversations streams
      ├── profile/            # User summaries, grid views, privacy settings
      └── admin/              # Management metrics dashboard
```

---

## Core Features

- **Decoupled Mock Database Engine**: Runs immediately out-of-the-box in **Local Mock mode** (no Firebase configurations required). Flip `AppConfig.useFirebase = true` in `lib/config/app_config.dart` to connect to production Firebase services.
- **Vivid Feed (Multimedia)**: Implements carousels, video loops, double-tap heart animations, and comment streams.
- **Spatial Audio Posts**: Combines audio streaming tracks with matching dynamic waveforms synced to a global persistent mini-player.
- **Immersive Stories & Reels**: Vertical fullscreen swiping videos, auto-progress timers, replies, and swipe-down dismissals.
- **Direct Messaging Inbox**: Supports text messages, picture files, mock typing statuses, read receipts, and simulated automatic replies.
- **Admin Dashboard Console**: Contains counters for engagement, flag moderation rows, and charts.

---

## Getting Started

### Prerequisites
- [Flutter SDK (3.44.3+)](https://flutter.dev/docs/get-started/install)
- Dart SDK (3.12.0+)
- Firebase Account (optional, for cloud builds)

### Installation & Setup

1. **Clone & Open Project**:
   ```bash
   cd "d:/shruti/social media app"
   ```

2. **Download Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run Application**:
   - Run in local simulation mode (Default):
     ```bash
     flutter run
     ```

### Deploying to Firebase

To enable cloud persistence and real-time syncing:

1. **Register Platform Apps**: Create a project in [Firebase Console](https://console.firebase.google.com/) and register Android, iOS, and Web clients.
2. **Add Config Files**:
   - **Android**: Download `google-services.json` and place in `android/app/`.
   - **iOS**: Download `GoogleService-Info.plist` and place in `ios/Runner/`.
3. **Deploy Security Rules**:
   - Initialize Firebase CLI: `firebase init`
   - Copy configurations from the workspace `firestore.rules` and `storage.rules`.
   - Deploy: `firebase deploy --only firestore,storage`
4. **Enable Auth Providers**: Enable Email/Password, Phone OTP, and Google Auth inside Firebase Console.
5. **Switch Mode**: Update config:
   ```dart
   // lib/config/app_config.dart
   static const bool useFirebase = true;
   ```
6. **Rebuild & Run**:
   ```bash
   flutter run
   ```
