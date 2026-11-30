import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/sample.dart';
import '../services/repo.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../ui/avatar.dart';
import '../ui/widgets.dart';
import 'frequencies_sheet.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String _name = '';
  // اربطهم بأعمدة في الداتا بيز لما تحب
  static const _credits = 0, _hours = 0, _streak = 0;

  @override
  void initState() {
    super.initState();
    Repo.myProfile().then((m) {
      if (mounted) setState(() => _name = (m['username'] ?? '') as String);
    }).catchError((_) {});
  }

  String get _shortId => Repo.myId.replaceAll('-', '').substring(0, 6).toUpperCase();

  Future<void> _edit() async {
    final c = TextEditingController(text: _name);
    final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Edit name'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(d, c.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (v != null && v.length >= 3) {
      try {
        await Repo.updateUsername(v);
        if (mounted) setState(() => _name = v);
      } catch (_) {}
    }
  }

  Widget _grid(int cols, double aspect, List<Widget> kids, {double gap = 7}) => GridView.count(
        crossAxisCount: cols,
        childAspectRatio: aspect,
        mainAxisSpacing: gap,
        crossAxisSpacing: gap,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: kids,
      );

  Widget _head(String t) {
    final p = Pal.of(context);
    return Row(children: [
      Cap(t),
      const Spacer(),
      Icon(Icons.monetization_on_outlined, size: 12, color: p.mut),
      const SizedBox(width: 3),
      Text('Get more', style: TextStyle(fontSize: 10, color: p.mut)),
    ]);
  }

  Widget _caption(String t) =>
      Padding(padding: const EdgeInsets.only(top: 8), child: Center(child: Text(t, style: TextStyle(fontSize: 11, color: Pal.of(context).mut))));

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (ctx, _) {
        final s = AppState.I;
        final f = freqByCode(s.freq);
        final shown = _name.isEmpty ? '...' : _name;
        const voiceCols = [Color(0xFFFFB020), Color(0xFFFF5A3C), Color(0xFF7C5CFF), Color(0xFF1B1B1B), Color(0xFF2FBF71), Color(0xFFFF6B9A), Color(0xFF1E88E5), Colors.white];

        return SafeArea(
          bottom: false,
          child: ListView(padding: const EdgeInsets.all(12), children: [
            const Padding(padding: EdgeInsets.fromLTRB(3, 4, 3, 10), child: Text('You', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600))),

            // ---------- كارت الهوية ----------
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: 128,
                child: Stack(children: [
                  Positioned.fill(child: BgFill(index: s.bg)),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0x9E000000), Color(0x9E000000), Colors.transparent], stops: [0, 0.48, 1]),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('@$shown · ID $_shortId', style: const TextStyle(color: Colors.white70, fontSize: 10, fontFamily: 'monospace')),
                      Row(children: [
                        Flexible(child: Text(shown, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600))),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: lime, borderRadius: BorderRadius.circular(20)),
                          child: const Text('HOST', style: TextStyle(color: inkC, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: const Color(0x73000000), borderRadius: BorderRadius.circular(20)),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.monetization_on, size: 14, color: lime),
                          SizedBox(width: 5),
                          Text('$_credits credits', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ]),
                      ),
                    ]),
                  ),
                  Positioned(right: 10, bottom: 0, child: Bust(avatar: s.avatar, skin: s.skin, tee: s.tee, width: 88)),
                ]),
              ),
            ),
            const SizedBox(height: 8),

            // ---------- إحصائيات ----------
            Row(children: [
              Expanded(
                child: Tile(bg: lime, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Cap('On air this week'),
                  const SizedBox(height: 4),
                  const Text('${_hours}h', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 22,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      for (final h in [30, 55, 20, 80, 45, 65, 100])
                        Expanded(child: Container(margin: const EdgeInsets.only(right: 3), height: 22 * h / 100, decoration: BoxDecoration(color: inkC, borderRadius: BorderRadius.circular(3)))),
                    ]),
                  ),
                ])),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Tile(bg: lilac, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Cap('Streak'),
                  const SizedBox(height: 4),
                  const Text('$_streak days', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  Row(children: [
                    for (var i = 0; i < 7; i++)
                      Container(width: 11, height: 11, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(shape: BoxShape.circle, color: i < _streak ? inkC : inkC.withOpacity(0.2))),
                  ]),
                ])),
              ),
            ]),
            const SizedBox(height: 8),

            // ---------- الأفاتار ----------
            Tile(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _head('Avatar'),
              const SizedBox(height: 9),
              _grid(4, 1, [
                for (var i = 0; i < 8; i++)
                  PickCell(
                    bg: kTile[i], selected: i == s.avatar, locked: kLockAvatar.contains(i), onTap: () => s.setWardrobe(avatar: i),
                    builder: (w) => Padding(padding: const EdgeInsets.only(top: 4), child: Bust(avatar: i, skin: s.skin, tee: s.tee, width: w * 0.8)),
                  ),
              ]),
              _caption('${kAvatarNames[s.avatar]} · ${kSkinNames[s.skin]} skin · ${kTeeNames[s.tee]}'),
            ])),
            const SizedBox(height: 8),

            // ---------- سكن الشخصية ----------
            Tile(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _head('Avatar skin'),
              const SizedBox(height: 9),
              _grid(3, 1.25, [
                for (var i = 0; i < 6; i++)
                  PickCell(
                    bg: kTile[s.avatar], selected: i == s.skin, locked: kLockSkin.contains(i), onTap: () => s.setWardrobe(skin: i),
                    builder: (w) => Padding(padding: const EdgeInsets.only(top: 3), child: Bust(avatar: s.avatar, skin: i, tee: s.tee, width: w * 0.62)),
                  ),
              ]),
            ])),
            const SizedBox(height: 8),

            // ---------- التيشيرتات ----------
            Tile(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _head('T-shirts'),
              const SizedBox(height: 9),
              _grid(4, 1, [
                for (var i = 0; i < 8; i++)
                  PickCell(
                    bg: creamC, selected: i == s.tee, locked: kLockTee.contains(i), onTap: () => s.setWardrobe(tee: i), align: Alignment.center,
                    builder: (w) => TeeIcon(tee: i, width: w * 0.8),
                  ),
              ]),
              _caption(kTeeNames[s.tee] + (s.tee == 5 ? ' · free' : '')),
            ])),
            const SizedBox(height: 8),

            // ---------- الخلفيات ----------
            Tile(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _head('Background'),
              const SizedBox(height: 9),
              _grid(3, 1.05, [
                for (var i = 0; i < 6; i++)
                  GestureDetector(
                    onTap: kLockBg.contains(i) ? null : () => s.setWardrobe(bg: i),
                    child: Column(children: [
                      Expanded(
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: i == s.bg ? Border.all(color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : inkC, width: 2.5) : null,
                          ),
                          child: Opacity(
                            opacity: kLockBg.contains(i) ? 0.6 : 1,
                            child: Stack(fit: StackFit.expand, children: [
                              BgFill(index: i),
                              if (kLockBg.contains(i)) const Positioned(right: 5, bottom: 4, child: Icon(Icons.lock, size: 13, color: Colors.white)),
                            ]),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(kBgNames[i], style: const TextStyle(fontSize: 10)),
                    ]),
                  ),
              ], gap: 8),
            ])),
            const SizedBox(height: 8),

            // ---------- سكن الميكروفون ----------
            Tile(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _head('Mic skin'),
              const SizedBox(height: 9),
              _grid(4, 0.95, [
                for (var i = 0; i < 4; i++)
                  GestureDetector(
                    onTap: kLockMic.contains(i) ? null : () => s.setWardrobe(mic: i),
                    child: Opacity(
                      opacity: kLockMic.contains(i) ? 0.55 : 1,
                      child: Container(
                        decoration: BoxDecoration(color: i == s.mic ? inkC : creamC, borderRadius: BorderRadius.circular(15)),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon([Icons.mic, Icons.settings_voice, Icons.bolt, Icons.workspace_premium][i], size: 24, color: i == s.mic ? lime : inkC),
                          const SizedBox(height: 2),
                          Text(kMicNames[i], style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: i == s.mic ? lime : inkC)),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ])),
            const SizedBox(height: 8),

            // ---------- لون الصوت + اختبار المايك ----------
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Tile(bg: sky, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Cap('Voice color'),
                  const SizedBox(height: 8),
                  _grid(4, 1, [
                    for (var i = 0; i < 8; i++)
                      GestureDetector(
                        onTap: () => s.setVoiceColor(i),
                        child: Container(decoration: BoxDecoration(shape: BoxShape.circle, color: voiceCols[i], border: i == s.voiceColor ? Border.all(color: inkC, width: 2.5) : null)),
                      ),
                  ], gap: 6),
                ])),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Tile(bg: p.acc, fg: Colors.white, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Cap('Mic check', color: Colors.white),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: inkC, borderRadius: BorderRadius.circular(16)),
                    child: const Text('Test mic', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    for (var i = 0; i < 8; i++)
                      Expanded(child: Container(height: 11, margin: const EdgeInsets.only(right: 2), decoration: BoxDecoration(color: Colors.white.withOpacity(i < 5 ? 1 : 0.35), borderRadius: BorderRadius.circular(2)))),
                  ]),
                ])),
              ),
            ]),
            const SizedBox(height: 8),

            // ---------- إعدادات سريعة ----------
            _grid(3, 1.05, [
              _quick('Alerts', Icons.notifications, 'alerts'),
              _quick('Talk beep', Icons.volume_up, 'beep'),
              _quick('Noise cut', Icons.graphic_eq, 'noise'),
              _quick('Invites', Icons.mail, 'invites'),
              _quick('Tap to talk', Icons.touch_app, 'tap'),
              _quick('Quiet mode', Icons.dark_mode, 'quiet'),
            ], gap: 8),
            const SizedBox(height: 8),

            // ---------- الحساب ----------
            Tile(
              pad: EdgeInsets.zero,
              child: Column(children: [
                _row('Display name', shown, onTap: _edit),
                _div(),
                _row('Frequency', '${f.flag} ${f.name}', onTap: () => showFrequencies(context)),
                _div(),
                _row('Dark mode', '', trailing: Switch(value: s.dark, activeColor: p.acc, onChanged: s.setDark)),
                _div(),
                _row('Invite code', 'HOT-$_shortId', valueColor: p.acc, onTap: () {
                  Clipboard.setData(ClipboardData(text: 'HOT-$_shortId'));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invite code copied')));
                }),
                _div(),
                _row('Log out', '', danger: true, onTap: Repo.signOut),
              ]),
            ),
            const SizedBox(height: 12),
          ]),
        );
      },
    );
  }

  Widget _div() => Divider(height: 1, color: Pal.of(context).row);

  Widget _row(String t, String v, {VoidCallback? onTap, bool danger = false, Color? valueColor, Widget? trailing}) {
    final p = Pal.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(children: [
          Expanded(child: Text(t, style: TextStyle(fontSize: 13, color: danger ? p.acc : p.tx))),
          if (trailing != null) trailing else if (v.isNotEmpty) Text(v, style: TextStyle(fontSize: 12, color: valueColor ?? p.mut)),
        ]),
      ),
    );
  }

  Widget _quick(String label, IconData icon, String key) {
    final p = Pal.of(context);
    final on = AppState.I.flag(key);
    final fg = on ? p.onInk : p.tx;
    return GestureDetector(
      onTap: () => AppState.I.setFlag(key, !on),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(color: on ? p.ink : p.card, borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 22, color: on ? lime : p.tx),
          const Spacer(),
          Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
          Text(on ? 'On' : 'Off', style: TextStyle(color: fg.withOpacity(0.6), fontSize: 10)),
        ]),
      ),
    );
  }
}
