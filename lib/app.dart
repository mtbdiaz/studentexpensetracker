import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/organization_details_screen.dart';
import 'screens/organizations_list_screen.dart';
import 'screens/all_receipts_screen.dart';
import 'screens/income_leaderboard_screen.dart';
import 'models/organization.dart';
import 'core/providers/settings_provider.dart';

class TransparencyLedgerApp extends StatelessWidget {
  const TransparencyLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return MaterialApp(
          title: 'Transparency Ledger',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.themeMode,
          home: const SplashScreen(),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/main': (context) => const MainScreen(),
            '/organizations': (context) => const OrganizationsListScreen(),
            '/all-receipts': (context) => const AllReceiptsScreen(),
            '/income-leaderboard': (context) => const IncomeLeaderboardScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/organization-details' && settings.arguments is Organization) {
              final org = settings.arguments as Organization;
              return PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    OrganizationDetailsScreen(organization: org),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
              );
            }
            if (settings.name == '/organizations') {
              final args = settings.arguments as Map<String, dynamic>?;
              final showFinancials = args?['showFinancials'] as bool? ?? true;
              return MaterialPageRoute(
                builder: (context) => OrganizationsListScreen(showFinancials: showFinancials),
              );
            }
            return null;
          },
        );
      },
    );
  }
}