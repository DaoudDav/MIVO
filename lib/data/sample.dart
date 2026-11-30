import 'package:flutter/material.dart';

/// بيانات تجريبية لمرحلة التصميم (مفيش باك إند للترددات والسيرفرات لسه)
class Freq {
  final String code, flag, name, online;
  final int servers;
  const Freq(this.code, this.flag, this.name, this.online, this.servers);
}

const freqs = [
  Freq('ar', '🇸🇦', 'Arabic', '48.2k', 126),
  Freq('en', '🇬🇧', 'English', '112k', 480),
  Freq('fr', '🇫🇷', 'French', '21.4k', 88),
  Freq('es', '🇪🇸', 'Spanish', '36.7k', 150),
  Freq('de', '🇩🇪', 'German', '14.9k', 64),
  Freq('tr', '🇹🇷', 'Turkish', '18.1k', 72),
  Freq('it', '🇮🇹', 'Italian', '12.3k', 51),
  Freq('ja', '🇯🇵', 'Japanese', '27.8k', 97),
  Freq('pt', '🇵🇹', 'Portuguese', '19.5k', 69),
];

Freq freqByCode(String c) => freqs.firstWhere((f) => f.code == c, orElse: () => freqs.first);

class Server {
  final String id, freq, name, online;
  final Color color;
  final int channels, rooms;
  const Server(this.id, this.freq, this.name, this.online, this.color, this.channels, this.rooms);
  String get letter => name.substring(0, 1);
}

class Channel {
  final String id, name;
  final int members;
  const Channel(this.id, this.name, this.members);
}

class VoiceRoomInfo {
  final String id, name;
  final int speaking, listening;
  const VoiceRoomInfo(this.id, this.name, this.speaking, this.listening);
}

const _names = <String, List<String>>{
  'ar': ['Cairo Nights', 'Gaming MENA', 'Study Together', 'Football Arabia', 'Calm Corner'],
  'en': ['Night Owls', 'Indie Gamers', 'Language Exchange', 'Premier Talk', 'Music Lab'],
  'fr': ['Café de Paris', 'Gamers FR', 'Études ensemble', 'Football FR', 'Musique'],
  'es': ['Noches de Madrid', 'Gamers ES', 'Estudio Juntos', 'Fútbol Latino', 'Música'],
  'de': ['Nachtschicht', 'Gamer DE', 'Lernrunde', 'Bundesliga Talk', 'Musikraum'],
  'tr': ['İstanbul Geceleri', 'Oyuncular TR', 'Birlikte Ders', 'Futbol TR', 'Müzik'],
  'it': ['Notti Romane', 'Gamer IT', 'Studiamo Insieme', 'Calcio IT', 'Musica'],
  'ja': ['Tokyo Night', 'ゲーマーJP', '一緒に勉強', 'サッカーJP', '音楽'],
  'pt': ['Noites de Lisboa', 'Gamers PT', 'Estudo Juntos', 'Futebol PT', 'Música'],
};
const _online = ['2.4k', '1.1k', '860', '3.0k', '1.7k'];
const _cols = [Color(0xFFFFB020), Color(0xFFA8D8FF), Color(0xFFCDB8FF), Color(0xFFD7F25C), Color(0xFFFF7A59)];

List<Server> serversFor(String f) {
  final names = _names[f] ?? _names['en']!;
  return [
    for (var i = 0; i < names.length; i++)
      Server('$f-$i', f, names[i], _online[i], _cols[i], 4 + (i * 2) % 6, 2 + (i * 3) % 5),
  ];
}

const _chNames = ['General talk', 'Music requests', 'Late shift', 'Help desk', 'Quick chat', 'Announcements', 'Meetups', 'Off topic', 'Support'];
const _chMembers = [128, 54, 31, 22, 87, 9, 43, 65, 18];

List<Channel> channelsFor(Server s) =>
    [for (var i = 0; i < s.channels; i++) Channel('${s.id}-c$i', _chNames[i % _chNames.length], _chMembers[i % _chMembers.length])];

const _vrNames = ['Late night chat', 'Poetry corner', 'Open mic', 'Study hall', 'Chill zone', 'Debate club'];

List<VoiceRoomInfo> voiceRoomsFor(Server s) => [
      for (var i = 0; i < s.rooms; i++)
        VoiceRoomInfo('${s.id}-v$i', _vrNames[i % _vrNames.length], 2 + (i * 2) % 5, 18 + (i * 11) % 40),
    ];
