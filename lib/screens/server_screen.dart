import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../services/repo.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../ui/widgets.dart';
import 'channel_screen.dart';
import 'voice_room_screen.dart';

class ServerScreen extends StatefulWidget {
  final Server server;
  const ServerScreen({super.key, required this.server});
  @override
  State<ServerScreen> createState() => _ServerScreenState();
}

class _ServerScreenState extends State<ServerScreen> {
  List<Channel> _channels = [];
  List<VoiceRoomInfo> _rooms = [];
  bool _loading = true;
  String? _error;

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
      final result = await Future.wait(
          [Repo.channels(widget.server.id), Repo.voiceRooms(widget.server.id)]);
      if (mounted)
        setState(() {
          _channels = result[0] as List<Channel>;
          _rooms = result[1] as List<VoiceRoomInfo>;
          _loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          _loading = false;
          _error = kDebugMode
              ? 'تعذر تحميل القنوات والغرف: $e'
              : 'تعذر تحميل هذا السيرفر حاليًا';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = AppState.I;
    final joined = s.joined.contains(widget.server.id);
    final fav = s.favs.contains(widget.server.id);
    Widget head(String title, int count) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 14, 2, 8),
        child: Row(children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text('$count', style: TextStyle(fontSize: 12, color: p.mut))
        ]));
    return Scaffold(
        appBar: AppBar(actions: [
          IconButton(
              icon: Icon(fav ? Icons.star : Icons.star_border,
                  color: fav ? const Color(0xFFF5B301) : p.mut),
              onPressed: () => s.toggleFav(widget.server.id)),
          Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Center(
                  child: GoButton(joined ? 'Joined' : 'Join', ink: joined,
                      onTap: () async {
                try {
                  if (!joined) {
                    await Repo.joinServer(widget.server.id);
                    s.toggleJoin(widget.server.id);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تعذر الانضمام للسيرفر: $e')));
                  }
                }
              })))
        ]),
        body: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                children: [
                  Tile(
                      bg: p.ink,
                      fg: p.onInk,
                      child: Row(children: [
                        Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color: widget.server.color,
                                borderRadius: BorderRadius.circular(15)),
                            child: Text(widget.server.letter,
                                style: const TextStyle(
                                    color: inkC,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600))),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(widget.server.name,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600)),
                              if (widget.server.description.isNotEmpty)
                                Text(widget.server.description,
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: p.onInk.withOpacity(.7)))
                            ]))
                      ])),
                  if (_loading)
                    const Padding(
                        padding: EdgeInsets.all(36),
                        child: Center(child: CircularProgressIndicator())),
                  if (!_loading && _error != null)
                    Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(child: Text(_error!))),
                  if (!_loading && _error == null) ...[
                    head('Channels · walkie talkie', _channels.length),
                    if (_channels.isEmpty)
                      Text('No channels yet', style: TextStyle(color: p.mut)),
                    for (final c in _channels)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Tile(
                              radius: 18,
                              pad: const EdgeInsets.all(10),
                              onTap: () async {
                                try {
                                  await Repo.joinChannel(c.id);
                                  if (!context.mounted) return;
                                  await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => ChannelScreen(
                                              server: widget.server,
                                              channel: c)));
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'تعذر الانضمام للقناة: $e')));
                                  }
                                }
                              },
                              child: Row(children: [
                                Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                        color: widget.server.color,
                                        borderRadius:
                                            BorderRadius.circular(11)),
                                    child: const Icon(
                                        Icons.settings_input_antenna,
                                        size: 18,
                                        color: inkC)),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(c.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                      Text('${c.members} in channel',
                                          style: TextStyle(
                                              fontSize: 10, color: p.mut))
                                    ])),
                                const Icon(Icons.chevron_right)
                              ]))),
                    head('Voice rooms · open', _rooms.length),
                    if (_rooms.isEmpty)
                      Text('No open voice rooms',
                          style: TextStyle(color: p.mut)),
                    for (final r in _rooms)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Tile(
                              radius: 18,
                              pad: const EdgeInsets.all(10),
                              onTap: () async {
                                try {
                                  await Repo.joinVoiceRoom(r.id);
                                  if (!context.mounted) return;
                                  await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => VoiceRoomScreen(
                                              server: widget.server, room: r)));
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'تعذر الانضمام للغرفة: $e')));
                                  }
                                }
                              },
                              child: Row(children: [
                                Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                        color: lilac,
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(11))),
                                    child: const Icon(Icons.mic,
                                        size: 18, color: inkC)),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(r.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                      Text('${r.capacity} seats',
                                          style: TextStyle(
                                              fontSize: 10, color: p.mut))
                                    ])),
                                const GoButton('Join')
                              ])))
                  ]
                ])));
  }
}
