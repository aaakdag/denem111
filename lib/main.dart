import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'services/app_state.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'screens/ana_ekran.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().initialize();
  await NotificationService().izinIste();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const KuranApp(),
    ),
  );
}

class KuranApp extends StatelessWidget {
  const KuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'Namaz & Kuran',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.acikTema,
      darkTheme: AppTheme.karanlikTema,
      themeMode: state.karanlikTema ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(state.dil),
      supportedLocales: const [
        Locale('tr'),
        Locale('en'),
        Locale('de'),
        Locale('fr'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AnaEkran(),
    );
  }
}
