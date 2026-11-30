import 'package:supabase_flutter/supabase_flutter.dart';

final sb = Supabase.instance.client;

class Repo {
  static String get myId => sb.auth.currentUser!.id;

  static Future<void> signIn(String email, String password) =>
      sb.auth.signInWithPassword(email: email, password: password);

  static Future<void> signUp(String email, String password, String username) =>
      sb.auth.signUp(email: email, password: password, data: {'username': username});

  static Future<void> signOut() => sb.auth.signOut();

  static Future<Map<String, dynamic>> myProfile() async =>
      await sb.from('profiles').select().eq('id', myId).single();

  static Future<void> updateUsername(String n) => sb.from('profiles').update({'username': n}).eq('id', myId);

  static Future<void> saveWardrobe({required int avatar, required int skin, required int tee, required int bg, required int mic}) =>
      sb.from('profiles').update({'avatar': avatar, 'skin': skin, 'tee': tee, 'bg': bg, 'mic_skin': mic}).eq('id', myId);

  static Future<void> heartbeat() =>
      sb.from('profiles').update({'last_seen': DateTime.now().toUtc().toIso8601String()}).eq('id', myId);

  static Future<List<Map<String, dynamic>>> contacts() async {
    final data = await sb
        .from('favorites')
        .select('friend_id, profiles!favorites_friend_id_fkey(username, last_seen, avatar, skin, tee)')
        .eq('user_id', myId);
    return List<Map<String, dynamic>>.from(data);
  }

  static Future<void> addContact(String id) => sb.from('favorites').upsert({'user_id': myId, 'friend_id': id});
  static Future<void> removeContact(String id) => sb.from('favorites').delete().eq('user_id', myId).eq('friend_id', id);

  static Future<Set<String>> blockedIds() async {
    final data = await sb.from('blocks').select('blocked_id').eq('user_id', myId);
    return {for (final r in data) r['blocked_id'] as String};
  }

  static Future<void> block(String id) => sb.from('blocks').upsert({'user_id': myId, 'blocked_id': id});

  static Future<void> report(String reportedId, String reason) =>
      sb.from('reports').insert({'reporter_id': myId, 'reported_id': reportedId, 'reason': reason});

  static Future<Map<String, dynamic>> liveKitToken(String room) async {
    final r = await sb.functions.invoke('livekit-token', body: {'room': room});
    return Map<String, dynamic>.from(r.data as Map);
  }

  static bool isOnline(String? lastSeen) {
    if (lastSeen == null) return false;
    final t = DateTime.tryParse(lastSeen);
    return t != null && DateTime.now().toUtc().difference(t.toUtc()).inSeconds < 120;
  }
}
