# Paan Parlour Mobile App (Flutter)

Cross-platform responsive Flutter application for Android and iOS, built for **Paan Parlour Home Delivery**.

## Features

- 📱 **Responsive Design**: Adapts automatically across mobile phones, foldables, tablets, and desktop displays (BottomNavigationBar on Mobile, NavigationRail / Drawer on Tablet & Desktop).
- 🍃 **Product Catalog & Search**: Category filtering (Paan, Beverages, Snacks), real-time search, availability badges.
- 🔐 **Authentication & Roles**: Customer & Admin login/register, JWT token persistence in SharedPreferences.
- 🛒 **Shopping Cart**: Item quantity controls, subtotal & delivery fee summary, optimistic cart syncing with Express REST API.
- 📍 **Delivery PIN Validation**: Real-time validation against supported delivery PIN codes (`380001`, `380002`, `380005`, `380006`).
- 💳 **Checkout**: Cash on Delivery (COD) and Online UPI selection.
- 📦 **Order Tracking & Timeline**: Live order status timeline (`PENDING` -> `ACCEPTED` -> `PREPARING` -> `OUT_FOR_DELIVERY` -> `DELIVERED`).
- 🛠️ **Admin Portal**: Manage order status changes and toggle product availability.

## Running the App

### 1. Prerequisites
- Flutter SDK 3.0+
- Android Studio / Xcode (for iOS builds)
- Paan Parlour Backend running on `http://localhost:5000`

### 2. Configure Backend API Endpoint
Edit `lib/config/api_config.dart` if you are testing on a physical device:
```dart
static String get baseUrl => 'http://<YOUR_LOCAL_IP>:5000/api';
```

### 3. Run Commands
```bash
# Get dependencies
flutter pub get

# Run on Android Emulator or connected device
flutter run -d android

# Run on iOS Simulator
flutter run -d iPhone

# Build APK for Android
flutter build apk --release

# Build iOS App Bundle
flutter build ios --release
```
