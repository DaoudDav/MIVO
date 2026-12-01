import 'package:flutter/material.dart';

class Freq {
  final String id, code, flag, name;
  const Freq(
      {required this.id,
      required this.code,
      required this.flag,
      required this.name});

  factory Freq.fromMap(Map<String, dynamic> row) => Freq(
        id: row['id']?.toString() ?? row['code']?.toString() ?? '',
        code: row['code']?.toString() ?? '',
        flag: row['flag_emoji']?.toString() ?? '•',
        name:
            (row['native_name'] ?? row['name'] ?? row['code'] ?? '').toString(),
      );
}

class Server {
  final String id, freq, name, description;
  final Color color;
  final int channels, rooms, online;
  const Server(
      {required this.id,
      required this.freq,
      required this.name,
      this.description = '',
      this.color = const Color(0xFFD7F25C),
      this.channels = 0,
      this.rooms = 0,
      this.online = 0});

  factory Server.fromMap(Map<String, dynamic> row,
          {int channels = 0, int rooms = 0, int online = 0}) =>
      Server(
        id: row['id'].toString(),
        freq: (row['frequency_id'] ?? '').toString(),
        name: (row['name'] ?? row['slug'] ?? 'Server').toString(),
        description: (row['description'] ?? '').toString(),
        channels: channels,
        rooms: rooms,
        online: online,
        color: _colorFor(row['id'].toString()),
      );

  String get letter => name.isEmpty ? '?' : name.characters.first.toUpperCase();
}

class Channel {
  final String id, name, description, status;
  final int members;
  const Channel(
      {required this.id,
      required this.name,
      this.description = '',
      this.status = '',
      this.members = 0});

  factory Channel.fromMap(Map<String, dynamic> row, {int members = 0}) =>
      Channel(
        id: row['id'].toString(),
        name: (row['name'] ?? row['slug'] ?? 'Channel').toString(),
        description: (row['description'] ?? '').toString(),
        status: (row['status'] ?? '').toString(),
        members: members,
      );
}

class VoiceRoomInfo {
  final String id, name, description, status;
  final String? serverId;
  final int capacity, speaking, listening;
  const VoiceRoomInfo(
      {required this.id,
      required this.name,
      this.serverId,
      this.description = '',
      this.status = '',
      this.capacity = 0,
      this.speaking = 0,
      this.listening = 0});

  factory VoiceRoomInfo.fromMap(Map<String, dynamic> row) => VoiceRoomInfo(
        id: row['id'].toString(),
        name: (row['title'] ?? 'Voice room').toString(),
        serverId: row['server_id']?.toString(),
        description: (row['description'] ?? '').toString(),
        status: (row['status'] ?? '').toString(),
        capacity: (row['capacity'] as num?)?.toInt() ?? 0,
      );
}

Color _colorFor(String value) {
  const colors = [
    Color(0xFFD7F25C),
    Color(0xFFA8D8FF),
    Color(0xFFCDB8FF),
    Color(0xFFFFB020),
    Color(0xFFFF7A59)
  ];
  return colors[value.hashCode.abs() % colors.length];
}
