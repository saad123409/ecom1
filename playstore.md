# 📱 Shopistr - Play Store Submission Complete Guide

> **App Name:** Shopistr  
> **Package Name:** com.shopistr.app  
> **Version:** 1.0.0  
> **Category:** Shopping  

---

## 📝 STEP 1: App Description

### Short Description (80 characters max)
```
Shopistr - Shop handcrafted wooden treasures. Secure payments, fast delivery!
```

### Full Description (4000 characters max)
```
Welcome to Shopistr - Your Destination for Handcrafted Wooden Treasures! 🪵✨

Discover unique, beautifully handmade wooden products crafted by skilled artisans. From home décor to gifts, find the perfect wooden masterpiece for every occasion.

🛒 SEAMLESS SHOPPING EXPERIENCE
• Browse curated collections of handcrafted wooden products
• Easy navigation with intuitive categories
• High-quality product images and detailed descriptions
• Real-time product availability updates

✨ KEY FEATURES:
• Wide Product Range - Home décor, gifts, kitchen items, and more
• Secure Payments - Pay via UPI, Cards, Net Banking, or Cash on Delivery
• Fast Delivery - Track your orders in real-time
• Easy Returns - Hassle-free 7-day return policy
• Wishlist - Save your favorite items for later
• Order History - Track all your past purchases
• Push Notifications - Get notified about deals and order updates

🔒 SECURE & PRIVATE
Your data security is our priority. We use industry-standard encryption (SSL/TLS) to protect your personal and payment information. Payments are processed securely via Razorpay.

💰 BEST DEALS
• Daily deals and discounts
• Seasonal sales and festive offers
• Exclusive app-only prices
• Free shipping on orders above ₹999

🎁 PERFECT GIFTS
Looking for unique gifts? Our handcrafted wooden products make perfect presents for birthdays, anniversaries, housewarmings, and festivals.

📞 CUSTOMER SUPPORT
Dedicated customer support to assist you with any queries. Reach us via in-app chat or email.

🌿 SUSTAINABLE SHOPPING
Support local artisans and choose eco-friendly, sustainable products made with responsibly sourced wood.

Download Shopistr now and bring the warmth of handcrafted wooden art to your home!

Note: This app requires an internet connection. Some features require account registration.
```

---

## 🔐 STEP 2: Data Safety Form - Complete Responses

### Overview Section

| Question | Answer |
|----------|--------|
| Does your app collect or share any user data? | **Yes** |
| Is all collected data encrypted in transit? | **Yes** (HTTPS/TLS) |
| Do you provide a way for users to request data deletion? | **Yes** (In-app + Email) |

---

### 📌 LOCATION

| Data Type | Collected | Shared | Ephemeral | Required | Purpose |
|-----------|-----------|--------|-----------|----------|---------|
| Approximate location | ❌ No | - | - | - | - |
| Precise location | ❌ No | - | - | - | - |

---

### 📌 PERSONAL INFO

| Data Type | Collected | Shared | Ephemeral | Required | Purpose |
|-----------|-----------|--------|-----------|----------|---------|
| Name | ✅ Yes | ❌ No | ❌ No | ✅ Yes | Account functionality, Order delivery |
| Email address | ✅ Yes | ❌ No | ❌ No | ✅ Yes | Account functionality, Order updates |
| User IDs | ✅ Yes | ❌ No | ❌ No | ✅ Yes | Account functionality |
| Address | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes | Shared with delivery partners for order fulfillment |
| Phone number | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes | Shared with delivery partners for order delivery |
| Other personal info | ❌ No | - | - | - | - |

---

### 📌 FINANCIAL INFO

| Data Type | Collected | Shared | Ephemeral | Required | Purpose |
|-----------|-----------|--------|-----------|----------|---------|
| User payment info | ✅ Yes | ✅ Yes | ✅ Yes | ❌ Optional | Shared with Razorpay (payment processor). NOT stored in app. |
| Purchase history | ✅ Yes | ❌ No | ❌ No | ✅ Yes | Order management, Account functionality |
| Credit score | ❌ No | - | - | - | - |
| Other financial info | ❌ No | - | - | - | - |

