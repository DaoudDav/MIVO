import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/sample.dart';

final sb = Supabase.instance.client;

class Repo {
  static String get myId => sb.auth.currentUser!.id;

  static const authRedirectUrl = 'mivo://login-callback';

  static Future<bool> signInWithGoogle() => sb.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: authRedirectUrl,
        authScreenLaunchMode: LaunchMode.externalApplication,
      );

  static Future<void> sendEmailOtp(String email, {String? username}) =>
      sb.auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
        data: username == null || username.isEmpty
            ? null
            : {'username': username},
      );

  static Future<void> verifyEmailOtp(String email, String token) =>
      sb.auth.verifyOTP(email: email, token: token, type: OtpType.email);

  static Future<void> signIn(String email, String password) =>
      sb.auth.signInWithPassword(email: email, password: password);
  static Future<void> signUp(String email, String password, String username) =>
      sb.auth.signUp(
          email: email, password: password, data: {'username': username});
  static Future<void> signOut() => sb.auth.signOut();

  static Future<Map<String, dynamic>> myProfile() async => await sb
      .from('profiles')
      .select(
          'id,username,display_name,bio,avatar_url,language,theme,last_seen_at,avatar,skin,tee,bg,mic_skin')
      .eq('id', myId)
      .single();

  static Future<void> updateUsername(String name) => sb
      .from('profiles')
      .update({'username': name, 'display_name': name}).eq('id', myId);

  static Future<void> updateLanguage(String language) =>
      sb.from('profiles').update({'language': language}).eq('id', myId);

  static Future<void> saveWardrobe(
      {required int avatar,
      required int skin,
      required int tee,
      required int bg,
      required int mic}) async {
    await sb.from('profiles').update({
      'avatar': avatar,
      'skin': skin,
      'tee': tee,
      'bg': bg,
      'mic_skin': mic,
    }).eq('id', myId);
  }

  static Future<void> heartbeat() => sb
      .from('profiles')
      .update({'last_seen_at': DateTime.now().toUtc().toIso8601String()}).eq(
          'id', myId);

  static Future<List<Freq>> frequencies() async {
    try {
      final rows = await sb
          .from('mivo_frequencies')
          .select('id,code,name,native_name,flag_emoji')
          .eq('is_active', true)
          .order('sort_order')
          .limit(100);
      return [
        for (final row in rows) Freq.fromMap(Map<String, dynamic>.from(row))
      ];
    } catch (e, st) {
      debugPrint('Repo.frequencies failed: $e');
      debugPrintStack(stackTrace: st);
      rethrow;
    }
  }

  static Future<List<Server>> servers({String? frequencyId}) async {
    try {
      var query = sb.from('mivo_servers').select(
          'id,frequency_id,slug,name,description,visibility,is_active,created_at');
      if (frequencyId != null && frequencyId.isNotEmpty)
        query = query.eq('frequency_id', frequencyId);
      final rows = await query
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(100);
      final result = <Server>[];
      for (final raw in rows) {
        final row = Map<String, dynamic>.from(raw);
        final id = row['id'].toString();
        final counts = await Future.wait([
          sb
              .from('mivo_ptt_channels')
              .select('id')
              .eq('server_id', id)
              .eq('status', 'open')
              .limit(100),
          sb
              .from('voice_rooms')
              .select('id')
              .eq('server_id', id)
              .eq('status', 'open')
              .limit(100),
        ]);
        result.add(Server.fromMap(row,
            channels: (counts[0] as List).length,
            rooms: (counts[1] as List).length));
      }
      return result;
    } catch (e, st) {
      debugPrint('Repo.servers failed: $e');
      debugPrintStack(stackTrace: st);
      rethrow;
    }
  }

  static Future<List<Channel>> channels(String serverId) async {
    final rows = await sb
        .from('mivo_ptt_channels')
        .select('id,server_id,slug,name,description,status')
        .eq('server_id', serverId)
        .eq('status', 'open')
        .order('created_at')
        .limit(100);
    final result = <Channel>[];
    for (final raw in rows) {
      final row = Map<String, dynamic>.from(raw);
      final members = await sb
          .from('mivo_ptt_channel_members')
          .select('user_id')
          .eq('channel_id', row['id'].toString())
          .limit(500);
      result.add(Channel.fromMap(row, members: members.length));
    }
    return result;
  }

  static Future<List<VoiceRoomInfo>> voiceRooms(String serverId) async {
    final rows = await sb
        .from('voice_rooms')
        .select(
            'id,server_id,title,description,visibility,language,capacity,status')
        .eq('server_id', serverId)
        .eq('status', 'open')
        .order('created_at', ascending: false)
        .limit(100);
    return [
      for (final row in rows)
        VoiceRoomInfo.fromMap(Map<String, dynamic>.from(row))
    ];
  }

  static Future<List<VoiceRoomInfo>> publicVoiceRooms() async {
    final rows = await sb
        .from('voice_rooms')
        .select(
            'id,server_id,title,description,visibility,language,capacity,status')
        .eq('status', 'open')
        .order('created_at', ascending: false)
        .limit(100);
    return [
      for (final row in rows)
        VoiceRoomInfo.fromMap(Map<String, dynamic>.from(row))
    ];
  }

  static Future<List<Map<String, dynamic>>> contacts() async {
    final data = await sb
        .from('favorites')
        .select(
            'friend_id, profiles!favorites_friend_id_fkey(id,username,display_name,last_seen_at,avatar_url)')
        .eq('user_id', myId)
        .limit(200);
    return [for (final row in data) Map<String, dynamic>.from(row)];
  }

  static Future<void> addContact(String id) =>
      sb.from('favorites').upsert({'user_id': myId, 'friend_id': id});
  static Future<void> removeContact(String id) =>
      sb.from('favorites').delete().eq('user_id', myId).eq('friend_id', id);

  static Future<List<Map<String, dynamic>>> directMessages(
      String friendId) async {
    final result = await Future.wait([
      sb
          .from('direct_messages')
          .select('id,sender_id,recipient_id,body,created_at,read_at')
          .eq('sender_id', myId)
          .eq('recipient_id', friendId)
          .order('created_at', ascending: false)
          .limit(100),
      sb
          .from('direct_messages')
          .select('id,sender_id,recipient_id,body,created_at,read_at')
          .eq('sender_id', friendId)
          .eq('recipient_id', myId)
          .order('created_at', ascending: false)
          .limit(100),
    ]);
    final rows = [
      for (final row in result[0]) Map<String, dynamic>.from(row),
      for (final row in result[1]) Map<String, dynamic>.from(row),
    ];
    rows.sort((a, b) => DateTime.parse('${a['created_at']}')
        .compareTo(DateTime.parse('${b['created_at']}')));
    return rows;
  }

  static Future<void> sendDirectMessage(String friendId, String body) async {
    await sb.from('direct_messages').insert({
      'sender_id': myId,
      'recipient_id': friendId,
      'body': body.trim(),
    });
  }

  static Future<void> markDirectMessagesRead(String friendId) async {
    await sb
        .from('direct_messages')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('sender_id', friendId)
        .eq('recipient_id', myId)
        .isFilter('read_at', null);
  }

  static Future<Set<String>> blockedIds() async {
    final data = await sb
        .from('blocks')
        .select('blocked_id')
        .eq('user_id', myId)
        .limit(500);
    return {for (final r in data) r['blocked_id'] as String};
  }

  static Future<void> block(String id) =>
      sb.from('blocks').upsert({'user_id': myId, 'blocked_id': id});
  static Future<void> report(String reportedId, String reason) =>
      sb.from('reports').insert(
          {'reporter_id': myId, 'reported_id': reportedId, 'reason': reason});

  static Future<List<Map<String, dynamic>>> storeItems(
      {String? category}) async {
    var query = sb
        .from('avatar_items')
        .select('id,name,category,asset_key,price,active,is_plus_only')
        .eq('active', true);
    if (category != null && category.isNotEmpty)
      query = query.eq('category', category);
    final rows = await query.order('price').limit(200);
    return [for (final row in rows) Map<String, dynamic>.from(row)];
  }

  static Future<Set<String>> ownedStoreItems() async {
    final rows = await sb
        .from('user_avatar_items')
        .select('item_id')
        .eq('user_id', myId)
        .limit(500);
    return {for (final row in rows) row['item_id'].toString()};
  }

  static Future<Map<String, dynamic>?> wallet() async {
    final row = await sb
        .from('wallets')
        .select('balance,updated_at')
        .eq('user_id', myId)
        .maybeSingle();
    return row == null ? null : Map<String, dynamic>.from(row);
  }

  static Future<List<Map<String, dynamic>>> walletTransactions() async {
    final rows = await sb
        .from('wallet_transactions')
        .select('id,amount,reason,created_at')
        .eq('user_id', myId)
        .order('created_at', ascending: false)
        .limit(30);
    return [for (final row in rows) Map<String, dynamic>.from(row)];
  }

  static Future<void> purchaseStoreItem(String itemId) async {
    await sb.rpc('mivo_purchase_avatar_item', params: {'p_item_id': itemId});
  }

  static Future<Map<String, dynamic>> profileStats() async {
    final result = await sb.rpc('mivo_profile_stats', params: {'p_user': myId});
    return Map<String, dynamic>.from(result as Map);
  }

  static Future<List<Map<String, dynamic>>> avatarEquipment() async {
    final rows = await sb
        .from('avatar_equipment')
        .select('category,item_id')
        .eq('user_id', myId)
        .limit(20);
    return [for (final row in rows) Map<String, dynamic>.from(row)];
  }

  static Future<void> joinServer(String serverId) async {
    await sb.rpc('mivo_join_server', params: {'p_server_id': serverId});
  }

  static Future<void> joinChannel(String channelId) async {
    await sb.rpc('mivo_join_ptt_channel', params: {'p_channel_id': channelId});
  }

  static Future<void> joinVoiceRoom(String roomId) async {
    await sb.rpc('mivo_join_voice_room', params: {'p_room_id': roomId});
  }

  static Future<void> leaveVoiceRoom(String roomId) async {
    await sb.rpc('mivo_leave_voice_room', params: {'p_room_id': roomId});
  }

  static Future<VoiceRoomInfo> createVoiceRoom({
    required String title,
    String description = '',
    String visibility = 'public',
    String language = 'ar',
    int capacity = 20,
  }) async {
    final row = await sb.rpc('mivo_create_voice_room', params: {
      'p_title': title,
      'p_description': description,
      'p_visibility': visibility,
      'p_language': language,
      'p_capacity': capacity,
    });
    return VoiceRoomInfo.fromMap(Map<String, dynamic>.from(row as Map));
  }

  static Future<Map<String, dynamic>> liveKitToken(String room) async {
    final user = sb.auth.currentUser!;
    final name = (user.userMetadata?['display_name'] ??
            user.userMetadata?['username'] ??
            user.email ??
            user.id)
        .toString();
    final response = await sb.functions.invoke('livekit-token',
        body: {'room': room, 'identity': user.id, 'name': name});
    return Map<String, dynamic>.from(response.data as Map);
  }

  static bool isOnline(String? lastSeen) {
    if (lastSeen == null) return false;
    final t = DateTime.tryParse(lastSeen);
    return t != null &&
        DateTime.now().toUtc().difference(t.toUtc()).inSeconds < 120;
  }
}
