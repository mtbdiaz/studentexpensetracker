
// Matthew Theron B. Diaz

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/data_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/providers/analytics_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://cuaduhsxecopgdqjphav.supabase.co',
    anonKey: 'sb_secret_E7ESh-hn-VMmssjdQWwDtA_zKolYdy7',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
      ],
      child: const TransparencyLedgerApp(),
    ),
  );
}
