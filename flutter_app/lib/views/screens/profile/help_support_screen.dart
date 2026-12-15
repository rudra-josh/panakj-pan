import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  Future<void> _callPhone(BuildContext context, String rawPhone) async {
    final cleanPhone = rawPhone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    } catch (_) {}

    // Fallback: Copy to clipboard
    await Clipboard.setData(ClipboardData(text: rawPhone));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Phone number "$rawPhone" copied to clipboard!'),
          backgroundColor: AppTheme.primaryPaanGreen,
        ),
      );
    }
  }

  Future<void> _openWhatsApp(BuildContext context, String rawPhone, {String? defaultMsg}) async {
    final digitsOnly = rawPhone.replaceAll(RegExp(r'[^\d]'), '');
    final msg = defaultMsg ?? 'Hello Trupeshbhai Joshi, I need assistance with Pankaj Paan Parlour Botad.';
    final waUrl = Uri.parse('https://wa.me/$digitsOnly?text=${Uri.encodeComponent(msg)}');

    try {
      if (await canLaunchUrl(waUrl)) {
        await launchUrl(waUrl, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}

    // Fallback: Copy to clipboard
    await Clipboard.setData(ClipboardData(text: rawPhone));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('WhatsApp number "$rawPhone" copied! Opening chat...'),
          backgroundColor: const Color(0xFF25D366),
        ),
      );
    }
  }

  void _showFeedbackModal(BuildContext context) {

    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '💬 Send Store Feedback / Support Request',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.mainText),
              ),
              const SizedBox(height: 8),
              const Text(
                'Our Botad parlour manager Trupeshbhai Joshi will review your message instantly.',
                style: TextStyle(fontSize: 12, color: AppTheme.secondaryText),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Describe your question, issue, or special request...',
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (controller.text.trim().isNotEmpty) {
                      Navigator.pop(ctx);
                      _openWhatsApp(context, '+91 98248 84683', defaultMsg: controller.text.trim());
                    }
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Submit Request via WhatsApp'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Store Support Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryDarkGreen,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPaanGreen.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppTheme.premiumGold,
                        child: Icon(Icons.storefront, color: AppTheme.primaryDarkGreen, size: 26),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pankaj Paan Parlour Botad',
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '👤 Manager: Trupeshbhai Joshi',
                              style: TextStyle(color: AppTheme.premiumGold, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Station Road, Near Bus Stand, Botad (364710)',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                            Text(
                              '⏰ Store Open Daily: 08:00 AM - 11:30 PM',
                              style: TextStyle(color: AppTheme.premiumGold, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24, height: 1),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _callPhone(context, '+91 98248 84683'),
                          icon: const Icon(Icons.phone, size: 16),
                          label: const Text('Call Manager', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryPaanGreen,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openWhatsApp(context, '+91 98248 84683'),
                          icon: const Icon(Icons.chat_bubble_outline, size: 16),
                          label: const Text('WhatsApp', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Frequently Asked Questions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.mainText),
            ),
            const SizedBox(height: 12),

            _buildFaqTile(
              '⚡ How fast is home delivery in Botad?',
              'We deliver fresh, temperature-controlled Royal Paan, Cold Drinks & Mukhwas within 15-25 minutes anywhere inside Botad city limits.',
            ),
            _buildFaqTile(
              '💵 What payment options do you accept?',
              'We accept Cash on Delivery (COD) for all home delivery orders in Botad. You can pay cash upon doorstep delivery.',
            ),

            _buildFaqTile(
              '🍃 Can I request custom sweetness or ingredients?',
              'Absolutely! You can specify your preference (e.g. Extra Gulkand, Less Saunf, Menthol Level) in order notes during checkout.',
            ),
            _buildFaqTile(
              '🔞 What is the policy on tobacco products?',
              'In accordance with legal guidelines, tobacco products are age-restricted and delivered only to adult buyers (18+ years).',
            ),

            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppTheme.primaryPaanGreen,
                  child: Icon(Icons.support_agent, color: Colors.white),
                ),
                title: const Text('Still need help?', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Submit a support ticket directly to Trupeshbhai Joshi.'),
                trailing: const Icon(Icons.chevron_right, color: AppTheme.primaryPaanGreen),
                onTap: () => _showFeedbackModal(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqTile(String title, String content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ExpansionTile(
        title: Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.mainText),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          Text(
            content,
            style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText, height: 1.4),
          ),
        ],
      ),
    );
  }
}
