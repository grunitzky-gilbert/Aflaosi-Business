<div align="center">

# Aflaosi Business

**Merchant Hub for Selling, Order Processing & Inventory Management**

[![Portal](https://img.shields.io/badge/Portal-business.aflaosi.com-0A66C2?style=flat-square)](https://business.aflaosi.com)
[![Marketplace](https://img.shields.io/badge/Marketplace-aflaosi.com-1E293B?style=flat-square)](https://aflaosi.com)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.10.7-0175C2?style=flat-square&logo=dart)](https://dart.dev)
[![Version](https://img.shields.io/badge/Version-1.0.20%2B20-success?style=flat-square)]()
[![License](https://img.shields.io/badge/License-Proprietary-lightgrey?style=flat-square)]()

*Developed and maintained by **GILBERT GRUNITZKY***

</div>

---

## Overview

**Aflaosi Business** (`business.aflaosi.com`) is the dedicated merchant and seller operations hub for the Aflaosi ecosystem. Built with Flutter for cross-platform deployment across web, Android, and iOS, it empowers businesses to list products, respond to buyer requests, process orders, monitor sales analytics, and track inventory in real time.

---

## Table of Contents

- [Core Capabilities](#core-capabilities)
- [Technology Stack](#technology-stack)
- [Project Assets](#project-assets)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Quality Assurance & Testing](#quality-assurance--testing)
- [Build & Deployment](#build--deployment)
- [Support & Contact](#support--contact)

---

## Core Capabilities

- **Storefront, Catalog & Media Management:** Upload and manage product listings with high-resolution zoomable imagery (`photo_view`, `image_picker`, `image`), product video previews (`video_player`), and cloud asset hosting via Firebase Storage (`firebase_storage`).
- **Order Processing & Inventory Tracking:** End-to-end order lifecycle management, stock tracking, and merchant fulfillment workflows synchronized through Cloud Firestore (`cloud_firestore`).
- **Sales Analytics & Performance Insights:** Interactive charts, revenue visualizations, and KPI progress indicators powered by Syncfusion Charts (`syncfusion_flutter_charts`) and `percent_indicator`.
- **Real-Time Buyer Communication:** Live order updates and customer messaging over WebSockets (`web_socket_channel`) alongside voice note recording and playback (`record`, `just_audio`, `audioplayers`).
- **Multi-Channel Alerts & Notifications:** Instant order and bid alerts via Firebase Cloud Messaging (`firebase_messaging`), local device notifications (`flutter_local_notifications`), and transactional email notifications (`mailer`).
- **Authentication, Payments & Location:** Merchant account security with Firebase Auth (`firebase_auth`), payment card handling (`flutter_credit_card`), geolocation support (`geolocator`), and deep linking (`go_router`, `app_links`).

---

## Technology Stack

| Layer | Technologies & Packages |
| :--- | :--- |
| **Framework & Language** | Flutter, Dart SDK `^3.10.7` |
| **Backend & Cloud** | Firebase Core (`^4.4.0`), Cloud Firestore (`^6.1.2`), Firebase Auth (`^6.1.4`), Firebase Storage (`^13.0.6`), Firebase Messaging (`^16.1.1`) |
| **State Management** | GetX (`get`), Provider (`provider`), Equatable (`equatable`) |
| **Routing & Web Integration** | GoRouter (`go_router`), App Links (`app_links`), WebView Flutter (`webview_flutter`, `webview_flutter_web`), URL Launcher (`url_launcher`) |
| **Analytics & Visualization** | Syncfusion Flutter Charts (`^33.2.12`), Percent Indicator (`^4.2.3`) |
| **Media & Audio** | Video Player (`video_player`), Photo View (`photo_view`), Image Picker (`image_picker`), Record (`record`), Just Audio (`just_audio`), Audioplayers (`audioplayers`) |
| **Real-Time & Comms** | WebSocket Channel (`web_socket_channel`), Mailer (`mailer`), Flutter Local Notifications (`flutter_local_notifications`) |

---

## Project Assets

Static assets configured in `pubspec.yaml`:

```text
assets/
├── app_icon.png      # Primary launcher & adaptive icon (Android, iOS, Web)
├── land.png          # Merchant landing & onboarding visual
├── testimony.jpg     # Merchant testimonial & social proof banner
├── home.gif          # Dashboard onboarding animation
├── setup.gif         # Store setup walkthrough animation
├── visible.gif       # Product visibility feature graphic
├── increase.gif      # Sales growth & analytics graphic
├── money.gif         # Revenue & payouts graphic
└── support.gif       # Merchant support visual
```

---

## Prerequisites

Ensure your local environment meets the following requirements before building the project:

- **Flutter SDK** compatible with Dart `^3.10.7`
- **Firebase CLI & FlutterFire CLI** linked to the Aflaosi Firebase project
- **Platform SDKs:** Xcode (for iOS builds) and Android Studio / Android SDK (for Android builds)

---

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/grunitzky-gilbert/Aflaosi-Business.git
   cd business
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase & environment credentials**
   - Place `google-services.json` in `android/app/`.
   - Place `GoogleService-Info.plist` in `ios/Runner/`.
   - Verify `lib/firebase_options.dart` and required environment/API keys are configured for web and mobile targets.

4. **Generate launcher icons** *(optional, required when updating `assets/app_icon.png`)*
   ```bash
   dart run flutter_launcher_icons
   ```

5. **Run the application**
   ```bash
   # Launch on web (development)
   flutter run -d chrome

   # Launch on a connected mobile device or emulator
   flutter run
   ```

---

## Quality Assurance & Testing

Run static analysis and automated tests before merging or deploying changes:

```bash
# Run Dart static analyzer (flutter_lints ^6.0.0)
flutter analyze

# Execute unit and widget tests
flutter test
```

---

## Build & Deployment

Compile production builds for web and mobile distribution:

```bash
# Web (Production deployment for [https://business.aflaosi.com](https://business.aflaosi.com))
flutter build web --release

# Android (Google Play App Bundle & APK)
flutter build appbundle --release
flutter build apk --release

# iOS (App Store Archive)
flutter build ios --release
```

---

## Support & Contact

- **Merchant Portal:** [https://business.aflaosi.com](https://business.aflaosi.com)
- **Consumer Marketplace:** [https://aflaosi.com](https://aflaosi.com)
- **Support Email:** [support@aflaosi.com](mailto:support@aflaosi.com)
- **Organization:** GILBERT GRUNITZKY — *All rights reserved.*
````[cite: 2]

Would you like a downloadable `README.md` file generated, or any extra sections added (such as Firebase security rules overview, role permissions, or web hosting/deployment steps)?
