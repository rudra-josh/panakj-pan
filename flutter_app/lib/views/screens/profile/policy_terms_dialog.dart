import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class PolicyTermsDialog extends StatelessWidget {
  const PolicyTermsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Privacy Policy & Terms'),
          bottom: const TabBar(
            indicatorColor: AppTheme.premiumGold,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Privacy Policy'),
              Tab(text: 'Terms & Conditions'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _PrivacyPolicyView(),
            _TermsConditionsView(),
          ],
        ),
      ),
    );
  }
}

class _PrivacyPolicyView extends StatelessWidget {
  const _PrivacyPolicyView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('Paan Parlour Privacy Policy', 'Last Updated: August 2026'),
          const SizedBox(height: 16),
          _buildParagraph(
            'Welcome to Pankaj Paan Parlour Home Delivery application ("App"). We respect your privacy and are committed to protecting your personal information.',
          ),
          _buildSectionTitle('1. Information We Collect'),
          _buildParagraph(
            '• Profile Information: Name, Email address, and Mobile number for account creation.\n'
            '• Delivery Location: Street address, GPS coordinates, and Pincode (Botad 364710) to deliver fresh orders to your doorstep.\n'
            '• Order & Transaction History: Items ordered, payment mode, and order timestamps.',
          ),
          _buildSectionTitle('2. How We Use Your Data'),
          _buildParagraph(
            '• Processing and delivering your Paan, Beverage, and Mukhwas orders.\n'
            '• Sending real-time SMS/WhatsApp order tracking updates.\n'
            '• Customer support and loyalty point rewards management.',
          ),
          _buildSectionTitle('3. Data Security & Third Parties'),
          _buildParagraph(
            'We do not sell or rent your personal data to third parties. Payments are handled via secure payment gateways. Location data is strictly used for order fulfillment.',
          ),
          _buildSectionTitle('4. Contact Us'),
          _buildParagraph(
            'If you have questions regarding data privacy, contact us at privacy@paanparlour.com or visit Pankaj Paan Parlour, Station Road, Botad (364710).',
          ),
        ],
      ),
    );
  }
}

class _TermsConditionsView extends StatelessWidget {
  const _TermsConditionsView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('Terms & Conditions of Service', 'Pankaj Paan Parlour Delivery'),
          const SizedBox(height: 16),
          _buildSectionTitle('1. Acceptance of Terms'),
          _buildParagraph(
            'By using the Paan Parlour mobile/web application, you agree to comply with and be bound by these Terms and Conditions.',
          ),
          _buildSectionTitle('2. Age Restriction (18+ Requirement)'),
          _buildParagraph(
            'Strict Policy: Tobacco products and cigarettes listed on our platform are strictly prohibited for sale to individuals under 18 years of age. Age verification may be requested by delivery riders upon doorstep delivery.',
          ),
          _buildSectionTitle('3. Delivery Area & Timings'),
          _buildParagraph(
            'Home delivery is strictly provided within Botad city boundaries (Pincode: 364710). Delivery timings operate from 08:00 AM to 11:30 PM daily, subject to store opening status.',
          ),
          _buildSectionTitle('4. Cancellation & Refund Policy'),
          _buildParagraph(
            '• Orders can be cancelled free of cost prior to store preparation.\n'
            '• In case of damaged or incorrect items delivered, contact support within 30 minutes for replacement or instant Paan Cash refund.',
          ),
          _buildSectionTitle('5. Store Rights'),
          _buildParagraph(
            'Pankaj Paan Parlour reserves the right to accept or decline any order based on stock availability or weather conditions.',
          ),
        ],
      ),
    );
  }
}

Widget _buildHeader(String title, String subtitle) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.mainText),
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 12),
      const Divider(height: 1),
    ],
  );
}

Widget _buildSectionTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Text(
      title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.primaryPaanGreen),
    ),
  );
}

Widget _buildParagraph(String text) {
  return Text(
    text,
    style: const TextStyle(fontSize: 13, color: AppTheme.mainText, height: 1.5),
  );
}
