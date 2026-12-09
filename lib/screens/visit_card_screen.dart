import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/photo_category.dart';
import '../utils/calendar_utils.dart';

class VisitCardScreen extends StatelessWidget {
  final String shrineName;
  final DateTime visitDate;
  final Rokuyo rokuyo;
  final SekkiInfo sekki;
  final int mood; // 1〜5
  final Map<PhotoCategory, String?> photos;
  final bool isComplete;

  const VisitCardScreen({
    super.key,
    required this.shrineName,
    required this.visitDate,
    required this.rokuyo,
    required this.sekki,
    required this.mood,
    required this.photos,
    this.isComplete = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardTheme = _buildCardTheme();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '参拝カード',
          style: GoogleFonts.notoSerifJp(color: Colors.white70, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // カード本体
            _buildCard(cardTheme, context),

            const SizedBox(height: 32),

            // シェアボタン（将来実装）
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('シェア機能は近日公開予定です', style: GoogleFonts.notoSerifJp()),
                    ),
                  );
                },
                icon: const Icon(Icons.share_outlined, color: Colors.white70),
                label: Text(
                  'カードをシェアする',
                  style: GoogleFonts.notoSerifJp(color: Colors.white70, letterSpacing: 2),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white30),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ホームに戻る
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: cardTheme.accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: Text(
                  'ホームへ戻る',
                  style: GoogleFonts.notoSerifJp(fontSize: 15, letterSpacing: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(_CardTheme theme, BuildContext context) {
    final photoList = photos.values.whereType<String>().toList();
    final weekday = CalendarUtils.getWeekday(visitDate);
    final rokuyoColor = Color(CalendarUtils.getRokuyoColorValue(rokuyo));

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: theme.gradient,
        borderRadius: BorderRadius.circular(24),
        border: isComplete
            ? Border.all(color: Colors.amber, width: 2)
            : Border.all(color: Colors.white.withAlpha(40), width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.accentColor.withAlpha(60),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // 背景テクスチャ（写真があれば最初の写真をぼかして背景に）
            if (photoList.isNotEmpty)
              Positioned.fill(
                child: Opacity(
                  opacity: 0.15,
                  child: Image.file(
                    File(photoList.first),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

            // コンプリートの金の縁取り演出
            if (isComplete)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.amber.withAlpha(30),
                        Colors.transparent,
                        Colors.amber.withAlpha(20),
                      ],
                    ),
                  ),
                ),
              ),

            // カード内容
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // コンプリートバッジ
                  if (isComplete)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '🎉 COMPLETE',
                        style: GoogleFonts.notoSerifJp(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown[800],
                          letterSpacing: 2,
                        ),
                      ),
                    ),

                  // 神社名
                  Text(
                    shrineName,
                    style: GoogleFonts.notoSerifJp(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                      shadows: [Shadow(color: Colors.black.withAlpha(80), blurRadius: 4)],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // 日付・六曜・節気
                  Row(
                    children: [
                      Text(
                        '${visitDate.year}.${visitDate.month.toString().padLeft(2, '0')}.${visitDate.day.toString().padLeft(2, '0')} ($weekday)',
                        style: GoogleFonts.notoSerifJp(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      // 六曜バッジ
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: rokuyoColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          rokuyo.label,
                          style: GoogleFonts.notoSerifJp(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // 節気バッジ
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(30),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${sekki.emoji} ${sekki.name}',
                          style: GoogleFonts.notoSerifJp(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 写真グリッド（最大4枚表示）
                  if (photoList.isNotEmpty) ...[
                    _buildPhotoGrid(photoList),
                    const SizedBox(height: 20),
                  ],

                  // 区切り線
                  Divider(color: Colors.white.withAlpha(40)),
                  const SizedBox(height: 12),

                  // 気分・写真枚数
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 気分
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '気分',
                            style: GoogleFonts.notoSerifJp(
                              fontSize: 10,
                              color: Colors.white54,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: List.generate(5, (i) {
                              return Text(
                                i < mood ? '★' : '☆',
                                style: TextStyle(
                                  color: i < mood ? Colors.amber : Colors.white30,
                                  fontSize: 16,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                      // 写真枚数
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '写真',
                            style: GoogleFonts.notoSerifJp(
                              fontSize: 10,
                              color: Colors.white54,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${photoList.length} / ${PhotoCategory.values.length}',
                            style: GoogleFonts.notoSerifJp(
                              fontSize: 14,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ブランド
                  Center(
                    child: Text(
                      '— 参拝むすび —',
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 11,
                        color: Colors.white38,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoGrid(List<String> photoList) {
    final display = photoList.take(4).toList();
    if (display.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.file(File(display[0]), fit: BoxFit.cover),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: display.length == 2 ? 2 : 2,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
        childAspectRatio: 1,
      ),
      itemCount: display.length,
      itemBuilder: (context, i) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(File(display[i]), fit: BoxFit.cover),
              // 4枚目で「+N枚」オーバーレイ
              if (i == 3 && photoList.length > 4)
                Container(
                  color: Colors.black54,
                  child: Center(
                    child: Text(
                      '+${photoList.length - 4}',
                      style: GoogleFonts.notoSerifJp(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  _CardTheme _buildCardTheme() {
    // 気分で色温度を調整
    final moodWarmth = (mood - 1) / 4.0; // 0.0〜1.0

    switch (sekki.season) {
      case Season.spring:
        return _CardTheme(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(const Color(0xFF6D1B7B), const Color(0xFFAD1457), moodWarmth)!,
              Color.lerp(const Color(0xFF4A148C), const Color(0xFFC62828), moodWarmth)!,
            ],
          ),
          accentColor: const Color(0xFFAD1457),
        );
      case Season.summer:
        return _CardTheme(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(const Color(0xFF1B5E20), const Color(0xFF00695C), moodWarmth)!,
              Color.lerp(const Color(0xFF0D47A1), const Color(0xFF006064), moodWarmth)!,
            ],
          ),
          accentColor: const Color(0xFF00695C),
        );
      case Season.autumn:
        return _CardTheme(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(const Color(0xFF4E342E), const Color(0xFFBF360C), moodWarmth)!,
              Color.lerp(const Color(0xFF3E2723), const Color(0xFF6D4C41), moodWarmth)!,
            ],
          ),
          accentColor: const Color(0xFFBF360C),
        );
      case Season.winter:
        return _CardTheme(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(const Color(0xFF1A237E), const Color(0xFF283593), moodWarmth)!,
              Color.lerp(const Color(0xFF0D47A1), const Color(0xFF37474F), moodWarmth)!,
            ],
          ),
          accentColor: const Color(0xFF283593),
        );
    }
  }
}

class _CardTheme {
  final LinearGradient gradient;
  final Color accentColor;
  const _CardTheme({required this.gradient, required this.accentColor});
}
