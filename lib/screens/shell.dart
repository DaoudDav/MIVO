import 'dart:async';
import 'package:flutter/material.dart';
import '../services/repo.dart';
import '../theme.dart';
import 'contacts_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  Timer? _beat;

  @override
  void initState() {
    super.initState();
    _tick();
    _beat = Timer.periodic(const Duration(seconds: 60), (_) => _tick());
  }

  void _tick() => Repo.heartbeat().catchError((_) {}); // حالة "أونلاين"

  @override
  void dispose() {
    _beat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    const icons = [Icons.home_rounded, Icons.contacts_rounded, Icons.person_rounded];
    return Scaffold(
      body: IndexedStack(index: _i, children: const [HomeTab(), ContactsTab(), ProfileTab()]),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 6),
          child: Center(
            heightFactor: 1,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: dark ? const Color(0xFF2A2A30) : inkC, borderRadius: BorderRadius.circular(28)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (var k = 0; k < 3; k++)
                  GestureDetector(
                    onTap: () => setState(() => _i = k),
                    child: Container(
                      width: 56,
                      height: 38,
                      decoration: BoxDecoration(color: _i == k ? p.acc : Colors.transparent, borderRadius: BorderRadius.circular(19)),
                      child: Icon(icons[k], color: _i == k ? Colors.white : const Color(0xFFA9A9A9), size: 22),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
