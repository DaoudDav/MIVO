import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/repo.dart';

/// حالة التطبيق: التردد المختار، السيرفرات المنضم لها والمفضلة، الخزانة، الإعدادات
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState I = AppState._();

  late SharedPreferences _p;

  int avatar = 0, skin = 0, tee = 5, bg = 0, mic = 0, voiceColor = 0;
  String freq = 'ar';
  Set<String> joined = {}, favs = {};
  bool dark = false;

  static const _flagDefaults = {
    'alerts': true,
    'beep': false,
    'noise': true,
    'invites': true,
    'tap': false,
    'quiet': false
  };
  final Map<String, bool> _flags = {};

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    avatar = _p.getInt('avatar') ?? 0;
    skin = _p.getInt('skin') ?? 0;
    tee = _p.getInt('tee') ?? 5; // تيشيرت علم مصر افتراضي
    bg = _p.getInt('bg') ?? 0;
    mic = _p.getInt('mic') ?? 0;
    voiceColor = _p.getInt('voice') ?? 0;
    freq = _p.getString('freq') ?? 'ar';
    joined = (_p.getStringList('joined') ?? []).toSet();
    favs = (_p.getStringList('favs') ?? []).toSet();
    dark = _p.getBool('dark') ?? false;
    for (final k in _flagDefaults.keys) {
      _flags[k] = _p.getBool('flag_$k') ?? _flagDefaults[k]!;
    }
  }

  bool flag(String k) => _flags[k] ?? _flagDefaults[k] ?? false;

  void setFlag(String k, bool v) {
    _flags[k] = v;
    _p.setBool('flag_$k', v);
    notifyListeners();
  }

  void setDark(bool v) {
    dark = v;
    _p.setBool('dark', v);
    notifyListeners();
  }

  void setFreq(String f) {
    freq = f;
    _p.setString('freq', f); // بيفتكر التردد المختار
    notifyListeners();
  }

  void toggleJoin(String id) {
    joined.contains(id) ? joined.remove(id) : joined.add(id);
    _p.setStringList('joined', joined.toList());
    notifyListeners();
  }

  void toggleFav(String id) {
    favs.contains(id) ? favs.remove(id) : favs.add(id);
    _p.setStringList('favs', favs.toList());
    notifyListeners();
  }

  void setVoiceColor(int i) {
    voiceColor = i;
    _p.setInt('voice', i);
    notifyListeners();
  }

  void setWardrobe({int? avatar, int? skin, int? tee, int? bg, int? mic}) {
    this.avatar = avatar ?? this.avatar;
    this.skin = skin ?? this.skin;
    this.tee = tee ?? this.tee;
    this.bg = bg ?? this.bg;
    this.mic = mic ?? this.mic;
    _p.setInt('avatar', this.avatar);
    _p.setInt('skin', this.skin);
    _p.setInt('tee', this.tee);
    _p.setInt('bg', this.bg);
    _p.setInt('mic', this.mic);
    notifyListeners();
    unawaited(Repo.saveWardrobe(
            avatar: this.avatar,
            skin: this.skin,
            tee: this.tee,
            bg: this.bg,
            mic: this.mic)
        .catchError((_) {}));
  }

  /// لون جسم الميكروفون حسب السكن
  static const micColors = [
    Color(0xFFFF5A3C),
    Color(0xFFC9A14A),
    Color(0xFF4DD0E1),
    Color(0xFFF5B301)
  ];
}
