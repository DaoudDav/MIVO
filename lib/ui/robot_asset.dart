import 'package:flutter/material.dart';
import '../theme.dart';

/// Visual preview for the canonical Supabase robot catalog.
/// It never reads Ether mock data or local numeric avatar slots.
class RobotAssetPreview extends StatelessWidget {
  final Map<String, dynamic>? item;
  final List<Map<String, dynamic>> equipment;
  final double size;

  const RobotAssetPreview({
    super.key,
    this.item,
    this.equipment = const [],
    this.size = 86,
  });

  String get _category => (item?['category'] ?? '').toString();
  String get _asset => (item?['asset_key'] ?? '').toString();

  Color _colorFor(String asset) {
    final key = asset.split('/').last;
    return switch (key) {
      'coral' => const Color(0xFFFF8A6B),
      'honey' => const Color(0xFFFFC93C),
      'blue' => const Color(0xFF6FA0FF),
      'lilac' => const Color(0xFFB49CE8),
      'pink' => const Color(0xFFFF9EC4),
      'lime' => const Color(0xFFB5E04A),
      'white' => const Color(0xFFECEAF2),
      'graph' => const Color(0xFF5A5E72),
      'gold' => const Color(0xFFE8C45A),
      'mint' => const Color(0xFF5CE0B8),
      _ => const Color(0xFF5CE0B8),
    };
  }

  IconData _iconFor(String category, String asset) {
    final key = asset.split('/').last;
    if (category == 'head' && key == 'crown') return Icons.workspace_premium;
    if (category == 'head' && key == 'wizard') return Icons.auto_fix_high;
    if (category == 'glass') return Icons.visibility;
    if (category == 'outfit') return Icons.checkroom;
    if (category == 'ant') return Icons.settings_input_antenna;
    if (category == 'fx') return Icons.auto_awesome;
    if (category == 'bg') return Icons.landscape;
    if (category == 'face') return Icons.face_retouching_natural;
    return Icons.smart_toy_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final body = equipment.firstWhere(
      (e) => e['category'] == 'body',
      orElse: () => const <String, dynamic>{},
    );
    final bodyAsset = item != null && _category == 'body'
        ? _asset
        : (body['asset_key'] ?? 'robot/body/mint').toString();
    final bg = equipment.firstWhere(
      (e) => e['category'] == 'bg',
      orElse: () => const <String, dynamic>{},
    );
    final bgKey = (bg['asset_key'] ?? '').toString().split('/').last;
    final base = _colorFor(bodyAsset);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bgKey == 'dark' || bgKey.isEmpty
                  ? inkC.withValues(alpha: .14)
                  : base.withValues(alpha: .22),
              borderRadius: BorderRadius.circular(size * .28),
            ),
          ),
          Container(
            width: size * .64,
            height: size * .64,
            decoration: BoxDecoration(
              color: base,
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.white.withValues(alpha: .8), width: 2),
              boxShadow: [
                BoxShadow(color: base.withValues(alpha: .35), blurRadius: 12)
              ],
            ),
            child: Icon(
              item != null
                  ? _iconFor(_category, _asset)
                  : Icons.smart_toy_rounded,
              size: size * .34,
              color: base.computeLuminance() > .55 ? inkC : Colors.white,
            ),
          ),
          for (final e in equipment
              .where((e) => e['category'] != 'body' && e['category'] != 'bg'))
            _badge(e),
        ],
      ),
    );
  }

  Widget _badge(Map<String, dynamic> value) {
    final category = (value['category'] ?? '').toString();
    final asset = (value['asset_key'] ?? '').toString();
    if (asset.endsWith('/none')) return const SizedBox.shrink();
    final alignment = switch (category) {
      'head' => Alignment.topCenter,
      'glass' => Alignment.center,
      'ant' => Alignment.topRight,
      'fx' => Alignment.bottomRight,
      'outfit' => Alignment.bottomCenter,
      _ => Alignment.bottomLeft,
    };
    return Align(
      alignment: alignment,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .88),
          shape: BoxShape.circle,
        ),
        child: Icon(_iconFor(category, asset), size: size * .15, color: inkC),
      ),
    );
  }
}
