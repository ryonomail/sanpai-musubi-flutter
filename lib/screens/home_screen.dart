import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/calendar_utils.dart';
import 'record_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openRecord(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RecordScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final sekki = CalendarUtils.getCurrentSekki(today);
    final rokuyo = CalendarUtils.getRokuyo(today);
    final rokuyoColor = Color(CalendarUtils.getRokuyoColorValue(rokuyo));
    final suggestion = CalendarUtils.getDailySuggestion(rokuyo, sekki);
    final eraYear = CalendarUtils.toJapaneseEra(today);
    final weekday = CalendarUtils.getWeekday(today);

    final seasonTheme = _getSeasonTheme(sekki.season);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: seasonTheme.gradient),
        child: SafeArea(
          child: Column(
            children: [
              // ヘッダー
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '参拝むすび',
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: seasonTheme.textColor,
                        letterSpacing: 3,
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => _openRecord(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: seasonTheme.accentColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      ),
                      child: Text(
                        '記録する',
                        style: TextStyle(color: seasonTheme.accentColor, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

              // スクロール可能なメインコンテンツ
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // 日付カード
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '今日の暦',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 2,
                                color: seasonTheme.accentColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${today.year}年${today.month}月${today.day}日（$weekday）$eraYear',
                              style: GoogleFonts.notoSerifJp(
                                fontSize: 15,
                                color: seasonTheme.textColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // 六曜
                            Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: rokuyoColor,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: rokuyoColor.withAlpha(80),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      rokuyo.label,
                                      style: GoogleFonts.notoSerifJp(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '六曜',
                                        style: TextStyle(
                                          fontSize: 11,
                                          letterSpacing: 1,
                                          color: seasonTheme.accentColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        rokuyo.description,
                                        style: GoogleFonts.notoSerifJp(
                                          fontSize: 13,
                                          color: seasonTheme.textColor,
                                          height: 1.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 二十四節気カード
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '二十四節気',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 2,
                                color: seasonTheme.accentColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Text(sekki.emoji, style: const TextStyle(fontSize: 44)),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sekki.name,
                                        style: GoogleFonts.notoSerifJp(
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 4,
                                          color: seasonTheme.textColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        sekki.description,
                                        style: GoogleFonts.notoSerifJp(
                                          fontSize: 13,
                                          color: seasonTheme.textColor.withAlpha(180),
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 今日の参拝提案
                      _buildCard(
                        opacity: 0.6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '今日の参拝提案',
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 2,
                                color: seasonTheme.accentColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              suggestion,
                              style: GoogleFonts.notoSerifJp(
                                fontSize: 14,
                                color: seasonTheme.textColor,
                                height: 1.7,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 参拝記録ボタン
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _openRecord(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: rokuyoColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 4,
                            shadowColor: rokuyoColor.withAlpha(100),
                          ),
                          child: Text(
                            '＋  参拝を記録する',
                            style: GoogleFonts.notoSerifJp(
                              fontSize: 16,
                              letterSpacing: 3,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 季節インジケーター
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: Season.values.map((s) {
                          final colors = {
                            Season.spring: const Color(0xFFF8BBD0),
                            Season.summer: const Color(0xFFA5D6A7),
                            Season.autumn: const Color(0xFFFFCC80),
                            Season.winter: const Color(0xFF90CAF9),
                          };
                          final isActive = s == sekki.season;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 10 : 6,
                            height: isActive ? 10 : 6,
                            decoration: BoxDecoration(
                              color: colors[s]!.withAlpha(isActive ? 255 : 80),
                              shape: BoxShape.circle,
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child, double opacity = 0.7}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((opacity * 255).toInt()),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }


  SeasonThemeData _getSeasonTheme(Season season) {
    switch (season) {
      case Season.spring:
        return SeasonThemeData(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0), Color(0xFFE8F5E9)],
          ),
          textColor: const Color(0xFF4A1A2C),
          accentColor: const Color(0xFFAD1457),
        );
      case Season.summer:
        return SeasonThemeData(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8F5E9), Color(0xFFE3F2FD), Color(0xFFB2EBF2)],
          ),
          textColor: const Color(0xFF1A3A2C),
          accentColor: const Color(0xFF00695C),
        );
      case Season.autumn:
        return SeasonThemeData(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2), Color(0xFFFFCDD2)],
          ),
          textColor: const Color(0xFF3E2723),
          accentColor: const Color(0xFFBF360C),
        );
      case Season.winter:
        return SeasonThemeData(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFECEFF1), Color(0xFFE3F2FD), Color(0xFFE8EAF6)],
          ),
          textColor: const Color(0xFF1A237E),
          accentColor: const Color(0xFF283593),
        );
    }
  }
}

class SeasonThemeData {
  final LinearGradient gradient;
  final Color textColor;
  final Color accentColor;

  const SeasonThemeData({
    required this.gradient,
    required this.textColor,
    required this.accentColor,
  });
}
