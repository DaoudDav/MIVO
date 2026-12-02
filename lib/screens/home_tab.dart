import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../services/repo.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../ui/widgets.dart';
import 'frequencies_sheet.dart';
import 'server_screen.dart';
import 'voice_room_screen.dart';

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
  List<VoiceRoomInfo> _rooms = [];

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
      List<VoiceRoomInfo> rooms = [];
      try {
        rooms = await Repo.publicVoiceRooms();
      } catch (e, st) {
        debugPrint('Home public rooms load failed; continuing: $e');
        debugPrintStack(stackTrace: st);
      }
      if (!mounted) return;
      setState(() {
        _freqs = freqs;
        _servers = servers;
        _rooms = rooms;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Home server load failed: $e');
      if (mounted)
        setState(() {
          _error = 'تعذر الاتصال ببيانات MIVO حاليًا. اضغط للتحديث.';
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
    final totalRooms = _rooms.length;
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
            child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 26),
                children: [
                  Row(children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('مساحتك الصوتية',
                              style: TextStyle(
                                  color: p.mut,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text('أهلاً بك في MIVO',
                              style: TextStyle(
                                  color: p.ink,
                                  fontSize: 27,
                                  fontWeight: FontWeight.w900))
                        ])),
                    Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            color: p.ink,
                            borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.mic_rounded, color: lime))
                  ]),
                  const SizedBox(height: 14),
                  Tile(
                      bg: radioPanel,
                      fg: radioText,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Icon(Icons.radio_rounded,
                                  color: radioGreen),
                              const SizedBox(width: 8),
                              const Text('قناة الاستماع',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w800)),
                              const Spacer(),
                              Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                      color: radioGreen,
                                      borderRadius: BorderRadius.circular(5)),
                                  child: const Text('RX READY',
                                      style: TextStyle(
                                          color: radioInk,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900)))
                            ]),
                            const SizedBox(height: 12),
                            Row(children: [
                              Text(selected?.flag ?? '—',
                                  style: const TextStyle(fontSize: 25)),
                              const SizedBox(width: 10),
                              Text(selected?.name ?? 'اختر ترددًا',
                                  style: const TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w900)),
                              const Spacer(),
                              IconButton(
                                  onPressed: () => showFrequencies(context),
                                  color: radioGreen,
                                  icon: const Icon(Icons.tune_rounded))
                            ]),
                            const SizedBox(height: 7),
                            Row(children: [
                              for (var i = 0; i < 16; i++)
                                Expanded(
                                    child: Container(
                                        height: 12,
                                        margin:
                                            const EdgeInsetsDirectional.only(
                                                end: 2),
                                        color: i < 9 ? radioGreen : radioLine))
                            ]),
                            const SizedBox(height: 8),
                            Text('اضغط على قناة للدخول والتحدث بنظام PTT',
                                style:
                                    TextStyle(color: radioMuted, fontSize: 11))
                          ])),
                  const SizedBox(height: 14),
                  Tile(
                      bg: p.ink,
                      fg: p.onInk,
                      child: Row(children: [
                        Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                                color: lime,
                                borderRadius: BorderRadius.circular(16)),
                            child: const Icon(Icons.add_comment_rounded,
                                color: inkC)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              const Text('ابدأ غرفة جديدة',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800)),
                              Text('افتح مساحة للكلام مع مجتمعك',
                                  style: TextStyle(
                                      color: p.onInk.withOpacity(.68),
                                      fontSize: 11))
                            ])),
                        GoButton('إنشاء', onTap: _showCreateRoom)
                      ])),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                        child: TextField(
                            onChanged: (v) => setState(() => _q = v),
                            decoration: InputDecoration(
                                hintText: 'ابحث عن مساحة أو سيرفر',
                                prefixIcon: Icon(Icons.search, color: p.mut),
                                filled: true,
                                fillColor: p.field,
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(22),
                                    borderSide: BorderSide.none)))),
                    const SizedBox(width: 8),
                    IconButton.filled(
                        onPressed: () => showFrequencies(context),
                        icon: const Icon(Icons.cell_tower)),
                    const SizedBox(width: 5),
                    IconButton.filled(
                        tooltip: 'إنشاء غرفة',
                        onPressed: _showCreateRoom,
                        icon: const Icon(Icons.add))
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
                                const Cap('مباشر الآن'),
                                const SizedBox(height: 5),
                                Text(live.name,
                                    style: const TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.w600)),
                                Text('${live.rooms} غرف صوتية مفتوحة',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: p.onInk.withOpacity(.7))),
                                const SizedBox(height: 8),
                                const LevelBars(
                                    active: true,
                                    color: lime,
                                    bars: 6,
                                    height: 20)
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
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(
                                  'ستظهر القنوات والغرف هنا بعد نشر سيرفر حقيقي.',
                                  style: TextStyle(color: p.mut, fontSize: 11))
                            ])),
                        Icon(Icons.info_outline, color: p.mut, size: 19)
                      ])),
                    if (_servers.isEmpty) const SizedBox(height: 10),
                    if (_rooms.isNotEmpty) ...[
                      Row(children: [
                        const Text('الغرف المفتوحة',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w800)),
                        const Spacer(),
                        Text('${_rooms.length} الآن',
                            style: TextStyle(color: p.mut, fontSize: 11))
                      ]),
                      const SizedBox(height: 8),
                      for (final room in _rooms.take(10))
                        Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Tile(
                                onTap: () => _openRoom(room),
                                child: Row(children: [
                                  Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                          color: lilac,
                                          borderRadius:
                                              BorderRadius.circular(13)),
                                      child:
                                          const Icon(Icons.mic, color: inkC)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text(room.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700)),
                                        Text(
                                            '${room.capacity} مقعد · مفتوحة الآن',
                                            style: TextStyle(
                                                color: p.mut, fontSize: 11))
                                      ])),
                                  Icon(Icons.chevron_left, color: p.mut)
                                ])))
                    ],
                    if (_rooms.isNotEmpty) const SizedBox(height: 4),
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
                                    const Text('سيرفرات',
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
                                    const Text('مفتوحة الآن',
                                        style: TextStyle(fontSize: 11))
                                  ])))
                    ]),
                    const SizedBox(height: 12),
                    Row(children: [
                      chip('الكل', 0),
                      chip('المنضم إليها ${s.joined.length}', 1),
                      chip('المفضلة ${s.favs.length}', 2)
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

  Future<void> _showCreateRoom() async {
    final title = TextEditingController();
    final description = TextEditingController();
    var capacity = 20;
    final result = await showDialog<(String, String, int)?>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
                    title: const Text('إنشاء غرفة صوتية'),
                    content: SingleChildScrollView(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      TextField(
                          controller: title,
                          autofocus: true,
                          decoration:
                              const InputDecoration(labelText: 'اسم الغرفة')),
                      const SizedBox(height: 10),
                      TextField(
                          controller: description,
                          maxLines: 2,
                          decoration: const InputDecoration(
                              labelText: 'الوصف (اختياري)')),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                          value: capacity,
                          decoration: const InputDecoration(labelText: 'السعة'),
                          items: [10, 20, 30, 50, 100]
                              .map((value) => DropdownMenuItem(
                                  value: value, child: Text('$value مقعد')))
                              .toList(),
                          onChanged: (value) => setDialogState(
                              () => capacity = value ?? capacity))
                    ])),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('إلغاء')),
                      FilledButton(
                          onPressed: () {
                            final roomTitle = title.text.trim();
                            if (roomTitle.isEmpty) return;
                            Navigator.pop(dialogContext,
                                (roomTitle, description.text.trim(), capacity));
                          },
                          child: const Text('إنشاء'))
                    ])));
    title.dispose();
    description.dispose();
    if (result == null || !mounted) return;
    try {
      await Repo.createVoiceRoom(
          title: result.$1, description: result.$2, capacity: result.$3);
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(this.context)
          .showSnackBar(const SnackBar(content: Text('تم إنشاء الغرفة بنجاح')));
    } catch (e) {
      debugPrint('Create room failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(this.context)
            .showSnackBar(const SnackBar(content: Text('تعذر إنشاء الغرفة')));
      }
    }
  }

  Future<void> _openRoom(VoiceRoomInfo room) async {
    final server = Server(
        id: room.serverId ?? '',
        freq: '',
        name: 'MIVO',
        description: 'غرفة صوتية عامة');
    try {
      await Repo.joinVoiceRoom(room.id);
      if (!mounted) return;
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => VoiceRoomScreen(server: server, room: room)));
      await _load();
    } catch (e) {
      debugPrint('Open room failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر الانضمام للغرفة')));
      }
    }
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
          GoButton(joined ? 'Open' : 'Join', ink: joined, onTap: () async {
            try {
              if (!joined) {
                await Repo.joinServer(server.id);
                s.toggleJoin(server.id);
              }
              if (!context.mounted) return;
              await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ServerScreen(server: server)));
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تعذر الانضمام للسيرفر')));
              }
            }
          })
        ]));
  }
}
