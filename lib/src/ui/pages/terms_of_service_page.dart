/// Terms of Service Page - Display terms and conditions
library;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/config/app_constants.dart';

/// Terms of Service page for Play Store compliance
class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
              '1. Acceptance of Terms',
              '''
By downloading, installing, or using the ${AppConstants.appName} app, you agree to be bound by these Terms of Service. If you disagree with any part of these Terms, you may not use the App.

These Terms constitute a legally binding agreement between you and ${AppConstants.appName}.''',
            ),
            _buildSection(
              context,
              '2. Eligibility',
              '''
• You must be at least 13 years old to use this App
• Users between 13-18 must have parental or guardian consent
• By using the App, you represent that you meet these requirements
• You must have the legal capacity to enter into this agreement''',
            ),
            _buildSection(
              context,
              '3. Account Registration',
              '''
• You must provide accurate, current, and complete information
• You are responsible for maintaining the confidentiality of your password
• You are responsible for all activities under your account
• Notify us immediately of any unauthorized access
• We reserve the right to suspend or terminate accounts that violate these Terms
• One account per person; multiple accounts may be terminated''',
            ),
            _buildSection(
              context,
              '4. Products and Orders',
              '''
4.1 Product Information:
• We strive for accuracy in product descriptions and images
• Colors may vary slightly due to device display differences
• Handmade products may have minor variations (not defects)
• Product availability is subject to change

4.2 Pricing:
• All prices are in Indian Rupees (${AppConstants.currencySymbol}) unless stated otherwise
• Prices are subject to change without prior notice
• Promotional offers are valid for limited periods
• We reserve the right to correct pricing errors

4.3 Orders:
• Order confirmation does not guarantee product availability
• We reserve the right to cancel orders due to pricing errors, stock unavailability, or suspected fraud
• Orders are subject to verification''',
            ),
            _buildSection(
              context,
              '5. Payments',
              '''
• We accept payments via UPI, Credit/Debit Cards, Net Banking, Wallets, and Cash on Delivery
• Payments are processed securely through Razorpay
• You agree to pay all charges at the prices in effect when incurred
• We are not responsible for payment gateway issues
• All payments are final unless otherwise stated in our refund policy
• You authorize us to charge your selected payment method''',
            ),
            _buildSection(
              context,
              '6. Shipping and Delivery',
              '''
• Delivery times are estimates and not guaranteed
• Shipping charges apply as displayed at checkout
• Free shipping on orders above ${AppConstants.currencySymbol}${AppConstants.freeShippingThreshold.toInt()} (standard delivery)
• Risk of loss passes to you upon delivery
• Please inspect packages upon delivery
• We are not responsible for delays due to carrier issues or force majeure''',
            ),
            _buildSection(
              context,
              '7. Returns and Refunds',
              '''
• Returns accepted within 7 days of delivery
• Items must be unused, unwashed, and in original packaging
• Refunds will be processed within 7-10 business days
• Original shipping charges are non-refundable
• Some items may not be eligible for return (marked on product page)
• Damaged or defective items will be replaced or refunded
• Return shipping costs may apply''',
            ),
            _buildSection(
              context,
              '8. User Conduct',
              '''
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
• Use automated systems to access the App
• Harass, abuse, or harm other users''',
            ),
            _buildSection(
              context,
              '9. User-Generated Content',
              '''
• You retain ownership of content you submit (reviews, ratings)
• By submitting content, you grant us a non-exclusive, royalty-free, worldwide license to use, display, modify, and distribute such content
• We may remove content that violates these Terms
• You are solely responsible for your content
• Content must be accurate and not misleading
• You must not submit content that infringes third-party rights''',
            ),
            _buildSection(
              context,
              '10. Intellectual Property',
              '''
• All content, logos, trademarks, and intellectual property belong to ${AppConstants.appName} or its licensors
• You may not copy, modify, distribute, sell, or lease any part of our App or content without permission
• You may not use our trademarks without written consent
• The App design, code, and features are proprietary
• Unauthorized use may result in legal action''',
            ),
            _buildSection(
              context,
              '11. Disclaimer of Warranties',
              '''
THE APP IS PROVIDED "AS IS" AND "AS AVAILABLE" WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO:

• MERCHANTABILITY
• FITNESS FOR A PARTICULAR PURPOSE
• NON-INFRINGEMENT
• UNINTERRUPTED OR ERROR-FREE OPERATION

We do not warrant that the App will meet your requirements or that defects will be corrected.''',
            ),
            _buildSection(
              context,
              '12. Limitation of Liability',
              '''
TO THE MAXIMUM EXTENT PERMITTED BY LAW:

• We shall not be liable for any indirect, incidental, special, consequential, or punitive damages
• Our total liability shall not exceed the amount you paid for the specific product/service giving rise to the claim
• We are not liable for third-party actions or services
• We are not liable for loss of data, profits, or business opportunities''',
            ),
            _buildSection(
              context,
              '13. Indemnification',
              '''
You agree to indemnify and hold harmless ${AppConstants.appName}, its officers, directors, employees, and agents from any claims, damages, losses, liabilities, costs, or expenses arising from:

• Your use of the App
• Your violation of these Terms
• Your violation of any third-party rights
• Your user-generated content
• Any fraudulent or illegal activity''',
            ),
            _buildSection(
              context,
              '14. Termination',
              '''
• We may terminate or suspend your account at any time for violation of these Terms, without prior notice
• You may terminate your account at any time through the App settings
• Upon termination, your right to use the App ceases immediately
• Sections that should survive termination will remain in effect
• We may retain certain data as required by law''',
            ),
            _buildSection(
              context,
              '15. Governing Law',
              '''
• These Terms are governed by the laws of India
• Any disputes shall be resolved through arbitration
• You agree to submit to the exclusive jurisdiction of courts in India
• The United Nations Convention on Contracts for the International Sale of Goods does not apply''',
            ),
            _buildSection(
              context,
              '16. Changes to Terms',
              '''
• We reserve the right to modify these Terms at any time
• We will notify you of changes through the App or email
• Continued use after changes constitutes acceptance
• Check this page periodically for updates
• Material changes will be notified at least 30 days in advance''',
            ),
            _buildSection(
              context,
              '17. Contact Us',
              '''
For questions about these Terms:

Email: ${AppConstants.supportEmail}
Privacy: ${AppConstants.privacyEmail}

We will respond to inquiries within 48 business hours.''',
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
              Icon(Icons.description, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Text(
                'Terms of Service',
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
            'Effective Date: February 7, 2026',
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
          Icon(Icons.handshake, color: AppTheme.primaryColor, size: 40),
          const SizedBox(height: 12),
          Text(
            'Agreement',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'By using ${AppConstants.appName}, you acknowledge that you have read, understood, and agree to be bound by these Terms of Service.',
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