---

### 📌 HEALTH AND FITNESS

| Data Type | Collected |
|-----------|-----------|
| Health info | ❌ No |
| Fitness info | ❌ No |

---

### 📌 MESSAGES

| Data Type | Collected |
|-----------|-----------|
| Emails | ❌ No |
| SMS or MMS | ❌ No |
| Other in-app messages | ❌ No |

---

### 📌 PHOTOS AND VIDEOS

| Data Type | Collected | Shared | Ephemeral | Required | Purpose |
|-----------|-----------|--------|-----------|----------|---------|
| Photos | ✅ Yes | ❌ No | ✅ Yes | ❌ Optional | Profile picture upload (user-initiated only) |
| Videos | ❌ No | - | - | - | - |

---

### 📌 AUDIO FILES

| Data Type | Collected |
|-----------|-----------|
| Voice or sound recordings | ❌ No |
| Music files | ❌ No |
| Other audio files | ❌ No |

---

### 📌 FILES AND DOCS

| Data Type | Collected |
|-----------|-----------|
| Files and docs | ❌ No |

---

### 📌 CALENDAR

| Data Type | Collected |
|-----------|-----------|
| Calendar events | ❌ No |

---

### 📌 CONTACTS

| Data Type | Collected |
|-----------|-----------|
| Contacts | ❌ No |

---

### 📌 APP ACTIVITY

| Data Type | Collected | Shared | Ephemeral | Required | Purpose |
|-----------|-----------|--------|-----------|----------|---------|
| App interactions | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes | Analytics (Firebase), App improvement |
| In-app search history | ✅ Yes | ❌ No | ❌ No | ❌ Optional | Personalization, Better search results |
| Installed apps | ❌ No | - | - | - | - |
| Other user-generated content | ✅ Yes | ✅ Yes | ❌ No | ❌ Optional | Product reviews (publicly visible) |
| Other actions | ❌ No | - | - | - | - |

---

### 📌 WEB BROWSING

| Data Type | Collected |
|-----------|-----------|
| Web browsing history | ❌ No |

---

### 📌 APP INFO AND PERFORMANCE

| Data Type | Collected | Shared | Ephemeral | Required | Purpose |
|-----------|-----------|--------|-----------|----------|---------|
| Crash logs | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes | Firebase Crashlytics - App stability |
| Diagnostics | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes | Firebase Analytics - Performance monitoring |
| Other app performance data | ❌ No | - | - | - | - |

---

### 📌 DEVICE OR OTHER IDS

| Data Type | Collected | Shared | Ephemeral | Required | Purpose |
|-----------|-----------|--------|-----------|----------|---------|
| Device or other IDs | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes | Firebase (FCM token), App functionality, Fraud prevention |

---

### Data Handling Summary

```
✅ Data is encrypted in transit using HTTPS/TLS
✅ Users can request that their data be deleted
✅ Data deletion available in app settings (Delete Account feature)
✅ Data deletion also available via email request
❌ Data is NOT sold to third parties
```

---

## 📚 STEP 3: Third-Party SDKs Documentation

### 1. Firebase Core
```
Provider: Google LLC
Package: firebase_core ^4.4.0
Purpose: Firebase initialization and configuration
Data Collected: App instance ID
Privacy Policy: https://firebase.google.com/support/privacy
```

### 2. Firebase Authentication
```
Provider: Google LLC
Package: firebase_auth ^6.1.4
Purpose: User authentication (Email/Password, Google Sign-In, Phone)
Data Collected: Email, Phone number, Auth tokens
Data Shared: Authentication credentials with Firebase
Privacy Policy: https://firebase.google.com/support/privacy
```

### 3. Cloud Firestore
```
Provider: Google LLC
Package: cloud_firestore ^6.1.2
Purpose: Database for products, orders, users, carts
Data Collected: User profile, Orders, Cart items, Addresses
Data Shared: Stored on Google Cloud servers
Privacy Policy: https://firebase.google.com/support/privacy
```

