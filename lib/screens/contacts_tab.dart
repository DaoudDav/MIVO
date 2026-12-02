import 'dart:async';
import 'package:flutter/material.dart';
import '../services/repo.dart';
import '../theme.dart';
import '../ui/avatar.dart';
import '../ui/widgets.dart';
import 'chat_screen.dart';

class ContactsTab extends StatefulWidget {
  const ContactsTab({super.key});
  @override
  State<ContactsTab> createState() => _ContactsTabState();
}

class _ContactsTabState extends State<ContactsTab> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _load();
    _t = Timer.periodic(const Duration(seconds: 30), (_) => _load());
  }

  Future<void> _load() async {
    try {
      final r = await Repo.contacts();
      if (mounted)
        setState(() {
          _rows = r;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final online = _rows
        .where((r) =>
            Repo.isOnline((r['profiles'] as Map?)?['last_seen_at'] as String?))
        .toList();
    final offline = _rows.where((r) => !online.contains(r)).toList();

    Widget row(Map<String, dynamic> r, bool on) {
      final pr = (r['profiles'] as Map?) ?? {};
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Opacity(
          opacity: on ? 1 : 0.6,
          child: Tile(
            radius: 18,
            pad: const EdgeInsets.all(9),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ChatScreen(contact: r))),
            child: Row(children: [
              AvatarTile(avatar: 0, skin: 0, tee: 0, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${pr['display_name'] ?? pr['username'] ?? 'user'}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(on ? 'Online' : 'Offline',
                          style: TextStyle(
                              fontSize: 11,
                              color: on ? const Color(0xFF2FBF71) : p.mut)),
                    ]),
              ),
              IconButton(
                icon: const Icon(Icons.bookmark, color: Color(0xFFF5B301)),
                tooltip: 'Remove contact',
                onPressed: () async {
                  await Repo.removeContact(r['friend_id'] as String);
                  _load();
                },
              ),
            ]),
          ),
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.all(12), children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(3, 4, 3, 10),
              child: Row(children: [
                const Expanded(
                    child: Text('المحادثات',
                        style: TextStyle(
                            fontSize: 25, fontWeight: FontWeight.w800))),
                IconButton(
                    onPressed: _load,
                    icon: Icon(Icons.refresh_rounded, color: p.ink))
              ])),
          if (_loading)
            const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator())),
          if (!_loading && _rows.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(children: [
                Icon(Icons.contacts_outlined, size: 48, color: p.mut),
                const SizedBox(height: 10),
                const Text('No contacts yet',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text('Add people from inside a channel or voice room.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.mut)),
              ]),
            ),
          if (online.isNotEmpty) ...[
            Padding(
                padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
                child: Cap('Online ${online.length}', color: p.mut)),
            for (final r in online) row(r, true),
          ],
          if (offline.isNotEmpty) ...[
            Padding(
                padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
                child: Cap('Offline', color: p.mut)),
            for (final r in offline) row(r, false),
          ],
        ]),
      ),
    );
  }
}
