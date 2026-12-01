import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'screens/auth_screen.dart';
import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
      url: Config.supabaseUrl, publishableKey: Config.supabaseAnonKey);
  await AppState.I.load();
  runApp(const HotmicApp());
}

class HotmicApp extends StatelessWidget {
  const HotmicApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: AppState.I,
        builder: (_, __) => MaterialApp(
          title: 'MIVO',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: AppState.I.dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: StreamBuilder<AuthState>(
            stream: Supabase.instance.client.auth.onAuthStateChange,
            builder: (_, __) =>
                Supabase.instance.client.auth.currentSession == null
                    ? const AuthScreen()
                    : const Shell(),
          ),
        ),
      );
}
