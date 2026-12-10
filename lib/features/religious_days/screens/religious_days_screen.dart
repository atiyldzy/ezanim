import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/glass_card.dart';
import '../../../core/utils/navigation_utils.dart';
import '../services/religious_days_service.dart';

class ReligiousDaysScreen extends StatefulWidget {
  const ReligiousDaysScreen({super.key});

  @override
  State<ReligiousDaysScreen> createState() => _ReligiousDaysScreenState();
}

class _ReligiousDaysScreenState extends State<ReligiousDaysScreen> {
  int _selectedYear = DateTime.now().year;
  final List<int> _availableYears = [2025, 2026, 2027, 2028, 2029, 2030];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (!_availableYears.contains(_selectedYear)) {
      _selectedYear = 2026;
    }
    _syncData();
  }

  Future<void> _syncData() async {
    setState(() => _isLoading = true);
    await ReligiousDaysService.syncFromApi();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final days = ReligiousDaysService.getDaysForYear(_selectedYear);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'Dini Günler ve Geceler',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => NavigationUtils.safePop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.refresh),
            tooltip: 'Diyanet Verilerini Güncelle',
            onPressed: _isLoading ? null : _syncData,
          ),
        ],
      ),
      body: Container(
        decoration: themeProvider.currentDecoration,
        child: Column(
          children: [
            // Year Selector Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _availableYears.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final year = _availableYears[index];
                    final isSelected = year == _selectedYear;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedYear = year;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? themeProvider.accentColor.withValues(alpha: 0.25)
                              : (themeProvider.isLightMode
                                  ? Colors.black.withValues(alpha: 0.05)
                                  : Colors.white.withValues(alpha: 0.08)),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: isSelected
                                ? themeProvider.accentColor
                                : (themeProvider.isLightMode
                                    ? Colors.black.withValues(alpha: 0.12)
                                    : Colors.white.withValues(alpha: 0.15)),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$year Takvimi',
                            style: TextStyle(
                              color: isSelected
                                  ? themeProvider.accentColor
                                  : themeProvider.textSecondaryColor,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Diyanet Badge Note
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Row(
                children: [
                  Icon(Icons.verified, size: 14, color: themeProvider.accentColor),
                  const SizedBox(width: 6),
                  Text(
                    'Diyanet İşleri Başkanlığı Resmi Takvimi',
                    style: TextStyle(
                      color: themeProvider.textSecondaryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 6),

            // List of Days
            Expanded(
              child: RefreshIndicator(
                onRefresh: _syncData,
                color: themeProvider.accentColor,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  itemCount: days.length,
                  itemBuilder: (context, index) {
                    final day = days[index];
                    final remaining = day.remainingDays;
                    final bool isPassed = day.isPassed;
                    final bool isToday = day.isToday;

                    Color badgeColor;
                    String badgeLabel;

                    if (isToday) {
                      badgeColor = Colors.green;
                      badgeLabel = 'Bugün';
                    } else if (isPassed) {
                      badgeColor = Colors.grey;
                      badgeLabel = 'Geçti';
                    } else {
                      badgeColor = themeProvider.accentColor;
                      badgeLabel = '$remaining Gün';
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        borderRadius: BorderRadius.circular(18),
                        child: Row(
                          children: [
                            // Date Box
                            Container(
                              width: 66,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isToday
                                    ? Colors.green.withValues(alpha: 0.2)
                                    : themeProvider.accentColor.withValues(alpha: isPassed ? 0.08 : 0.18),
                                borderRadius: BorderRadius.circular(14),
                                border: isToday ? Border.all(color: Colors.green, width: 1.5) : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    DateFormat('d').format(day.miladiDate),
                                    style: TextStyle(
                                      color: isToday
                                          ? Colors.green
                                          : (isPassed
                                              ? themeProvider.textSecondaryColor
                                              : themeProvider.accentColor),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('MMM', 'tr_TR').format(day.miladiDate).toUpperCase(),
                                    style: TextStyle(
                                      color: isToday
                                          ? Colors.green
                                          : (isPassed
                                              ? themeProvider.textSecondaryColor
                                              : themeProvider.accentColor),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('EEEE', 'tr_TR').format(day.miladiDate),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: themeProvider.textSecondaryColor,
                                      fontSize: 9,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Day Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          day.title,
                                          style: TextStyle(
                                            color: isToday
                                                ? Colors.greenAccent
                                                : (isPassed
                                                    ? themeProvider.textSecondaryColor
                                                    : themeProvider.textPrimaryColor),
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        size: 11,
                                        color: themeProvider.textSecondaryColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        day.hijriDate,
                                        style: TextStyle(
                                          color: themeProvider.textSecondaryColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (day.description.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      day.description,
                                      style: TextStyle(
                                        color: themeProvider.textSecondaryColor.withValues(alpha: 0.8),
                                        fontSize: 11,
                                        fontStyle: FontStyle.italic,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Remaining Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: isToday ? 0.25 : (isPassed ? 0.1 : 0.15)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: badgeColor.withValues(alpha: isToday ? 1.0 : (isPassed ? 0.2 : 0.5)),
                                ),
                              ),
                              child: Text(
                                badgeLabel,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isToday
                                      ? Colors.green
                                      : (isPassed ? Colors.grey : themeProvider.textPrimaryColor),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
