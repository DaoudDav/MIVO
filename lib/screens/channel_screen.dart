import 'dart:async';
import 'package:flutter/material.dart';
import '../data/sample.dart';
import '../services/repo.dart';
import '../services/voice.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../ui/robot_asset.dart';
import '../ui/widgets.dart';

/// قناة Walkie-Talkie: اضغط على الميكروفون واستمر عشان تتكلم
class ChannelScreen extends StatefulWidget {
  final Server server;
  final Channel channel;
  const ChannelScreen({super.key, required this.server, required this.channel});
  @override
  State<ChannelScreen> createState() => _ChannelScreenState();
}

class _ChannelScreenState extends State<ChannelScreen> {
  late final VoiceSession vs = VoiceSession(widget.channel.id);
  List<Map<String, dynamic>> _equipment = [];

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
        return Scaffold(
          appBar: AppBar(
            title:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.channel.name,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              Text('${widget.server.name} · ${vs.peers.length + 1} here',
                  style: TextStyle(fontSize: 11, color: p.mut)),
            ]),
            actions: [
              if (vs.micOn)
                const Padding(
                    padding: EdgeInsets.only(right: 14),
                    child: Center(child: OnAirBadge()))
            ],
          ),
          body: Column(children: [
            if (vs.connecting) const LinearProgressIndicator(minHeight: 2),
            if (vs.error != null)
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(vs.error!,
                      style: const TextStyle(color: Color(0xFFE5484D)))),
            SizedBox(
              height: 128,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  SizedBox(
                      width: 84,
                      child: PeerTile(
                          name: 'You',
                          avatar: s.avatar,
                          skin: s.skin,
                          tee: s.tee,
                          avatarPreview: RobotAssetPreview(
                              equipment: _equipment, size: 44),
                          speaking: vs.micOn,
                          avatarSize: 44)),
                  for (final peer in vs.peers)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: SizedBox(
                        width: 84,
                        child: PeerTile(
                          name: peer.name,
                          avatar: peer.avatar,
                          skin: peer.skin,
                          tee: peer.tee,
                          speaking: peer.speaking,
                          muted: vs.muted.contains(peer.id),
                          avatarSize: 44,
                          onMenu: (a) => peerAction(ctx, vs, peer, a),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Spacer(),
            MicButton(
              talking: vs.micOn,
              color: AppState.micColors[s.mic.clamp(0, 3)],
              onDown: () => vs.setMic(true),
              onUp: () => vs.setMic(false),
            ),
            const SizedBox(height: 6),
            Text(vs.micOn ? 'Release to stop' : 'Hold the mic to talk',
                style: TextStyle(
                    color: vs.micOn ? p.acc : p.mut,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 28),
          ]),
        );
      },
    );
  }
}
