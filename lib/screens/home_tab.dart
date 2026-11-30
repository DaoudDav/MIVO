import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../ui/widgets.dart';
import 'frequencies_sheet.dart';
import 'server_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _q = '';
  int _tab = 0; // 0 الكل، 1 المنضم، 2 المفضلة

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (ctx, _) {
        final s = AppState.I;
        final f = freqByCode(s.freq);
        final all = serversFor(s.freq);
        final totalRooms = all.fold<int>(0, (a, b) => a + b.rooms);
        final live = all.firstWhere((x) => s.joined.contains(x.id), orElse: () => all.first);
        var list = all;
        if (_q.isNotEmpty) list = list.where((x) => x.name.toLowerCase().contains(_q.toLowerCase())).toList();
        if (_tab == 1) list = list.where((x) => s.joined.contains(x.id)).toList();
        if (_tab == 2) list = list.where((x) => s.favs.contains(x.id)).toList();
        final joinedN = all.where((x) => s.joined.contains(x.id)).length;
        final favN = all.where((x) => s.favs.contains(x.id)).length;

        Widget chip(String t, int i) => GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: Container(
                margin: const EdgeInsets.only(right: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: _tab == i ? p.ink : p.card, borderRadius: BorderRadius.circular(16)),
                child: Text(t, style: TextStyle(fontSize: 12, color: _tab == i ? p.onInk : p.mut)),
              ),
            );

        return SafeArea(
          bottom: false,
          child: ListView(padding: const EdgeInsets.all(12), children: [
            // شريط البحث + أيقونة الترددات
            Row(children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: InputDecoration(
                    hintText: 'Search servers',
                    prefixIcon: Icon(Icons.search, color: p.mut),
                    filled: true,
                    fillColor: p.field,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Frequencies',
                child: GestureDetector(
                  onTap: () => showFrequencies(ctx),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(15)),
                      child: const Icon(Icons.cell_tower, color: lime, size: 22),
                    ),
                    Positioned(
                      top: -3,
                      right: -3,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(color: p.acc, shape: BoxShape.circle, border: Border.all(color: p.bg, width: 2)),
                      ),
                    ),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => showFrequencies(ctx),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                  decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(f.flag, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(f.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 6),
                    Text('frequency', style: TextStyle(fontSize: 12, color: p.mut)),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Tile(
              bg: p.ink,
              fg: p.onInk,
              onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => ServerScreen(server: live))),
              child: SizedBox(
                width: double.infinity,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Cap('Live now'),
                  const SizedBox(height: 4),
                  Text(live.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text('${live.rooms} voice rooms · ${live.online} online', style: TextStyle(fontSize: 11, color: p.onInk.withOpacity(0.7))),
                  const SizedBox(height: 8),
                  LevelBars(active: true, color: lime, bars: 6, height: 20),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: Tile(bg: lime, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Cap('Favorites'),
                  const SizedBox(height: 4),
                  Text('$favN', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  const Text('servers', style: TextStyle(fontSize: 11)),
                ])),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Tile(bg: lilac, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Cap('Voice rooms'),
                  const SizedBox(height: 4),
                  Text('$totalRooms', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  const Text('live now', style: TextStyle(fontSize: 11)),
                ])),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [chip('All', 0), chip('Joined $joinedN', 1), chip('Favorites $favN', 2)]),
            const SizedBox(height: 10),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.all(28),
                child: Center(child: Text(_tab == 1 ? 'No joined servers yet' : _tab == 2 ? 'No favorites yet' : 'No servers found', style: TextStyle(color: p.mut))),
              ),
            for (final sv in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ServerCard(server: sv),
              ),
            const SizedBox(height: 8),
          ]),
        );
      },
    );
  }
}

class ServerCard extends StatelessWidget {
  final Server server;
  const ServerCard({super.key, required this.server});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = AppState.I;
    final joined = s.joined.contains(server.id);
    final fav = s.favs.contains(server.id);
    Widget meta(IconData i, String t) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(i, size: 12, color: p.mut), const SizedBox(width: 2), Text(t, style: TextStyle(fontSize: 10, color: p.mut))]),
        );
    return Tile(
      radius: 20,
      pad: const EdgeInsets.all(10),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ServerScreen(server: server))),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: server.color, borderRadius: BorderRadius.circular(12)),
          child: Text(server.letter, style: const TextStyle(color: inkC, fontWeight: FontWeight.w600, fontSize: 15)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(server.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Wrap(children: [
              meta(Icons.circle, '${server.online} online'),
              meta(Icons.settings_input_antenna, '${server.channels}'),
              meta(Icons.mic, '${server.rooms}'),
            ]),
          ]),
        ),
        GestureDetector(
          onTap: () => s.toggleFav(server.id),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(fav ? Icons.star : Icons.star_border, size: 20, color: fav ? const Color(0xFFF5B301) : p.mut),
          ),
        ),
        GoButton(
          joined ? 'Open' : 'Join',
          ink: joined,
          onTap: () {
            if (!joined) s.toggleJoin(server.id);
            Navigator.push(context, MaterialPageRoute(builder: (_) => ServerScreen(server: server)));
          },
        ),
      ]),
    );
  }
}
