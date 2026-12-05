import 'dart:async';
import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../services/repo.dart';
import '../services/voice.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../ui/robot_asset.dart';
import '../ui/widgets.dart';

/// غرفة صوتية مفتوحة: كل واحد يفتح/يقفل المايك بتاعه
class VoiceRoomScreen extends StatefulWidget {
  final Server server;
  final VoiceRoomInfo room;
  const VoiceRoomScreen({super.key, required this.server, required this.room});
  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  late final VoiceSession vs = VoiceSession(widget.room.id);
  List<Map<String, dynamic>> _equipment = [];
  static const _bgs = [lime, sky, lilac, Color(0xFFFFB020)];

  @override
  void initState() {
    super.initState();
    vs.join();
    Repo.avatarEquipment().then((value) {
      if (mounted) setState(() => _equipment = value);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    unawaited(vs.leave());
    unawaited(Repo.leaveVoiceRoom(widget.room.id).catchError((_) {}));
    vs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([vs, AppState.I]),
      builder: (ctx, _) {
        final s = AppState.I;
        final tiles = <Widget>[
          PeerTile(
              name: 'You',
              avatar: s.avatar,
              skin: s.skin,
              tee: s.tee,
              speaking: vs.micOn,
              muted: !vs.micOn,
              avatarPreview: RobotAssetPreview(equipment: _equipment, size: 52),
              bg: _bgs[0],
              avatarSize: 52,
              sub: vs.micOn ? 'Speaking' : 'Mic off'),
          for (var i = 0; i < vs.peers.length; i++)
            PeerTile(
              name: vs.peers[i].name,
              avatar: vs.peers[i].avatar,
              skin: vs.peers[i].skin,
              tee: vs.peers[i].tee,
              speaking: vs.peers[i].speaking,
              muted: vs.muted.contains(vs.peers[i].id),
              bg: _bgs[(i + 1) % _bgs.length],
              avatarSize: 52,
              sub: vs.peers[i].speaking ? 'Speaking' : 'Listening',
              onMenu: (a) => peerAction(ctx, vs, vs.peers[i], a),
            ),
        ];
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
                icon: const Icon(Icons.keyboard_arrow_down),
                onPressed: () => Navigator.pop(context)),
            title:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.room.name,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              Text('Open room · ${vs.peers.length + 1} here',
                  style: TextStyle(fontSize: 11, color: p.mut)),
            ]),
          ),
          body: Column(children: [
            if (vs.connecting) const LinearProgressIndicator(minHeight: 2),
            if (vs.error != null)
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(vs.error!,
                      style: const TextStyle(color: Color(0xFFE5484D)))),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.0,
                padding: const EdgeInsets.all(12),
                children: tiles,
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Row(children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => vs.setMic(!vs.micOn),
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                            color: vs.micOn ? p.acc : p.ink,
                            borderRadius: BorderRadius.circular(18)),
                        child: Icon(vs.micOn ? Icons.mic : Icons.mic_off,
                            color: vs.micOn ? Colors.white : lime),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                          color: p.card,
                          borderRadius: BorderRadius.circular(18)),
                      child: Icon(Icons.back_hand_outlined, color: p.tx),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 54,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: p.acc,
                            borderRadius: BorderRadius.circular(18)),
                        child: const Text('Leave',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        );
      },
    );
  }
}
