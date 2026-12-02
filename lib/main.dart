import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'screens/auth_screen.dart';
import 'screens/shell.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MivoBootstrap());
}

Future<void> _bootstrap() async {
  final localState = AppState.I.load();
  await Supabase.initialize(
      url: Config.supabaseUrl, publishableKey: Config.supabaseAnonKey);
  await localState;
}

class MivoBootstrap extends StatefulWidget {
  const MivoBootstrap({super.key});
  @override
  State<MivoBootstrap> createState() => _MivoBootstrapState();
}

class _MivoBootstrapState extends State<MivoBootstrap> {
  late final Future<void> _ready = _bootstrap();

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
      future: _ready,
      builder: (_, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
              debugShowCheckedModeBanner: false,
              home: Scaffold(
                  body: Center(
                      child: Text('تعذر تشغيل MIVO: ${snapshot.error}'))));
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
              debugShowCheckedModeBanner: false, home: MivoSplash());
        }
        return const HotmicApp();
      });
}

class MivoSplash extends StatelessWidget {
  const MivoSplash({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
      backgroundColor: creamC,
      body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.mic_rounded, color: inkC, size: 58),
        SizedBox(height: 12),
        Text('MIVO',
            style: TextStyle(
                color: inkC, fontSize: 30, fontWeight: FontWeight.w900)),
        SizedBox(height: 16),
        SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(color: emerald, strokeWidth: 2))
      ])));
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
