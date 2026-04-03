# Shopistr Web Admin Panel

A comprehensive Flutter Web admin dashboard for managing the Shopistr e-commerce platform. Built with Flutter 3.x, Material 3, and Firebase.

## Features

### 🏠 Dashboard
- Real-time KPIs (Revenue, Orders, Customers, Products)
- Revenue trend charts
- Recent orders overview
- Low stock alerts

### 📦 Product Management
- Full CRUD operations
- Image and video upload with drag-and-drop
- Product variants (size, color, etc.)
- Category management
- Bulk actions (delete, activate/deactivate)
- CSV export

### 📋 Order Management
- Order list with status filters
- Detailed order view
- Order status updates with timeline
- Print invoice functionality
- Bulk status updates

### 📊 Inventory Management
- Stock level tracking
- Low stock alerts
- Stock adjustment with reason logging
- Inventory history/logs
- CSV bulk import for stock updates

### 📈 Analytics
- Revenue charts (daily, weekly, monthly)
- Orders by status breakdown
- Top products by sales
- Custom date range selection

### ⚙️ Settings
- Store configuration
- Admin user management
- Role-based access control

## Tech Stack

- **Framework**: Flutter 3.x (Web)
- **State Management**: Riverpod
- **Routing**: GoRouter with auth guards
- **Backend**: Firebase (Auth, Firestore, Storage, Functions)
- **Charts**: FL Chart
- **UI Components**: Data Table 2, Lucide Icons
- **Fonts**: Google Fonts (Inter)

## Prerequisites

- Flutter SDK 3.0+
- Node.js 18+ (for Cloud Functions)
- Firebase CLI
- A Firebase project

## Project Structure

```
web_admin/
├── lib/
│   ├── main.dart                 # Entry point
│   └── src/
│       ├── app.dart              # Root app widget
│       ├── core/
│       │   ├── config/           # Firebase options, constants
│       │   ├── router/           # GoRouter configuration
│       │   ├── theme/            # Material 3 theme
│       │   └── widgets/          # Shared widgets (AdminShell)
│       └── features/
│           ├── auth/             # Authentication
│           ├── dashboard/        # Dashboard & KPIs
│           ├── products/         # Product management
│           ├── orders/           # Order management
│           ├── inventory/        # Inventory management
│           ├── analytics/        # Analytics & reports
│           └── settings/         # App settings
├── functions/                    # Cloud Functions (TypeScript)
├── firebase.json                 # Firebase configuration
├── firestore.rules               # Firestore security rules
├── firestore.indexes.json        # Firestore indexes
└── storage.rules                 # Storage security rules
```

## Setup Instructions

### 1. Clone and Install Dependencies

```bash
cd web_admin

# Install Flutter dependencies
flutter pub get

# Install Cloud Functions dependencies
cd functions
npm install
cd ..
```

### 2. Firebase Configuration

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project or select existing one
3. Enable the following services:
   - Authentication (Email/Password)
   - Cloud Firestore
   - Cloud Storage
   - Cloud Functions (requires Blaze plan)

#### Configure Firebase for Web
1. In Firebase Console, add a Web app
2. Copy the configuration
3. Update `lib/src/core/config/firebase_options.dart`:

```dart
class FirebaseOptions {
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_AUTH_DOMAIN',
    storageBucket: 'YOUR_STORAGE_BUCKET',
  );
}
```

#### Initialize Firebase CLI
```bash
# Install Firebase CLI if not already installed
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in the project
firebase init

# Select: Firestore, Functions, Hosting, Storage
# Use existing project
# Accept defaults or customize
```

### 3. Create Initial Admin User

After deploying Firestore rules, create an admin user:

1. Go to Firebase Console > Authentication
2. Add a user with email/password
3. Go to Firestore > Create collection `admins`
4. Add a document with the user's UID as the document ID:

```json
{
  "email": "admin@shopistr.com",
  "displayName": "Super Admin",
  "role": "super_admin",
  "permissions": ["all"],
  "isActive": true,
  "createdAt": "2024-01-01T00:00:00Z"
}
```

### 4. Deploy Firebase Services

```bash
# Deploy Firestore rules and indexes
firebase deploy --only firestore

# Deploy Storage rules
firebase deploy --only storage

# Deploy Cloud Functions
firebase deploy --only functions
```

### 5. Run Locally

```bash
# Run with Chrome (web)
flutter run -d chrome

# Or run with a specific port
flutter run -d chrome --web-port=8080
```

### 6. Build for Production

```bash
# Build web release
flutter build web --release

# Deploy to Firebase Hosting
firebase deploy --only hosting
```

## Cloud Functions

The admin panel includes several Cloud Functions:

| Function | Trigger | Description |
|----------|---------|-------------|
| `bulkUpdateStock` | Callable | Batch update stock for multiple products |
| `onOrderCreated` | Firestore | Send notifications when orders are created |
| `checkLowStockAlerts` | Scheduled (daily) | Check and alert for low stock items |
| `dailyAnalyticsAggregation` | Scheduled (nightly) | Aggregate daily analytics data |

### Deploy Functions Only

```bash
cd functions
npm run build
firebase deploy --only functions
```

## Role-Based Access Control

The admin panel supports three roles:

| Role | Permissions |
|------|-------------|
| `super_admin` | Full access, manage other admins |
| `manager` | CRUD all data, cannot manage admins |
| `staff` | Read all, create/update products & orders |

## Environment Variables

For local development with emulators:

```bash
# Start all emulators
firebase emulators:start

# Start specific emulators
firebase emulators:start --only firestore,auth,functions
```

## Customization

### Theme
Edit `lib/src/core/theme/admin_theme.dart` to customize:
- Primary color
- Typography
- Component styles

### Navigation
Edit `lib/src/core/router/admin_router.dart` to:
- Add new routes
- Modify navigation guards
- Change redirect behavior

### Dashboard KPIs
Edit `lib/src/features/dashboard/` to:
- Add new KPI widgets
- Customize charts
- Change data aggregation

## Troubleshooting

### Common Issues

**Firebase Auth not working**
- Ensure Email/Password auth is enabled in Firebase Console
- Check firebase_options.dart has correct configuration

**Firestore permission denied**
- Verify user is in `admins` collection
- Check role has required permissions
- Ensure Firestore rules are deployed

**Cloud Functions not triggering**
- Check Blaze plan is active
- Verify functions are deployed: `firebase functions:list`
- Check logs: `firebase functions:log`

**Images not uploading**
- Check Storage rules allow admin uploads
- Verify CORS configuration for Storage bucket

### Debug Mode

Run with verbose logging:
```bash
flutter run -d chrome --dart-define=ENVIRONMENT=development
```

## Contributing

1. Create a feature branch
2. Make changes
3. Test locally with emulators
4. Submit PR

## License

Proprietary - Shopistr © 2024
