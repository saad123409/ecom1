# Shopistr - Handcrafted Wooden Products E-Commerce App

<p align="center">
  <img src="assets/images/logo.png" alt="Shopistr Logo" width="120">
</p>

A production-ready, responsive Flutter e-commerce application for Android, iOS, and Web. Built with modern architecture, Firebase backend, and Razorpay payment integration.

## 🌟 Features

### Core Features
- **Product Catalog**: Beautiful staggered grid layout with category filtering
- **Product Videos**: Flipkart-style autoplay muted videos on product detail pages
- **Shopping Cart**: Full cart management with quantity controls and promo codes
- **Secure Checkout**: Address management, shipping options, and payment processing
- **Order Tracking**: Real-time order status with visual timeline
- **User Profiles**: Account management, saved addresses, and order history

### Technical Features
- **Multi-platform**: Android, iOS, and Flutter Web support
- **Responsive Design**: Adaptive layouts for mobile, tablet, and desktop
- **Offline Support**: Cached images and local cart persistence
- **Firebase Backend**: Authentication, Firestore, Storage, Cloud Functions
- **Secure Payments**: Server-side Razorpay order creation via Cloud Functions
- **State Management**: Riverpod for reactive, testable state management

## 📱 Screenshots

| Home | Product List | Product Detail |
|------|--------------|----------------|
| <img src="screenshots/home.png" width="200"> | <img src="screenshots/product_list.png" width="200"> | <img src="screenshots/product_detail.png" width="200"> |

| Cart | Checkout | Orders |
|------|----------|--------|
| <img src="screenshots/cart.png" width="200"> | <img src="screenshots/checkout.png" width="200"> | <img src="screenshots/orders.png" width="200"> |

## 🛠️ Tech Stack

### Frontend
- **Flutter 3.x** - UI framework
- **Riverpod** - State management
- **GoRouter** - Navigation
- **Cached Network Image** - Image caching
- **Video Player + Chewie** - Product videos
- **Shimmer** - Loading effects
- **Google Fonts** - Typography (Poppins)

### Backend
- **Firebase Authentication** - Email, Phone OTP, Google Sign-In
- **Cloud Firestore** - NoSQL database
- **Firebase Storage** - Media files
- **Cloud Functions** - Serverless backend (Node.js/TypeScript)

### Payments
- **Razorpay Flutter** - Payment gateway
- **Secure Server-side** - Order creation via Cloud Functions

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0+
- Node.js 18+ (for Cloud Functions)
- Firebase CLI
- Razorpay account (for payments)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/shopistr.git
   cd shopistr
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Install Cloud Functions dependencies**
   ```bash
   cd functions
   npm install
   cd ..
   ```

4. **Configure Firebase**
   ```bash
   # Install Firebase CLI
   npm install -g firebase-tools

   # Login to Firebase
   firebase login

   # Initialize Firebase (select existing project or create new)
   firebase init

   # Generate Firebase options for Flutter
   flutterfire configure
   ```

5. **Set up environment variables**
   
   Create `lib/src/core/config/app_constants.dart` with your configuration:
   ```dart
   class AppConstants {
     static const razorpayKeyId = 'YOUR_RAZORPAY_KEY_ID';
     // ... other constants
   }
   ```

6. **Configure Cloud Functions secrets**
   ```bash
   # Set Razorpay secrets
   firebase functions:secrets:set RAZORPAY_KEY_ID
   firebase functions:secrets:set RAZORPAY_KEY_SECRET
   ```

7. **Deploy Firebase resources**
   ```bash
   # Deploy Firestore rules
   firebase deploy --only firestore:rules

   # Deploy Storage rules
   firebase deploy --only storage

   # Deploy Cloud Functions
   firebase deploy --only functions
   ```

8. **Run the app**
   ```bash
   # Android/iOS
   flutter run

   # Web
   flutter run -d chrome

   # Build for production
   flutter build apk --release
   flutter build ios --release
   flutter build web --release
   ```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
└── src/
    ├── app.dart              # App widget with providers
    ├── core/
    │   ├── config/
    │   │   ├── app_constants.dart
    │   │   └── firebase_options.dart
    │   ├── theme/
    │   │   └── app_theme.dart
    │   └── router/
    │       └── app_router.dart
    ├── data/
    │   ├── models/           # Data models
    │   │   ├── product.dart
    │   │   ├── user.dart
    │   │   ├── cart_item.dart
    │   │   ├── order.dart
    │   │   └── category.dart
    │   └── services/         # Backend services
    │       ├── auth_service.dart
    │       ├── firestore_service.dart
    │       ├── storage_service.dart
    │       └── payment_service.dart
    ├── state/                # State management
    │   ├── auth_provider.dart
    │   ├── products_provider.dart
    │   ├── cart_provider.dart
    │   └── orders_provider.dart
    └── ui/
        ├── pages/            # App screens
        │   ├── splash_page.dart
        │   ├── home_page.dart
        │   ├── product_list_page.dart
        │   ├── product_detail_page.dart
        │   ├── cart_page.dart
        │   ├── checkout_page.dart
        │   ├── orders_page.dart
        │   ├── profile_page.dart
        │   └── ...
        └── widgets/          # Reusable widgets
            ├── product_card.dart
            ├── video_thumbnail_player.dart
            ├── quantity_selector.dart
            └── ...

functions/                    # Cloud Functions
├── src/
│   └── index.ts             # Razorpay order/verify functions
├── package.json
└── tsconfig.json

test/                         # Tests
├── unit/
│   └── models_test.dart
└── widget/
    └── widgets_test.dart
```

## 🔐 Firebase Security Rules

The app includes comprehensive security rules for Firestore and Storage:

### Firestore Rules
- Users can only read/write their own data
- Products are publicly readable, admin-only writable
- Orders are user-scoped with admin access
- Cart data is user-private

### Storage Rules
- Product images are publicly readable
- User avatars are owner-restricted
- Review images require authentication
- File size and type validation

## 💳 Payment Integration

Payments are processed securely via Razorpay:

1. **Client** requests order creation from Cloud Function
2. **Cloud Function** creates Razorpay order using secret key
3. **Client** opens Razorpay checkout with order ID
4. **User** completes payment on Razorpay
5. **Client** sends payment response to Cloud Function for verification
6. **Cloud Function** verifies signature and updates order status

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/unit/models_test.dart
```

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.4.9
  go_router: ^13.0.0
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  firebase_storage: ^11.6.0
  firebase_messaging: ^14.7.10
  cached_network_image: ^3.3.1
  carousel_slider: ^4.2.1
  flutter_staggered_grid_view: ^0.7.0
  video_player: ^2.8.2
  chewie: ^1.7.4
  razorpay_flutter: ^1.3.6
  shimmer: ^3.0.0
  google_fonts: ^6.1.0
  intl: ^0.18.1
  shared_preferences: ^2.2.2
  uuid: ^4.3.3
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Shopistr Team**

---

<p align="center">Made with ❤️ using Flutter</p>
