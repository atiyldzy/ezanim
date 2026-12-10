import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/utils/navigation_utils.dart';


class KazaScreen extends StatefulWidget {
  const KazaScreen({super.key});

  @override
  State<KazaScreen> createState() => _KazaScreenState();
}

class _KazaScreenState extends State<KazaScreen> {
  final _box = Hive.box('kazaBox');

  static const List<Map<String, dynamic>> _namazTypes = [
    {'key': 'sabah',  'label': 'Sabah Namazı',  'icon': Icons.brightness_3,    'color': Color(0xFF3949AB)},
    {'key': 'ogle',   'label': 'Öğle Namazı',   'icon': Icons.wb_sunny,         'color': Color(0xFF00ACC1)},
    {'key': 'ikindi', 'label': 'İkindi Namazı', 'icon': Icons.wb_sunny_outlined,'color': Color(0xFFFF9800)},
    {'key': 'aksam',  'label': 'Akşam Namazı',  'icon': Icons.nights_stay,      'color': Color(0xFF6A1B9A)},
    {'key': 'yatsi',  'label': 'Yatsı Namazı',  'icon': Icons.bedtime,          'color': Color(0xFF1A237E)},
    {'key': 'vitir',  'label': 'Vitir Namazı',  'icon': Icons.star_border,      'color': Color(0xFF4A148C)},
    {'key': 'oruc',   'label': 'Oruç Kaza',     'icon': Icons.restaurant,       'color': Color(0xFF1B5E20)},
  ];

  int _getCount(String key) => _box.get('kaza_$key', defaultValue: 0) as int;

  Future<void> _setCount(String key, int value) async {
    if (value < 0) return;
    await _box.put('kaza_$key', value);
    setState(() {});
  }

  int get _totalNamaz => _namazTypes
      .where((t) => t['key'] != 'oruc')
      .fold(0, (sum, t) => sum + _getCount(t['key'] as String));

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Scaffold(
      body: Container(
        decoration: themeProvider.currentDecoration,
        child: SafeArea(
          child: Column(
            children: [
              // ── App Bar ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => NavigationUtils.safePop(context),
                      child: Icon(Icons.arrow_back_ios, color: themeProvider.textPrimaryColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kaza Takibi',
                              style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
                          Text('Namaz ve oruç borçlarını takip et',
                              style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Summary Card ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  borderRadius: BorderRadius.circular(18),
                  child: Row(
                    children: [
                      const Icon(Icons.fact_check, color: AppColors.accentGlowAmber, size: 32),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Toplam Borç', style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                            Text(
                              '$_totalNamaz Namaz · ${_getCount('oruc')} Oruç',
                              style: TextStyle(
                                color: themeProvider.textPrimaryColor,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_totalNamaz == 0 && _getCount('oruc') == 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.greenAccent),
                          ),
                          child: const Text('Temiz! ✓',
                              style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Kaza Counter Cards ────────────────────────────────────
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: _namazTypes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final item = _namazTypes[i];
                    final key = item['key'] as String;
                    final count = _getCount(key);
                    final color = item['color'] as Color;

                    return GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      borderRadius: BorderRadius.circular(18),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: color.withValues(alpha: 0.5)),
                            ),
                            child: Icon(item['icon'] as IconData, color: themeProvider.textPrimaryColor, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item['label'] as String,
                              style: TextStyle(
                                color: themeProvider.textPrimaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),

                          // Quick buttons row - wrapped in Flexible and FittedBox to prevent overflow
                          Flexible(
                            flex: 2,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _QuickBtn(label: '-10', onTap: () => _setCount(key, count - 10), color: Colors.red.withValues(alpha: 0.7)),
                                const SizedBox(width: 4),
                                _QuickBtn(label: '-1', onTap: () => _setCount(key, count - 1), color: Colors.redAccent),
                                const SizedBox(width: 10),

                                // Count display
                                GestureDetector(
                                  onTap: () => _showEditDialog(context, key, item['label'] as String, count),
                                  child: Container(
                                    width: 52,
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    decoration: BoxDecoration(
                                      color: count > 0 ? color.withValues(alpha: 0.2) : themeProvider.textPrimaryColor.withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: count > 0 ? color.withValues(alpha: 0.6) : themeProvider.textSecondaryColor.withValues(alpha: 0.2),
                                      ),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: TextStyle(
                                        color: count > 0 ? themeProvider.textPrimaryColor : themeProvider.textSecondaryColor,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),

                                  const SizedBox(width: 10),
                                  _QuickBtn(label: '+1', onTap: () => _setCount(key, count + 1), color: Colors.green),
                                  const SizedBox(width: 4),
                                  _QuickBtn(label: '+10', onTap: () => _setCount(key, count + 10), color: Colors.greenAccent),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext ctx, String key, String label, int current) {
    final ctrl = TextEditingController(text: '$current');
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('$label Sayısını Düzenle',
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Sayı giriniz',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            child: Text('cancel'.tr(), style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: Text('save'.tr(), style: TextStyle(color: AppColors.accentGlowCyan, fontWeight: FontWeight.bold)),
            onPressed: () {
              final v = int.tryParse(ctrl.text);
              if (v != null) _setCount(key, v);
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }
}

class _QuickBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  const _QuickBtn({required this.label, required this.onTap, required this.color});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ),
      );
}