### 4. Firebase Storage
```
Provider: Google LLC
Package: firebase_storage ^13.0.6
Purpose: Profile picture storage
Data Collected: User-uploaded images
Data Shared: Stored on Google Cloud servers
Privacy Policy: https://firebase.google.com/support/privacy
```

### 5. Firebase Cloud Messaging (FCM)
```
Provider: Google LLC
Package: firebase_messaging ^16.1.1
Purpose: Push notifications for order updates, promotions
Data Collected: FCM device token
Data Shared: Device token with Firebase
Privacy Policy: https://firebase.google.com/support/privacy
```

### 6. Firebase Analytics (Implicit via Firebase Core)
```
Provider: Google LLC
Purpose: App usage analytics
Data Collected: App interactions, Screen views, Events
Data Shared: Anonymized analytics with Google
Privacy Policy: https://firebase.google.com/support/privacy
```

### 7. Google Sign-In
```
Provider: Google LLC
Package: google_sign_in ^6.2.1
Purpose: Social login authentication
Data Collected: Google account email, name, profile picture
Data Shared: Authentication tokens with Firebase
Privacy Policy: https://policies.google.com/privacy
```

### 8. Razorpay Payment Gateway
```
Provider: Razorpay Software Private Limited
Package: razorpay_flutter ^1.3.6
Purpose: Payment processing (UPI, Cards, Net Banking, Wallets)
Data Collected: Payment details (card number, UPI ID, etc.)
Data Processing: Payment info processed by Razorpay, NOT stored in app
Data Shared: Transaction data with banks/payment networks
PCI-DSS Compliant: Yes
Privacy Policy: https://razorpay.com/privacy/
Terms of Service: https://razorpay.com/terms/
```

### 9. Connectivity Plus
```
Provider: Flutter Community
Package: connectivity_plus ^7.0.0
Purpose: Network connectivity detection
Data Collected: Network state (online/offline)
Data Shared: None
License: BSD-3-Clause
```

### 10. Shared Preferences
```
Provider: Flutter Team
Package: shared_preferences ^2.2.2
Purpose: Local storage for app preferences
Data Collected: User preferences (locally stored)
Data Shared: None (stored only on device)
License: BSD-3-Clause
```

### 11. Image Picker
```
Provider: Flutter Team
Package: image_picker ^1.0.7
Purpose: Profile picture selection from gallery/camera
Data Collected: Selected images (user-initiated)
Data Shared: None
Permission Required: Camera, Photo Library (only when user initiates)
License: Apache 2.0
```

### 12. URL Launcher
```
Provider: Flutter Team
Package: url_launcher ^6.2.4
Purpose: Opening external links (privacy policy, support)
Data Collected: None
Data Shared: None
License: BSD-3-Clause
```

### 13. Cached Network Image
```
Provider: Flutter Community
Package: cached_network_image ^3.3.1
Purpose: Image caching for better performance
Data Collected: None (caches images locally)
Data Shared: None
License: MIT
```

### 14. Video Player & Chewie
```
Provider: Flutter Team / Brian Egan
Package: video_player ^2.8.2, chewie ^1.7.4
Purpose: Product video playback
Data Collected: None
Data Shared: None
License: BSD-3-Clause
```

### 15. Cloud Functions
```
Provider: Google LLC
Package: cloud_functions ^6.0.6
Purpose: Server-side operations (order processing, notifications)
Data Collected: Request data for server operations
Data Shared: Processed on Google Cloud
Privacy Policy: https://firebase.google.com/support/privacy
```

---

## 📄 STEP 4: Privacy Policy

