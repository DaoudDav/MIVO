import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../services/repo.dart';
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
  int _tab = 0;
  bool _loading = true;
  String? _error;
  List<Freq> _freqs = [];
  List<Server> _servers = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      List<Freq> freqs = [];
      try {
        freqs = await Repo.frequencies();
      } catch (e, st) {
        debugPrint('Home frequency load failed; continuing without filter: $e');
        debugPrintStack(stackTrace: st);
      }
      final matches = freqs.where((f) => f.code == AppState.I.freq).toList();
      final selected = matches.isNotEmpty
          ? matches.first
          : (freqs.isEmpty ? null : freqs.first);
      final servers = await Repo.servers(frequencyId: selected?.id);
      if (!mounted) return;
      setState(() {
        _freqs = freqs;
        _servers = servers;
        _loading = false;
      });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = kDebugMode
              ? 'تعذر تحميل بيانات MIVO: $e'
              : 'تعذر الاتصال ببيانات MIVO حاليًا';
          _loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = AppState.I;
    final matchingFreqs = _freqs.where((f) => f.code == s.freq).toList();
    final selected = matchingFreqs.isNotEmpty
        ? matchingFreqs.first
        : (_freqs.isEmpty ? null : _freqs.first);
    var list = _servers
        .where((x) =>
            _q.isEmpty || x.name.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    if (_tab == 1) list = list.where((x) => s.joined.contains(x.id)).toList();
    if (_tab == 2) list = list.where((x) => s.favs.contains(x.id)).toList();
    final totalRooms = _servers.fold<int>(0, (a, b) => a + b.rooms);
    final liveServers = _servers.where((x) => x.rooms > 0).toList();
    final live = liveServers.isEmpty ? null : liveServers.first;

    Widget chip(String text, int i) => GestureDetector(
        onTap: () => setState(() => _tab = i),
        child: Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
                color: _tab == i ? p.ink : p.card,
                borderRadius: BorderRadius.circular(16)),
            child: Text(text,
                style: TextStyle(
                    fontSize: 12, color: _tab == i ? p.onInk : p.mut))));

    return SafeArea(
        bottom: false,
        child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(padding: const EdgeInsets.all(12), children: [
              Row(children: [
                Expanded(
                    child: TextField(
                        onChanged: (v) => setState(() => _q = v),
                        decoration: InputDecoration(
                            hintText: 'Search servers',
                            prefixIcon: Icon(Icons.search, color: p.mut),
                            filled: true,
                            fillColor: p.field,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(22),
                                borderSide: BorderSide.none)))),
                const SizedBox(width: 8),
                IconButton.filled(
                    onPressed: () => showFrequencies(context),
                    icon: const Icon(Icons.cell_tower))
              ]),
              const SizedBox(height: 10),
              if (_loading)
                const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator())),
              if (!_loading && _error != null)
                Tile(
                    onTap: _load,
                    child: Row(children: [
                      Icon(Icons.refresh, color: p.acc),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!))
                    ])),
              if (!_loading && _error == null) ...[
                if (selected != null)
                  GestureDetector(
                      onTap: () => showFrequencies(context),
                      child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Tile(
                              pad: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              radius: 18,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(selected.flag),
                                    const SizedBox(width: 6),
                                    Text(selected.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(width: 5),
                                    Text('frequency',
                                        style: TextStyle(color: p.mut))
                                  ])))),
                const SizedBox(height: 10),
                if (live != null)
                  Tile(
                      bg: p.ink,
                      fg: p.onInk,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ServerScreen(server: live))),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Cap('Live now'),
                            const SizedBox(height: 5),
                            Text(live.name,
                                style: const TextStyle(
                                    fontSize: 21, fontWeight: FontWeight.w600)),
                            Text('${live.rooms} voice rooms',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: p.onInk.withOpacity(.7))),
                            const SizedBox(height: 8),
                            const LevelBars(
                                active: true, color: lime, bars: 6, height: 20)
                          ])),
                if (live != null) const SizedBox(height: 8),
                if (_servers.isEmpty)
                  Tile(
                      child: Row(children: [
                    Icon(Icons.cell_tower_outlined, color: p.acc),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          const Text('لا توجد سيرفرات منشورة بعد',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text('ستظهر القنوات والغرف هنا بعد نشر سيرفر حقيقي.',
                              style: TextStyle(color: p.mut, fontSize: 11))
                        ])),
                    Icon(Icons.info_outline, color: p.mut, size: 19)
                  ])),
                if (_servers.isEmpty) const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                      child: Tile(
                          bg: lime,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Cap('Favorites'),
                                const SizedBox(height: 4),
                                Text('${s.favs.length}',
                                    style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600)),
                                const Text('servers',
                                    style: TextStyle(fontSize: 11))
                              ]))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Tile(
                          bg: lilac,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Cap('Voice rooms'),
                                const SizedBox(height: 4),
                                Text('$totalRooms',
                                    style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w600)),
                                const Text('open now',
                                    style: TextStyle(fontSize: 11))
                              ])))
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  chip('All', 0),
                  chip('Joined ${s.joined.length}', 1),
                  chip('Favorites ${s.favs.length}', 2)
                ]),
                const SizedBox(height: 10),
                if (list.isEmpty)
                  Padding(
                      padding: const EdgeInsets.all(30),
                      child: Center(
                          child: Text(
                              _tab == 1
                                  ? 'No joined servers yet'
                                  : _tab == 2
                                      ? 'No favorites yet'
                                      : 'No servers found',
                              style: TextStyle(color: p.mut)))),
                for (final server in list)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ServerCard(server: server)),
              ],
            ])));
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
    return Tile(
        radius: 20,
        pad: const EdgeInsets.all(10),
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ServerScreen(server: server))),
        child: Row(children: [
          Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: server.color, borderRadius: BorderRadius.circular(12)),
              child: Text(server.letter,
                  style: const TextStyle(
                      color: inkC, fontWeight: FontWeight.w600, fontSize: 15))),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(server.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text('${server.channels} channels · ${server.rooms} rooms',
                    style: TextStyle(fontSize: 10, color: p.mut))
              ])),
          IconButton(
              onPressed: () => s.toggleFav(server.id),
              icon: Icon(fav ? Icons.star : Icons.star_border,
                  size: 20, color: fav ? const Color(0xFFF5B301) : p.mut)),
          GoButton(joined ? 'Open' : 'Join', ink: joined, onTap: () {
            if (!joined) s.toggleJoin(server.id);
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ServerScreen(server: server)));
          })
        ]));
  }
}
