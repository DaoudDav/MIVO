import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/repo.dart';
import '../theme.dart';
import '../ui/robot_asset.dart';
import '../ui/widgets.dart';

class StoreTab extends StatefulWidget {
  const StoreTab({super.key});
  @override
  State<StoreTab> createState() => _StoreTabState();
}

class _StoreTabState extends State<StoreTab> {
  static const categories = {
    'all': 'الكل',
    'body': 'لون الروبوت',
    'skin': 'سكنات',
    'face': 'الوجه',
    'head': 'الرأس',
    'glass': 'النظارات',
    'outfit': 'الملابس',
    'ant': 'الأنتينا',
    'fx': 'التأثيرات',
    'bg': 'الخلفيات',
  };
  String _category = 'all';
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _items = [];
  Set<String> _owned = {};
  Map<String, dynamic>? _wallet;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final category = _category == 'all' ? null : _category;
      final result = await Future.wait([
        Repo.storeItems(category: category),
        Repo.ownedStoreItems(),
        Repo.wallet()
      ]);
      if (!mounted) return;
      setState(() {
        _items = result[0] as List<Map<String, dynamic>>;
        _owned = result[1] as Set<String>;
        _wallet = result[2] as Map<String, dynamic>?;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Store load failed: $e');
      if (mounted)
        setState(() {
          _loading = false;
          _error = 'المتجر غير متاح حاليًا. اضغط للتحديث.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return SafeArea(
        bottom: false,
        child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(padding: const EdgeInsets.all(12), children: [
              Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('متجر MIVO',
                          style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              color: p.ink)),
                      Text('خصّص حضورك الصوتي', style: TextStyle(color: p.mut))
                    ])),
                IconButton(
                    onPressed: _load, icon: Icon(Icons.refresh, color: p.ink))
              ]),
              const SizedBox(height: 12),
              Tile(
                  bg: p.ink,
                  fg: p.onInk,
                  child: Row(children: [
                    Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                            color: lime,
                            borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.account_balance_wallet,
                            color: inkC)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('رصيد المحفظة', style: TextStyle(fontSize: 12)),
                          Text('${_wallet?['balance'] ?? '—'} عملة',
                              style: const TextStyle(
                                  fontSize: 21, fontWeight: FontWeight.w700))
                        ])),
                    OutlinedButton(
                        onPressed: _showTransactions,
                        style: OutlinedButton.styleFrom(
                            foregroundColor: p.onInk,
                            side: BorderSide(color: p.onInk.withOpacity(.5))),
                        child: const Text('المعاملات'))
                  ])),
              const SizedBox(height: 12),
              SizedBox(
                  height: 42,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final entry in categories.entries)
                      Padding(
                          padding: const EdgeInsetsDirectional.only(end: 7),
                          child: ChoiceChip(
                              label: Text(entry.value),
                              selected: _category == entry.key,
                              onSelected: (_) {
                                setState(() => _category = entry.key);
                                _load();
                              },
                              selectedColor: lime,
                              backgroundColor: p.card,
                              labelStyle: TextStyle(
                                  color: _category == entry.key ? inkC : p.tx,
                                  fontWeight: FontWeight.w600)))
                  ])),
              const SizedBox(height: 12),
              if (_loading)
                const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator())),
              if (!_loading && _error != null)
                Tile(
                    onTap: _load,
                    child: Row(children: [
                      Icon(Icons.refresh, color: p.acc),
                      const SizedBox(width: 8),
                      Text(_error!)
                    ])),
              if (!_loading && _error == null && _items.isEmpty)
                Tile(
                    child: Column(children: [
                  Icon(Icons.storefront_outlined, size: 42, color: p.mut),
                  const SizedBox(height: 8),
                  Text('لا توجد عناصر متاحة حاليًا',
                      style: TextStyle(color: p.mut))
                ])),
              if (!_loading && _error == null && _items.isNotEmpty)
                GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 9,
                            crossAxisSpacing: 9,
                            childAspectRatio: .76),
                    itemBuilder: (_, i) => _itemCard(_items[i], p)),
            ])));
  }

  Widget _itemCard(Map<String, dynamic> item, Pal p) {
    final id = item['id'].toString();
    final owned = _owned.contains(id);
    final category = item['category']?.toString() ?? '';
    final plusOnly = item['is_plus_only'] == true;
    return Tile(
        pad: EdgeInsets.zero,
        radius: 20,
        child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _showDetails(item),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                      child: Container(
                          decoration: BoxDecoration(
                              color: _tileColor(id),
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20))),
                          child: Center(
                              child:
                                  category == 'character' || category == 'body'
                                      ? RobotAssetPreview(item: item, size: 86)
                                      : Icon(_iconFor(category),
                                          size: 48, color: p.ink)))),
                  Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(
                                  child: Text('${item['name'] ?? 'عنصر'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700))),
                              if (plusOnly)
                                const Icon(Icons.workspace_premium,
                                    size: 16, color: Color(0xFFF5B301))
                            ]),
                            const SizedBox(height: 6),
                            Row(children: [
                              Expanded(
                                  child: Text(
                                      owned
                                          ? 'مملوك'
                                          : plusOnly
                                              ? 'MIVO Plus'
                                              : '${item['price'] ?? 0} عملة',
                                      style: TextStyle(
                                          color: owned ? emerald : p.acc,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700))),
                              Icon(
                                  owned
                                      ? Icons.check_circle
                                      : Icons.chevron_left,
                                  size: 18,
                                  color: owned ? emerald : p.mut)
                            ])
                          ]))
                ])));
  }

  IconData _iconFor(String category) => switch (category) {
        'body' => Icons.palette_outlined,
        'skin' => Icons.texture,
        'face' => Icons.face_retouching_natural,
        'head' => Icons.emoji_people_outlined,
        'glass' => Icons.visibility,
        'outfit' => Icons.checkroom,
        'ant' => Icons.settings_input_antenna,
        'fx' => Icons.auto_awesome,
        'bg' => Icons.landscape,
        _ => Icons.smart_toy_outlined,
      };

  Color _tileColor(String id) {
    const colors = [
      Color(0xFFD9F2E6),
      Color(0xFFFFE0D5),
      Color(0xFFE3DDF8),
      Color(0xFFFFF0BE),
      Color(0xFFD6E4FF),
    ];
    return colors[id.hashCode.abs() % colors.length];
  }

  void _showDetails(Map<String, dynamic> item) {
    final owned = _owned.contains(item['id'].toString());
    showModalBottomSheet(
        context: context,
        showDragHandle: true,
        builder: (_) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('${item['name'] ?? 'عنصر'}',
                      style: const TextStyle(
                          fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text('عنصر تجميلي من متجر MIVO',
                      style: TextStyle(color: Pal.of(context).mut)),
                  const SizedBox(height: 18),
                  FilledButton(
                      onPressed: owned
                          ? null
                          : () async {
                              try {
                                await Repo.purchaseStoreItem(
                                    item['id'].toString());
                                if (mounted) {
                                  Navigator.pop(context);
                                  await _load();
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text('تم شراء العنصر بنجاح')));
                                }
                              } catch (_) {
                                if (mounted)
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('تعذر إتمام الشراء')));
                              }
                            },
                      child: Text(owned
                          ? 'مملوك بالفعل'
                          : 'شراء ${item['price'] ?? 0} عملة'))
                ])));
  }

  Future<void> _showTransactions() async {
    try {
      final rows = await Repo.walletTransactions();
      if (!mounted) return;
      showModalBottomSheet(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (_) => SafeArea(
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 420),
                      child: rows.isEmpty
                          ? Center(
                              child: Text('لا توجد معاملات حتى الآن',
                                  style: TextStyle(color: Pal.of(context).mut)))
                          : ListView(children: [
                              const Text('المعاملات',
                                  style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 10),
                              for (final row in rows)
                                ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                        backgroundColor: Pal.of(context).row,
                                        child: Icon(
                                            (row['amount'] as num? ?? 0) < 0
                                                ? Icons.shopping_bag_outlined
                                                : Icons.add,
                                            color: Pal.of(context).tx)),
                                    title: Text('${row['reason'] ?? 'معاملة'}'),
                                    subtitle: Text('${row['created_at'] ?? ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    trailing: Text('${row['amount'] ?? 0}',
                                        style: TextStyle(
                                            color:
                                                (row['amount'] as num? ?? 0) < 0
                                                    ? Pal.of(context).acc
                                                    : emerald,
                                            fontWeight: FontWeight.w800)))
                            ])))));
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(kDebugMode
                ? 'تعذر تحميل المعاملات: $e'
                : 'تعذر تحميل المعاملات')));
    }
  }
}