```
PRIVACY POLICY

Last Updated: February 7, 2026
Effective Date: February 7, 2026

Shopistr ("Company," "we," "us," or "our") operates the Shopistr mobile 
application (the "App"). This Privacy Policy explains how we collect, 
use, disclose, and protect your information when you use our App.

By using the App, you agree to the collection and use of information 
in accordance with this Privacy Policy.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. INFORMATION WE COLLECT

1.1 Information You Provide Directly:
• Account Information: Name, email address, phone number, password
• Delivery Information: Shipping address, contact details
• Payment Information: Processed securely via Razorpay (not stored by us)
• Profile Information: Profile picture (optional)
• User Content: Product reviews and ratings

1.2 Information Collected Automatically:
• Device Information: Device model, operating system version, unique 
  device identifiers
• Usage Data: App interactions, features used, pages viewed, time spent
• Crash Data: Error logs, app state during crashes
• Network Information: Connection type (WiFi/Mobile data)

1.3 Information from Third-Party Services:
• Google Sign-In: Name, email, profile picture (when using Google login)
• Firebase: Analytics data, crash reports, push notification tokens

1.4 Information We DO NOT Collect:
• Precise or approximate location data
• Contacts or address book
• Calendar information
• SMS or call logs
• Audio recordings
• Files or documents

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

2. HOW WE USE YOUR INFORMATION

We use the collected information for:

• Account Management: Create and manage your account
• Order Processing: Process, fulfill, and deliver your orders
• Communication: Send order confirmations, shipping updates, and 
  support responses
• Push Notifications: Send order updates and promotional offers 
  (with your consent)
• Personalization: Provide personalized product recommendations
• Analytics: Understand app usage to improve functionality
• Security: Detect and prevent fraud, unauthorized access
• Legal Compliance: Comply with applicable laws and regulations

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

3. INFORMATION SHARING AND DISCLOSURE

We share your information only in the following circumstances:

3.1 Service Providers:
• Delivery Partners: Name, address, phone number (for order delivery)
• Payment Processor (Razorpay): Payment details for transaction processing
• Cloud Services (Firebase/Google Cloud): Data storage and processing
• Analytics (Firebase Analytics): Anonymized usage data

3.2 Legal Requirements:
• When required by law, legal process, or government request
• To protect our rights, privacy, safety, or property
• To investigate or prevent fraud or security issues

3.3 Business Transfers:
• In connection with a merger, acquisition, or sale of assets

WE DO NOT:
• Sell your personal information to third parties
• Share your data with advertisers for targeted advertising
• Rent or lease your personal information

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

4. DATA SECURITY

We implement appropriate security measures to protect your information:

• Encryption: All data transmitted using SSL/TLS encryption (HTTPS)
• Secure Storage: Data stored on secure Google Cloud servers
• Payment Security: Payments processed by PCI-DSS compliant Razorpay
• Access Controls: Limited access to personal data on need-to-know basis
• Regular Audits: Periodic security assessments and updates

While we strive to protect your information, no method of transmission 
over the internet is 100% secure.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

5. YOUR RIGHTS AND CHOICES

You have the right to:

• Access: View your personal data in the app's Profile section
• Correction: Update your profile information at any time
• Deletion: Delete your account and associated data through:
  - In-app: Profile → Settings → Delete Account
  - Email: Send request to privacy@shopistr.com
• Opt-out: 
  - Disable push notifications in device settings
  - Unsubscribe from marketing emails
• Data Portability: Request a copy of your data via email

To exercise these rights, contact us at: privacy@shopistr.com

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

6. DATA RETENTION

We retain your data as follows:

• Account Data: Until you delete your account
• Order History: For 7 years (legal/tax compliance requirements)
• Analytics Data: Aggregated and anonymized, retained indefinitely
• Crash Logs: Retained for 90 days

After account deletion, your personal data will be removed within 30 days, 
except where retention is required by law.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

7. CHILDREN'S PRIVACY

Our App is not intended for children under 13 years of age. We do not 
knowingly collect personal information from children under 13. If we 
discover that a child under 13 has provided us with personal information, 
we will delete it immediately.

If you are a parent or guardian and believe your child has provided us 
with personal information, please contact us at privacy@shopistr.com.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

8. THIRD-PARTY SERVICES

Our app uses the following third-party services:

• Firebase (Google): Authentication, Database, Analytics, Crash Reporting
  Privacy Policy: https://firebase.google.com/support/privacy

• Google Sign-In: Social authentication
  Privacy Policy: https://policies.google.com/privacy

• Razorpay: Payment processing
  Privacy Policy: https://razorpay.com/privacy/

Each third-party service has its own privacy policy governing data use.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

9. INTERNATIONAL DATA TRANSFERS

Your information may be transferred to and processed in countries other 
than your country of residence. These countries may have different data 
protection laws. By using our App, you consent to such transfers.

We ensure appropriate safeguards are in place for international transfers.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

10. CHANGES TO THIS PRIVACY POLICY

We may update this Privacy Policy from time to time. We will notify you 
of any changes by:
• Posting the new Privacy Policy in the app
• Updating the "Last Updated" date
• Sending a push notification or email for significant changes

Your continued use of the App after changes constitutes acceptance of 
the updated Privacy Policy.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

11. CONTACT US

If you have questions about this Privacy Policy or our data practices:

Email: privacy@shopistr.com
Support: support@shopistr.com
Address: [Your Company Address]

For data deletion requests, please email: privacy@shopistr.com

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## 📄 STEP 5: Terms of Service

```
TERMS OF SERVICE

