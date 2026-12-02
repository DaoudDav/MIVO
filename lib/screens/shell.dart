import 'dart:async';
import 'package:flutter/material.dart';
import '../services/repo.dart';
import '../theme.dart';
import 'contacts_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';
import 'store_tab.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  Timer? _beat;
  late final List<Widget> _tabs = [
    const HomeTab(),
    const SizedBox.shrink(),
    const SizedBox.shrink(),
    const SizedBox.shrink()
  ];
  static const _icons = [
    Icons.home_rounded,
    Icons.people_alt_rounded,
    Icons.storefront_rounded,
    Icons.person_rounded
  ];
  static const _labels = ['الرئيسية', 'الأصدقاء', 'المتجر', 'الملف'];
  @override
  void initState() {
    super.initState();
    _tick();
    _beat = Timer.periodic(const Duration(seconds: 60), (_) => _tick());
  }

  void _tick() => Repo.heartbeat().catchError((_) {});

  void _openTab(int index) {
    if (_tabs[index] is SizedBox) {
      _tabs[index] = switch (index) {
        1 => const ContactsTab(),
        2 => const StoreTab(),
        3 => const ProfileTab(),
        _ => const HomeTab(),
      };
    }
    setState(() => _i = index);
  }

  @override
  void dispose() {
    _beat?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
        body: IndexedStack(index: _i, children: _tabs),
        bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
                decoration: BoxDecoration(
                    color: dark ? radioPanel : Colors.white,
                    border: Border(top: BorderSide(color: p.row))),
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                child: Row(children: [
                  for (var k = 0; k < _labels.length; k++)
                    Expanded(
                        child: GestureDetector(
                            onTap: () => _openTab(k),
                            child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                    color: _i == k ? p.row : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8)),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(_icons[k],
                                          color: _i == k ? inkC : p.mut,
                                          size: 21),
                                      const SizedBox(height: 2),
                                      Text(_labels[k],
                                          style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: _i == k
                                                  ? FontWeight.w800
                                                  : FontWeight.w500,
                                              color: _i == k ? inkC : p.mut))
                                    ]))))
                ]))));
  }
}
