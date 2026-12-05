import 'package:flutter/material.dart';
import '../services/repo.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../ui/avatar.dart';
import '../ui/widgets.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  Map<String, dynamic>? _profile, _wallet, _stats;
  List<Map<String, dynamic>> _equipment = [];
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await Repo.myProfile();
      final wallet = await Repo.wallet();
      final equipment = await Repo.avatarEquipment();
      Map<String, dynamic> stats = {};
      try {
        stats = await Repo.profileStats();
      } catch (_) {}
      if (mounted)
        setState(() {
          _profile = profile;
          _wallet = wallet;
          _stats = stats;
          _equipment = equipment;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _name =>
      (_profile?['display_name'] ?? _profile?['username'] ?? 'MIVO user')
          .toString();

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final s = AppState.I;
    return SafeArea(
        bottom: false,
        child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(padding: const EdgeInsets.all(12), children: [
              Row(children: [
                Expanded(
                    child: Text('الملف الشخصي',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: p.ink))),
                IconButton(
                    onPressed: _load, icon: Icon(Icons.refresh, color: p.ink))
              ]),
              const SizedBox(height: 8),
              Tile(
                  bg: p.ink,
                  fg: p.onInk,
                  child: Row(children: [
                    Container(
                        width: 78,
                        height: 78,
                        padding: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                            color: kTile[s.avatar.clamp(0, 7)],
                            shape: BoxShape.circle),
                        child: Bust(
                            avatar: s.avatar,
                            skin: s.skin,
                            tee: s.tee,
                            width: 68)),
                    const SizedBox(width: 13),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Row(children: [
                            Flexible(
                                child: Text(_loading ? '...' : _name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800))),
                            const SizedBox(width: 6),
                            Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                    color: lime,
                                    borderRadius: BorderRadius.circular(10)),
                                child: const Text('نشط',
                                    style: TextStyle(
                                        color: inkC,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700)))
                          ]),
                          const SizedBox(height: 5),
                          Text(
                              (_profile?['bio'] ?? 'صوتك، مساحتك، مجتمعك')
                                  .toString(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: p.onInk.withOpacity(.72),
                                  fontSize: 12)),
                          const SizedBox(height: 9),
                          Text((_profile?['language'] ?? 'العربية').toString(),
                              style: TextStyle(
                                  color: p.onInk.withOpacity(.72),
                                  fontSize: 11))
                        ])),
                    IconButton(
                        onPressed: _editName,
                        icon: Icon(Icons.edit, color: p.onInk))
                  ])),
              const SizedBox(height: 9),
              Row(children: [
                _stat(p, Icons.mic, 'الغرف', _statValue('rooms')),
                _stat(p, Icons.people_alt_outlined, 'الأصدقاء',
                    _statValue('friends')),
                _stat(p, Icons.timer_outlined, 'وقت التحدث',
                    _statValue('speaking_seconds'))
              ]),
              const SizedBox(height: 9),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    child: Tile(
                        bg: emerald,
                        fg: Colors.white,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.account_balance_wallet,
                                  color: lime),
                              const SizedBox(height: 8),
                              const Text('المحفظة'),
                              const SizedBox(height: 3),
                              Text('${_wallet?['balance'] ?? '—'}',
                                  style: const TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w800)),
                              const Text('عملة',
                                  style: TextStyle(fontSize: 11)),
                              const SizedBox(height: 10),
                              OutlinedButton(
                                  onPressed: _showTransactions,
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                          color: Colors.white54)),
                                  child: const Text('المعاملات'))
                            ]))),
                const SizedBox(width: 9),
                Expanded(
                    child: Tile(
                        onTap: _showWardrobe,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.checkroom, color: p.acc),
                                const SizedBox(width: 6),
                                const Text('الخزانة',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700)),
                                const Spacer(),
                                Icon(Icons.chevron_left, color: p.mut)
                              ]),
                              const SizedBox(height: 12),
                              if (_equipment.isEmpty)
                                Text('لا توجد عناصر مجهزة من Supabase حتى الآن',
                                    style:
                                        TextStyle(color: p.mut, fontSize: 11))
                              else
                                Row(children: [
                                  for (final item in _equipment.take(3))
                                    Expanded(
                                        child: Padding(
                                            padding: const EdgeInsetsDirectional
                                                .only(end: 5),
                                            child: Container(
                                                height: 58,
                                                padding:
                                                    const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                    color: p.row,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8)),
                                                child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(Icons.radio,
                                                          color: p.acc,
                                                          size: 20),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                          '${item['item_name'] ?? item['category'] ?? 'عنصر'}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 9))
                                                    ]))))
                                ])
                            ])))
              ]),
              const SizedBox(height: 9),
              Tile(
                  pad: EdgeInsets.zero,
                  child: Column(children: [
                    _sectionTitle('لوحة التحكم', Icons.tune, p),
                    _setting('الخصوصية', Icons.lock_outline, 'عام',
                        onTap: _showPrivacy),
                    _setting('الإشعارات', Icons.notifications_none,
                        AppState.I.flag('alerts') ? 'مفعلة' : 'متوقفة',
                        onTap: () {
                      s.setFlag('alerts', !s.flag('alerts'));
                      setState(() {});
                    }),
                    _setting('جودة الصوت', Icons.graphic_eq, 'تلقائية',
                        onTap: _showAudioQuality),
                    _setting('اللغة', Icons.language,
                        (_profile?['language'] ?? 'العربية').toString(),
                        onTap: _showLanguage),
                    _setting('الوضع الداكن', Icons.dark_mode_outlined, '',
                        trailing: Switch(
                            value: s.dark,
                            onChanged: s.setDark,
                            activeColor: p.acc)),
                    _setting('المستخدمون المحظورون', Icons.block, '',
                        onTap: _showBlocked)
                  ])),
              const SizedBox(height: 9),
              Tile(
                  bg: sage,
                  child: Row(children: [
                    Icon(Icons.insights, color: emerald),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          const Text('أدوات المبدعين',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                          Text('تحليلات الغرف وإدارة جلساتك الصوتية',
                              style: TextStyle(color: p.mut, fontSize: 11))
                        ])),
                    const Icon(Icons.chevron_left)
                  ])),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                  onPressed: Repo.signOut,
                  icon: Icon(Icons.logout, color: p.acc),
                  label: Text('تسجيل الخروج', style: TextStyle(color: p.acc))),
            ])));
  }

  Widget _stat(Pal p, IconData icon, String label, String value) => Expanded(
      child: Tile(
          pad: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
          child: Column(children: [
            Icon(icon, color: p.acc, size: 20),
            const SizedBox(height: 5),
            Text(value,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text(label, style: TextStyle(fontSize: 10, color: p.mut))
          ])));

  String _statValue(String key) {
    final value = _stats?[key] ?? _stats?['${key}_count'];
    return value == null ? '—' : value.toString();
  }

  Widget _sectionTitle(String text, IconData icon, Pal p) => Padding(
      padding: const EdgeInsets.all(13),
      child: Row(children: [
        Icon(icon, color: p.acc),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w800))
      ]));
  Widget _setting(String label, IconData icon, String value,
          {Widget? trailing, VoidCallback? onTap}) =>
      Column(children: [
        ListTile(
            dense: true,
            leading: Icon(icon, color: Pal.of(context).mut),
            title: Text(label, style: const TextStyle(fontSize: 13)),
            trailing: trailing ??
                (value.isEmpty
                    ? const Icon(Icons.chevron_left)
                    : Text(value,
                        style: TextStyle(
                            color: Pal.of(context).mut, fontSize: 12))),
            onTap: onTap ?? () => _showInfo(label))
      ]);

  void _showInfo(String title) {
    showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
                title: Text(title),
                content: const Text(
                    'هذا الإعداد محفوظ لحسابك وسيظهر تأثيره في الجلسات القادمة.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('حسنًا'))
                ]));
  }

  Future<void> _showTransactions() async {
    try {
      final rows = await Repo.walletTransactions();
      if (!mounted) return;
      showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => SafeArea(
              child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: rows.isEmpty
                      ? const Text('لا توجد معاملات حتى الآن')
                      : ListView(shrinkWrap: true, children: [
                          const Text('المعاملات',
                              style: TextStyle(
                                  fontSize: 21, fontWeight: FontWeight.w800)),
                          for (final row in rows)
                            ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('${row['reason'] ?? 'معاملة'}'),
                                subtitle: Text('${row['created_at'] ?? ''}'),
                                trailing: Text('${row['amount'] ?? 0}'))
                        ]))));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر تحميل المعاملات')));
      }
    }
  }

  void _showPrivacy() => showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
              title: const Text('الخصوصية'),
              content: const Text(
                  'بياناتك وأصدقاؤك والغرف التي تنضم إليها لا يتم اختلاقها أو مشاركتها خارج صلاحيات Supabase.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('إغلاق'))
              ]));

  void _showAudioQuality() => showDialog<void>(
      context: context,
      builder: (_) => SimpleDialog(title: const Text('جودة الصوت'), children: [
            for (final value in ['تلقائية', 'اقتصادية', 'عالية'])
              SimpleDialogOption(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('تم اختيار جودة $value')));
                  },
                  child: Text(value))
          ]));

  Future<void> _showLanguage() async {
    final value = await showDialog<String>(
        context: context,
        builder: (_) => SimpleDialog(title: const Text('اللغة'), children: [
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, 'ar'),
                  child: const Text('العربية')),
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, 'en'),
                  child: const Text('English'))
            ]));
    if (value == null) return;
    try {
      await Repo.updateLanguage(value);
      if (mounted) await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تعذر تحديث اللغة')));
      }
    }
  }

  Future<void> _showBlocked() async {
    try {
      final ids = await Repo.blockedIds();
      if (!mounted) return;
      showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
                  title: const Text('المستخدمون المحظورون'),
                  content: Text(ids.isEmpty
                      ? 'لا يوجد مستخدمون محظورون.'
                      : 'عدد المستخدمين المحظورين: ${ids.length}'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('إغلاق'))
                  ]));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر تحميل قائمة الحظر')));
      }
    }
  }

  Future<void> _showWardrobe() async {
    try {
      final ownedIds = await Repo.ownedStoreItems();
      final items = await Repo.storeItems();
      final owned = items
          .where((item) => ownedIds.contains(item['id'].toString()))
          .toList();
      if (!mounted) return;
      showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (_) => SafeArea(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 520),
                      child: owned.isEmpty
                          ? const Text('لا توجد عناصر مملوكة لتجهيزها')
                          : ListView(shrinkWrap: true, children: [
                              const Text('تجهيز عناصر الـRadio Kit',
                                  style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 8),
                              for (final item in owned)
                                ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(Icons.radio,
                                        color: Pal.of(context).acc),
                                    title: Text('${item['name'] ?? 'عنصر'}'),
                                    subtitle: Text('${item['category'] ?? ''}'),
                                    trailing:
                                        const Icon(Icons.add_circle_outline),
                                    onTap: () async {
                                      try {
                                        await Repo.equipAvatarItem(
                                            item['id'].toString());
                                        if (mounted) {
                                          Navigator.pop(context);
                                          await _load();
                                        }
                                      } catch (_) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(const SnackBar(
                                                  content: Text(
                                                      'تعذر تجهيز العنصر')));
                                        }
                                      }
                                    })
                            ])))));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تعذر تحميل الخزانة')));
      }
    }
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: _name);
    final value = await showDialog<String>(
        context: context,
        builder: (_) => AlertDialog(
                title: const Text('تعديل الاسم'),
                content: TextField(controller: controller, autofocus: true),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء')),
                  FilledButton(
                      onPressed: () =>
                          Navigator.pop(context, controller.text.trim()),
                      child: const Text('حفظ'))
                ]));
    if (value != null && value.length >= 3) {
      await Repo.updateUsername(value);
      if (mounted) {
        final updated = Map<String, dynamic>.from(_profile ?? {});
        updated['display_name'] = value;
        setState(() => _profile = updated);
      }
    }
  }
}
