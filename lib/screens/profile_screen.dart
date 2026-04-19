import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/data_provider.dart';
import '../core/providers/settings_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = auth.user?.id;
      if (userId != null) {
        Provider.of<DataProvider>(context, listen: false).loadProfile(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);

    String getDisplayName() {
      if (auth.loginType == 'Guest') return 'Guest User';
      if (auth.loginType == 'Google' && auth.fullName != null) return auth.fullName!;
      if (auth.email != null) return auth.email!.split('@').first;
      return 'Student User';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 55,
                backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                backgroundImage: auth.avatarUrl != null ? NetworkImage(auth.avatarUrl!) : null,
                child: auth.avatarUrl == null ? Icon(Icons.person, size: 70, color: Theme.of(context).colorScheme.onSecondaryContainer) : null,
              ),
              const SizedBox(height: 24),
              Text(
                getDisplayName(),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              if (auth.loginType != 'Guest' && auth.email != null) ...[
                const SizedBox(height: 8),
                Text(
                  auth.email!,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Logged in via ${auth.loginType}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 16),
              Card(
                child: SwitchListTile(
                  title: const Text('Dark Mode'),
                  value: settings.isDarkMode,
                  onChanged: settings.toggleDarkMode,
                ),
              ),
              const SizedBox(height: 24),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Help & Support', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        child: Text(
                          'How to Use the App?',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ) ??
                              TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildFaqExpansionTile(
                        context: context,
                        question: 'How do I check the remaining balance of student organizations?',
                        answer:
                            'On the Dashboard, you\'ll see the Total Remaining Balance at the top.\n\n'
                            'Scroll down to view individual organizations. Tap any organization to open its details page, where you can see the exact Budget, Total Income, Total Expenses, and Remaining Balance clearly displayed.',
                      ),
                      _buildFaqExpansionTile(
                        context: context,
                        question: 'How can I view transactions and receipts?',
                        answer:
                            'Tap on any organization from the list or Dashboard to see its full transaction history.\n\n'
                            'Each transaction shows the amount, date, and type (income or expense).\n\n'
                            'If a receipt was attached, you\'ll see a small image thumbnail — tap it to open the full receipt in a zoomable viewer (pinch or double-tap to zoom in/out).',
                      ),
                      _buildFaqExpansionTile(
                        context: context,
                        question: 'What do the charts and trends on the Dashboard show?',
                        answer:
                            'The Dashboard gives you a quick overview with summary cards and top organizations.\n\n'
                            'The Income and Expense trends (sparklines) show whether funds are generally increasing or decreasing over time.\n\n'
                            'Green usually means income or positive movement, while red highlights expenses or deficits. This helps you quickly understand the financial health of student organizations.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildHelpCard(
                title: 'Contact Support',
                description: 'Email transparencyledger@addu.edu.ph for fast assistance.',
                actionLabel: 'Email Support',
                onTap: () async {
                  final emailUri = Uri.parse(
                    'mailto:transparencyledger@addu.edu.ph?subject=Transparency%20Ledger%20Support%20Request',
                  );

                  final launched = await launchUrl(
                    emailUri,
                    mode: LaunchMode.externalApplication,
                  );
                  if (!launched && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No email app is available on this device.'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 24),
              _buildHelpCard(
                title: 'About This App',
                description: 'Developed by Matthew Theron B. Diaz, 2nd Year BSIS Student in Ateneo de Davao University.',
              ),
              const SizedBox(height: 48),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Log Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Log Out'),
                      content: const Text('Are you sure you want to log out?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Log Out', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await auth.logout();
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, '/login');
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildHelpCard({
    required String title,
    required String description,
    String? actionLabel,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 15,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              if (actionLabel != null) ...[
                const SizedBox(height: 16),
                Text(
                  actionLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqExpansionTile({
    required BuildContext context,
    required String question,
    required String answer,
  }) {
    return ExpansionTile(
      title: Text(
        question,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      tilePadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
      shape: Border.all(color: Colors.transparent),
      collapsedShape: Border.all(color: Colors.transparent),
      children: [
        Text(
          answer,
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.75),
            height: 1.6,
          ),
        ),
      ],
    );
  }


}