Last Updated: February 7, 2026
Effective Date: February 7, 2026

Please read these Terms of Service ("Terms") carefully before using the 
Shopistr mobile application ("App") operated by Shopistr ("Company," 
"we," "us," or "our").

By downloading, installing, or using the App, you agree to be bound by 
these Terms. If you disagree with any part of these Terms, you may not 
use the App.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1. ELIGIBILITY

• You must be at least 13 years old to use this App
• Users between 13-18 must have parental or guardian consent
• By using the App, you represent that you meet these requirements

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

2. ACCOUNT REGISTRATION

• You must provide accurate, current, and complete information
• You are responsible for maintaining the confidentiality of your password
• You are responsible for all activities under your account
• Notify us immediately of any unauthorized access
• We reserve the right to suspend or terminate accounts that violate 
  these Terms

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

3. PRODUCTS AND ORDERS

3.1 Product Information:
• We strive for accuracy in product descriptions and images
• Colors may vary slightly due to device display differences
• Handmade products may have minor variations (not defects)

3.2 Pricing:
• All prices are in Indian Rupees (₹) unless stated otherwise
• Prices are subject to change without prior notice
• Promotional offers are valid for limited periods

3.3 Orders:
• Order confirmation does not guarantee product availability
• We reserve the right to cancel orders due to pricing errors, 
  stock unavailability, or suspected fraud
• Orders are subject to verification

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

4. PAYMENTS

• We accept payments via UPI, Credit/Debit Cards, Net Banking, 
  Wallets, and Cash on Delivery
• Payments are processed securely through Razorpay
• You agree to pay all charges at the prices in effect when incurred
• We are not responsible for payment gateway issues

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

5. SHIPPING AND DELIVERY

• Delivery times are estimates and not guaranteed
• Shipping charges apply as displayed at checkout
• Free shipping on orders above ₹999 (standard delivery)
• Risk of loss passes to you upon delivery
• Please inspect packages upon delivery

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

6. RETURNS AND REFUNDS

• Returns accepted within 7 days of delivery
• Items must be unused, unwashed, and in original packaging
• Refunds will be processed within 7-10 business days
• Original shipping charges are non-refundable
• Some items may not be eligible for return (marked on product page)
• Damaged or defective items will be replaced or refunded

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

7. USER CONDUCT

You agree NOT to:
• Violate any applicable laws or regulations
• Infringe on intellectual property rights
• Upload false, misleading, or defamatory content
• Attempt to gain unauthorized access to the App or servers
• Use the App for any illegal or unauthorized purpose
• Create fake accounts or submit fraudulent orders
• Manipulate reviews or ratings
• Interfere with other users' use of the App
• Reverse engineer or attempt to extract source code

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

8. USER-GENERATED CONTENT

• You retain ownership of content you submit (reviews, ratings)
• By submitting content, you grant us a non-exclusive, royalty-free 
  license to use, display, and distribute such content
• We may remove content that violates these Terms
• You are solely responsible for your content

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

9. INTELLECTUAL PROPERTY

• All content, logos, trademarks, and intellectual property belong 
  to Shopistr or its licensors
• You may not copy, modify, distribute, sell, or lease any part of 
  our App or content without permission
• You may not use our trademarks without written consent

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

10. DISCLAIMER OF WARRANTIES

