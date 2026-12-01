import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';
import 'repo.dart';

class Peer {
  final String id, name;
  final bool speaking;
  final int avatar, skin, tee;
  Peer(this.id, this.name, this.speaking, this.avatar, this.skin, this.tee);
}

/// جلسة صوت (قناة PTT أو غرفة صوتية) فوق LiveKit
class VoiceSession extends ChangeNotifier {
  VoiceSession(this.roomName);
  final String roomName;
  final Room room = Room();

  bool connecting = true, micOn = false;
  String? error;
  final Set<String> muted = {}, blocked = {};
  List<Peer> peers = [];
  bool _closed = false;

  Future<void> join() async {
    try {
      if (!(await Permission.microphone.request()).isGranted)
        throw 'Microphone permission is required';
      blocked.addAll(await Repo.blockedIds());
      final t = await Repo.liveKitToken(roomName);
      room.addListener(_refresh);
      await room.connect(t['url'] as String, t['token'] as String);
      await room.localParticipant
          ?.setMicrophoneEnabled(false); // PTT: يبدأ مكتوم
      connecting = false;
      _refresh();
    } catch (e) {
      error = '$e';
      connecting = false;
      _notify();
    }
  }

  void _refresh() {
    final list = <Peer>[];
    for (final p in room.remoteParticipants.values) {
      if (blocked.contains(p.identity)) continue;
      var m = <String, dynamic>{};
      try {
        final raw = p.metadata ?? '';
        if (raw.isNotEmpty) m = jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {}
      int n(String k) => (m[k] as num?)?.toInt() ?? 0;
      list.add(Peer(p.identity, p.name.isEmpty ? 'user' : p.name, p.isSpeaking,
          n('avatar'), n('skin'), n('tee')));
      _applySilence(p);
    }
    peers = list;
    _notify();
  }

  void _applySilence(RemoteParticipant p) {
    final silence = muted.contains(p.identity) || blocked.contains(p.identity);
    for (final pub in p.audioTrackPublications) {
      if (silence && pub.subscribed) {
        pub.unsubscribe();
      } else if (!silence && !pub.subscribed) {
        pub.subscribe();
      }
    }
  }

  Future<void> setMic(bool on) async {
    if (connecting || error != null || micOn == on) return;
    micOn = on;
    _notify();
    await room.localParticipant?.setMicrophoneEnabled(on);
  }

  void toggleMute(String id) {
    muted.contains(id) ? muted.remove(id) : muted.add(id);
    _refresh();
  }

  Future<void> blockUser(String id) async {
    await Repo.block(id);
    blocked.add(id);
    _refresh();
  }

  Future<void> addContact(String id) => Repo.addContact(id);
  Future<void> report(String id, String reason) => Repo.report(id, reason);

  void _notify() {
    if (!_closed) notifyListeners();
  }

  Future<void> leave() async {
    _closed = true;
    room.removeListener(_refresh);
    await room.disconnect();
    await room.dispose();
  }
}
