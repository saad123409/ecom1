/// Privacy Policy Page - Display privacy policy content
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/config/app_constants.dart';

/// Privacy Policy page for Play Store compliance
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildSection(
              context,
              '1. Information We Collect',
              '''
1.1 Information You Provide Directly:
• Account Information: Name, email address, phone number, password
• Delivery Information: Shipping address, contact details
• Payment Information: Processed securely via Razorpay (not stored by us)
• Profile Information: Profile picture (optional)
• User Content: Product reviews and ratings

1.2 Information Collected Automatically:
• Device Information: Device model, operating system version, unique device identifiers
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
• Files or documents''',
            ),
            _buildSection(
              context,
              '2. How We Use Your Information',
              '''
We use the collected information for:

• Account Management: Create and manage your account
• Order Processing: Process, fulfill, and deliver your orders
• Communication: Send order confirmations, shipping updates, and support responses
• Push Notifications: Send order updates and promotional offers (with your consent)
• Personalization: Provide personalized product recommendations
• Analytics: Understand app usage to improve functionality
• Security: Detect and prevent fraud, unauthorized access
• Legal Compliance: Comply with applicable laws and regulations''',
            ),
            _buildSection(
              context,
              '3. Information Sharing and Disclosure',
              '''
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

WE DO NOT:
• Sell your personal information to third parties
• Share your data with advertisers for targeted advertising
• Rent or lease your personal information''',
            ),
            _buildSection(
              context,
              '4. Data Security',
              '''
We implement appropriate security measures to protect your information:

• Encryption: All data transmitted using SSL/TLS encryption (HTTPS)
• Secure Storage: Data stored on secure Google Cloud servers
• Payment Security: Payments processed by PCI-DSS compliant Razorpay
• Access Controls: Limited access to personal data on need-to-know basis
• Regular Audits: Periodic security assessments and updates

While we strive to protect your information, no method of transmission over the internet is 100% secure.''',
            ),
            _buildSection(
              context,
              '5. Your Rights and Choices',
              '''
You have the right to:

• Access: View your personal data in the app's Profile section
• Correction: Update your profile information at any time
• Deletion: Delete your account and associated data through:
  - In-app: Profile → Delete Account
  - Email: Send request to ${AppConstants.privacyEmail}
• Opt-out: 
  - Disable push notifications in device settings
  - Unsubscribe from marketing emails
• Data Portability: Request a copy of your data via email''',
            ),
            _buildSection(
              context,
              '6. Data Retention',
              '''
We retain your data as follows:

• Account Data: Until you delete your account
• Order History: For 7 years (legal/tax compliance requirements)
• Analytics Data: Aggregated and anonymized, retained indefinitely
• Crash Logs: Retained for 90 days

After account deletion, your personal data will be removed within 30 days, except where retention is required by law.''',
            ),
            _buildSection(
              context,
              '7. Children\'s Privacy',
              '''
Our App is not intended for children under 13 years of age. We do not knowingly collect personal information from children under 13. If we discover that a child under 13 has provided us with personal information, we will delete it immediately.

If you are a parent or guardian and believe your child has provided us with personal information, please contact us at ${AppConstants.privacyEmail}.''',
            ),
            _buildSection(
              context,
              '8. Third-Party Services',
              '''
Our app uses the following third-party services:

• Firebase (Google): Authentication, Database, Analytics, Crash Reporting
  Privacy Policy: https://firebase.google.com/support/privacy

• Google Sign-In: Social authentication
  Privacy Policy: https://policies.google.com/privacy

• Razorpay: Payment processing
  Privacy Policy: https://razorpay.com/privacy/

Each third-party service has its own privacy policy governing data use.''',
            ),
            _buildSection(
              context,
              '9. Changes to This Policy',
              '''
We may update this Privacy Policy from time to time. We will notify you of any changes by:

• Posting the new Privacy Policy in the app
• Updating the "Last Updated" date
• Sending a push notification or email for significant changes

Your continued use of the App after changes constitutes acceptance of the updated Privacy Policy.''',
            ),
            _buildSection(
              context,
              '10. Contact Us',
              '''
If you have questions about this Privacy Policy or our data practices:

Email: ${AppConstants.privacyEmail}
Support: ${AppConstants.supportEmail}

For data deletion requests, please email: ${AppConstants.privacyEmail}''',
            ),
            const SizedBox(height: 32),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.privacy_tip, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Text(
                'Privacy Policy',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white70,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Last Updated: February 7, 2026',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white60,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            content.trim(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.6,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.primaryColor.withAlpha(51)),
      ),
      child: Column(
        children: [
          Icon(Icons.verified_user, color: AppTheme.primaryColor, size: 40),
          const SizedBox(height: 12),
          Text(
            'Your Privacy Matters',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'We are committed to protecting your personal information and being transparent about what data we collect.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}