THE APP IS PROVIDED "AS IS" AND "AS AVAILABLE" WITHOUT WARRANTIES OF 
ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO:
• MERCHANTABILITY
• FITNESS FOR A PARTICULAR PURPOSE
• NON-INFRINGEMENT
• UNINTERRUPTED OR ERROR-FREE OPERATION

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

11. LIMITATION OF LIABILITY

TO THE MAXIMUM EXTENT PERMITTED BY LAW:
• We shall not be liable for any indirect, incidental, special, 
  consequential, or punitive damages
• Our total liability shall not exceed the amount you paid for the 
  specific product/service giving rise to the claim
• We are not liable for third-party actions or services

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

12. INDEMNIFICATION

You agree to indemnify and hold harmless Shopistr, its officers, 
directors, employees, and agents from any claims, damages, losses, 
or expenses arising from:
• Your use of the App
• Your violation of these Terms
• Your violation of any third-party rights

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

13. TERMINATION

• We may terminate or suspend your account at any time for violation 
  of these Terms, without prior notice
• You may terminate your account at any time through the App settings
• Upon termination, your right to use the App ceases immediately
• Sections that should survive termination will remain in effect

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

14. GOVERNING LAW AND DISPUTES

• These Terms are governed by the laws of India
• Any disputes shall be resolved through arbitration in [City, India]
• You agree to submit to the exclusive jurisdiction of courts in 
  [City, India]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

15. CHANGES TO TERMS

• We reserve the right to modify these Terms at any time
• We will notify you of changes through the App or email
• Continued use after changes constitutes acceptance
• Check this page periodically for updates

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

16. CONTACT US

For questions about these Terms:

Email: legal@shopistr.com
Support: support@shopistr.com
Address: [Your Company Address]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

---

## 📊 STEP 6: Content Rating Questionnaire (IARC)

### Questions & Answers

| Question | Answer |
|----------|--------|
| Does the app contain violence? | **No** |
| Does the app contain sexual content or nudity? | **No** |
| Does the app contain profanity or crude humor? | **No** |
| Does the app promote or enable gambling? | **No** |
| Does the app contain controlled substances (drugs, alcohol, tobacco)? | **No** |
| Does the app contain user-generated content? | **Yes** (Product reviews - moderated) |
| Does the app allow users to interact or communicate? | **No** |
| Does the app share user location with others? | **No** |
| Does the app allow purchases? | **Yes** (Physical products) |
| Does the app contain advertisements? | **No** |

### Expected Content Rating
```
PEGI: 3
ESRB: Everyone
IARC: 3+
```

---

## ✅ STEP 7: Policy Compliance Checklist

### Mandatory Requirements for Play Store

| # | Requirement | Status | Implementation |
|---|-------------|--------|----------------|
| 1 | Privacy Policy URL | ✅ Required | Host at: https://shopistr.com/privacy |
| 2 | Privacy Policy Link in App | ✅ Required | Profile → Privacy Policy (URL launcher) |
| 3 | Terms of Service Link in App | ✅ Required | Profile → Terms of Service |
| 4 | Account Deletion Feature | ✅ Required | Profile → Settings → Delete Account |
| 5 | Account Deletion Instructions | ✅ Required | Also mention email option |
| 6 | Data Safety Form | ✅ Required | Complete as per STEP 2 |
| 7 | Target SDK 34+ | ✅ Required | Update build.gradle |
| 8 | 64-bit Support | ✅ Required | arm64-v8a enabled |
| 9 | Permissions Justified | ✅ Required | Minimal permissions used |

### App Code Changes Required

| Change | File | Status |
|--------|------|--------|
| Add Privacy Policy URL | app_constants.dart | ⬜ Pending |
| Add Terms of Service URL | app_constants.dart | ⬜ Pending |
| Add Support Email | app_constants.dart | ⬜ Pending |
| Privacy Policy Link Clickable | profile_page.dart | ⬜ Pending |
| Terms of Service Link Clickable | profile_page.dart | ⬜ Pending |
| Add Delete Account Button | profile_page.dart | ⬜ Pending |
| Add Delete Account Dialog | profile_page.dart | ⬜ Pending |
| Set Target SDK 34 | build.gradle.kts | ⬜ Check |

