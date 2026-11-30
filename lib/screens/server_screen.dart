import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../ui/widgets.dart';
import 'channel_screen.dart';
import 'voice_room_screen.dart';

class ServerScreen extends StatelessWidget {
  final Server server;
  const ServerScreen({super.key, required this.server});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final f = freqByCode(server.freq);
    final channels = channelsFor(server);
    final rooms = voiceRoomsFor(server);
    Widget head(String t, int n) => Padding(
          padding: const EdgeInsets.fromLTRB(2, 14, 2, 8),
          child: Row(children: [
            Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('$n', style: TextStyle(fontSize: 12, color: p.mut)),
          ]),
        );
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (ctx, _) {
        final s = AppState.I;
        final joined = s.joined.contains(server.id);
        final fav = s.favs.contains(server.id);
        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? const Color(0xFFF5B301) : p.mut),
                onPressed: () => s.toggleFav(server.id),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(child: GoButton(joined ? 'Joined' : 'Join', ink: joined, onTap: () => s.toggleJoin(server.id))),
              ),
            ],
          ),
          body: ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 24), children: [
            Tile(
              bg: p.ink,
              fg: p.onInk,
              child: Row(children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: server.color, borderRadius: BorderRadius.circular(15)),
                  child: Text(server.letter, style: const TextStyle(color: inkC, fontSize: 20, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(server.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    Text('${server.online} online · ${f.flag} ${f.name} frequency', style: TextStyle(fontSize: 11, color: p.onInk.withOpacity(0.7))),
                  ]),
                ),
              ]),
            ),
            head('Channels · walkie talkie', channels.length),
            for (final c in channels)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Tile(
                  radius: 18,
                  pad: const EdgeInsets.all(10),
                  onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => ChannelScreen(server: server, channel: c))),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: server.color, borderRadius: BorderRadius.circular(11)),
                      child: const Icon(Icons.settings_input_antenna, size: 18, color: inkC),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${c.members} in channel', style: TextStyle(fontSize: 10, color: p.mut)),
                      ]),
                    ),
                    LevelBars(active: true, color: p.acc, bars: 3, height: 14),
                  ]),
                ),
              ),
            head('Voice rooms · open', rooms.length),
            for (final r in rooms)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Tile(
                  radius: 18,
                  pad: const EdgeInsets.all(10),
                  onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => VoiceRoomScreen(server: server, room: r))),
                  child: Row(children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: lilac, borderRadius: BorderRadius.circular(11)),
                      child: const Icon(Icons.mic, size: 18, color: inkC),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${r.speaking} speaking · ${r.listening} listening', style: TextStyle(fontSize: 10, color: p.mut)),
                      ]),
                    ),
                    const GoButton('Join'),
                  ]),
                ),
              ),
          ]),
        );
      },
    );
  }
}
