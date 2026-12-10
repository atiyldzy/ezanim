import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import 'esma_data.dart';
import '../../../core/utils/navigation_utils.dart';


class EsmaScreen extends StatefulWidget {
  const EsmaScreen({super.key});

  @override
  State<EsmaScreen> createState() => _EsmaScreenState();
}

class _EsmaScreenState extends State<EsmaScreen> {
  String _query = '';
  bool _isGrid = true;

  List<Map<String, dynamic>> get _filtered {
    if (_query.isEmpty) return EsmaData.names;
    return EsmaData.names.where((n) {
      return (n['turkish'] as String).toLowerCase().contains(_query.toLowerCase()) ||
          (n['arabic'] as String).contains(_query) ||
          n['id'].toString() == _query;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = _filtered;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          body: Container(
            decoration: themeProvider.currentDecoration,
            child: SafeArea(
              child: Column(
                children: [
                  // ── App Bar ────────────────────────────────────────────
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
                              Text('Esmaül Hüsna',
                                  style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 20, fontWeight: FontWeight.bold)),
                              Text("Allah'ın 99 Güzel İsmi",
                                  style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _isGrid = !_isGrid),
                          child: Icon(
                            _isGrid ? Icons.view_list : Icons.grid_view,
                            color: themeProvider.accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Search ─────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: TextStyle(color: themeProvider.textPrimaryColor),
                      decoration: InputDecoration(
                        hintText: 'İsim veya numara ara...',
                        hintStyle: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: themeProvider.textSecondaryColor),
                        filled: true,
                        fillColor: themeProvider.textPrimaryColor.withValues(alpha: 0.08),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ── Count badge ────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Text('${data.length} isim bulundu',
                            style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ── Grid / List ────────────────────────────────────────
                  Expanded(
                    child: _isGrid
                        ? GridView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            physics: const BouncingScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.78,
                            ),
                            itemCount: data.length,
                            itemBuilder: (_, i) => _EsmaGridCard(
                              data: data[i],
                              onDhikr: () => _openDhikrSheet(context, data[i]),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            physics: const BouncingScrollPhysics(),
                            itemCount: data.length,
                            separatorBuilder: (_, __) =>
                                Divider(color: themeProvider.textSecondaryColor.withValues(alpha: 0.15), height: 1),
                            itemBuilder: (_, i) => _EsmaListTile(
                              data: data[i],
                              onDhikr: () => _openDhikrSheet(context, data[i]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openDhikrSheet(BuildContext context, Map<String, dynamic> esma) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E2E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              esma['arabic'] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontFamily: 'Scheherazade',
                height: 1.8,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              esma['turkish'] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.accentGlowAmber,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              esma['meaning'] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentGlowAmber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentGlowAmber.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: AppColors.accentGlowAmber, size: 16),
                  const SizedBox(width: 8),
                  Text('Önerilen Zikir Sayısı: ${esma['dhikrCount']}',
                      style: const TextStyle(color: AppColors.accentGlowAmber, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.touch_app),
              label: Text('Zikirmatik\'e Gönder (${esma['dhikrCount']} kez)',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentGlowCyan.withValues(alpha: 0.2),
                foregroundColor: AppColors.accentGlowCyan,
                side: const BorderSide(color: AppColors.accentGlowCyan),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                // TODO: Navigate to DhikrScreen with this esma's target count pre-set
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('${esma['turkish']} zikirmatike eklendi!'),
                  backgroundColor: Colors.green.withValues(alpha: 0.8),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ));
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _EsmaGridCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onDhikr;
  const _EsmaGridCard({required this.data, required this.onDhikr});

  static const List<List<Color>> _palettes = [
    [Color(0xFF3949AB), Color(0xFF1A237E)],
    [Color(0xFF00838F), Color(0xFF006064)],
    [Color(0xFF6A1B9A), Color(0xFF38006B)],
    [Color(0xFFE65100), Color(0xFFBF360C)],
    [Color(0xFF1B5E20), Color(0xFF003300)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _palettes[(data['id'] as int) % _palettes.length];
    return GestureDetector(
      onTap: onDhikr,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('${data['id']}',
                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ),
            const SizedBox(height: 8),
            Text(
              data['arabic'] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: 'Scheherazade',
                height: 1.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              data['turkish'] as String,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _EsmaListTile extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onDhikr;
  const _EsmaListTile({required this.data, required this.onDhikr});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
        leading: Container(
          width: 40, height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: themeProvider.accentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: themeProvider.accentColor.withValues(alpha: 0.3)),
          ),
          child: Text('${data['id']}',
              style: TextStyle(color: themeProvider.accentColor, fontWeight: FontWeight.bold)),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(data['turkish'] as String,
                style: TextStyle(color: themeProvider.textPrimaryColor, fontWeight: FontWeight.w600)),
            Text(data['arabic'] as String,
                style: TextStyle(color: themeProvider.textPrimaryColor, fontSize: 18, fontFamily: 'Scheherazade')),
          ],
        ),
        subtitle: Text(
          data['meaning'] as String,
          style: TextStyle(color: themeProvider.textSecondaryColor, fontSize: 12),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: GestureDetector(
          onTap: onDhikr,
          child: const Icon(Icons.touch_app, color: AppColors.accentGlowAmber),
        ),
      ),
    );
  }
}