---

## 🔗 STEP 8: Required URLs

| URL Type | Required | URL |
|----------|----------|-----|
| Privacy Policy | ✅ Mandatory | https://shopistr.com/privacy |
| Terms of Service | ✅ Recommended | https://shopistr.com/terms |
| Support Email | ✅ Mandatory | support@shopistr.com |
| Privacy Email | ✅ Mandatory | privacy@shopistr.com |
| Website | Recommended | https://shopistr.com |

---

## 📱 STEP 9: Store Listing Assets

| Asset | Specifications | Status |
|-------|----------------|--------|
| App Icon (Hi-res) | 512 x 512 px, PNG, 32-bit | ⬜ Required |
| Feature Graphic | 1024 x 500 px, PNG/JPG | ⬜ Required |
| Phone Screenshots | Min 2, Max 8, 16:9 or 9:16 | ⬜ Required |
| Tablet Screenshots (7") | Min 1, 16:9 | ⬜ If tablet support |
| Tablet Screenshots (10") | Min 1, 16:9 | ⬜ If tablet support |
| Promo Video (YouTube) | Optional | ⬜ Optional |

### Screenshot Suggestions
1. Home screen with products
2. Product detail page
3. Cart/Checkout flow
4. Order tracking
5. User profile
6. Payment options

---

## 🚨 STEP 10: Common Rejection Reasons & Fixes

| Issue | How to Fix | Status |
|-------|------------|--------|
| Missing Privacy Policy | Add URL in app + store listing | ⬜ |
| No Account Deletion | Add delete account feature in settings | ⬜ |
| Data Safety Form Incomplete | Fill all sections as per STEP 2 | ⬜ |
| Misleading App Info | Ensure description matches app | ✅ |
| Broken Functionality | Test all features before submission | ⬜ |
| Target SDK Too Low | Update to targetSdk 34 | ⬜ |
| Missing 64-bit | Include arm64-v8a libraries | ✅ |
| Deceptive Permissions | Remove unused permissions | ✅ |
| Copyright Issues | Use original content only | ✅ |

---

## 📝 FINAL PRE-SUBMISSION CHECKLIST

### Code & Build
- [ ] Target SDK is 34
- [ ] 64-bit libraries included (arm64-v8a)
- [ ] Privacy Policy link works in app
- [ ] Terms of Service link works in app
- [ ] Delete Account feature works
- [ ] All permissions justified
- [ ] No crashes on launch
- [ ] Payment flow tested
- [ ] All features working

### Store Listing
- [ ] App icon uploaded (512x512)
- [ ] Feature graphic uploaded (1024x500)
- [ ] At least 2 phone screenshots
- [ ] Short description (80 chars) added
- [ ] Full description added
- [ ] Category: Shopping selected
- [ ] Privacy Policy URL added
- [ ] Contact email added

### Data Safety
- [ ] All data types declared
- [ ] Collection purposes specified
- [ ] Third-party sharing disclosed
- [ ] Security practices confirmed
- [ ] Deletion method confirmed

### Content Rating
- [ ] IARC questionnaire completed
- [ ] Rating applied

---

## 📞 Developer Contact Information

```
Developer Name: [Your Name / Company Name]
Developer Email: support@shopistr.com
Developer Phone: [Your Phone Number]
Developer Website: https://shopistr.com
Developer Address: [Your Full Address]

Privacy Policy URL: https://shopistr.com/privacy
Terms of Service URL: https://shopistr.com/terms
```

---

**Document Version:** 1.0  
**Prepared For:** Shopistr Play Store Submission  
**Date:** February 7, 2026

---

⚠️ **IMPORTANT ACTION ITEMS:**

1. **Host Privacy Policy** - Upload the privacy policy text to your website
2. **Host Terms of Service** - Upload the terms text to your website
3. **Update App Code** - Add URL links and delete account feature
4. **Test Everything** - Verify all features work before submission
5. **Prepare Assets** - Create app icon, screenshots, feature graphic

