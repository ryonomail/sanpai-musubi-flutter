import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/visit_service.dart';
import '../models/visit_record.dart';
import '../utils/calendar_utils.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime.now();
  DateTime? _selectedDay;
  List<VisitRecord> _allVisits = [];

  @override
  void initState() {
    super.initState();
    _allVisits = VisitService.getAllVisits();
  }

  // 指定日の参拝記録
  List<VisitRecord> _visitsOnDay(DateTime day) {
    return _allVisits.where((v) =>
      v.date.year == day.year &&
      v.date.month == day.month &&
      v.date.day == day.day
    ).toList();
  }

  List<DateTime> _daysInMonth(DateTime month) {
    final first = DateTime(month.year, month.month, 1);
    final last = DateTime(month.year, month.month + 1, 0);
    return List.generate(last.day, (i) => DateTime(month.year, month.month, i + 1));
  }

  void _prevMonth() => setState(() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
  });

  void _nextMonth() => setState(() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
  });

  @override
  Widget build(BuildContext context) {
    final days = _daysInMonth(_focusedMonth);
    final firstWeekday = DateTime(_focusedMonth.year, _focusedMonth.month, 1).weekday % 7;
    final selectedVisits = _selectedDay != null ? _visitsOnDay(_selectedDay!) : [];

    return Scaffold(
      backgroundColor: const Color(0xFFFCF8F5),
      body: SafeArea(
        child: Column(
          children: [
            // ヘッダー
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _prevMonth,
                    color: Colors.grey[700],
                  ),
                  Text(
                    '${_focusedMonth.year}年${_focusedMonth.month}月',
                    style: GoogleFonts.notoSerifJp(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[900],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _nextMonth,
                    color: Colors.grey[700],
                  ),
                ],
              ),
            ),

            // 曜日ヘッダー
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: ['日', '月', '火', '水', '木', '金', '土'].map((d) {
                  final isSun = d == '日';
                  final isSat = d == '土';
                  return Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: GoogleFonts.notoSerifJp(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSun ? Colors.red[400] :
                                 isSat ? Colors.blue[400] :
                                 Colors.grey[500],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 8),

            // カレンダーグリッド
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 1,
                ),
                itemCount: firstWeekday + days.length,
                itemBuilder: (context, index) {
                  if (index < firstWeekday) return const SizedBox();
                  final day = days[index - firstWeekday];
                  final rokuyo = CalendarUtils.getRokuyo(day);
                  final hasVisit = _visitsOnDay(day).isNotEmpty;
                  final isSelected = _selectedDay?.day == day.day &&
                      _selectedDay?.month == day.month &&
                      _selectedDay?.year == day.year;
                  final isToday = day.year == DateTime.now().year &&
                      day.month == DateTime.now().month &&
                      day.day == DateTime.now().day;
                  final isSunday = day.weekday == 7;
                  final isSaturday = day.weekday == 6;

                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedDay = isSelected ? null : day;
                    }),
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFAD1457)
                            : isToday
                                ? const Color(0xFFAD1457).withAlpha(15)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isToday && !isSelected
                            ? Border.all(color: const Color(0xFFAD1457), width: 1)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${day.day}',
                            style: GoogleFonts.notoSerifJp(
                              fontSize: 14,
                              fontWeight: hasVisit ? FontWeight.bold : FontWeight.normal,
                              color: isSelected
                                  ? Colors.white
                                  : isSunday
                                      ? Colors.red[400]
                                      : isSaturday
                                          ? Colors.blue[400]
                                          : Colors.grey[800],
                            ),
                          ),
                          Text(
                            rokuyo.label.substring(0, 1),
                            style: TextStyle(
                              fontSize: 8,
                              color: isSelected
                                  ? Colors.white70
                                  : Color(CalendarUtils.getRokuyoColorValue(rokuyo)).withAlpha(180),
                            ),
                          ),
                          if (hasVisit)
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.white : const Color(0xFFAD1457),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(height: 24),

            // 選択日の詳細
            Expanded(
              child: selectedVisits.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('⛩', style: const TextStyle(fontSize: 36)),
                          const SizedBox(height: 8),
                          Text(
                            _selectedDay == null
                                ? '日付をタップして確認'
                                : 'この日の参拝記録はありません',
                            style: GoogleFonts.notoSerifJp(
                              fontSize: 14,
                              color: Colors.grey[400],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: selectedVisits.length,
                      itemBuilder: (context, i) =>
                          _buildVisitTile(selectedVisits[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitTile(VisitRecord visit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Color(CalendarUtils.getRokuyoColorValue(
                CalendarUtils.getRokuyo(visit.date),
              )),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                visit.rokuyo,
                style: GoogleFonts.notoSerifJp(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit.shrineName,
                  style: GoogleFonts.notoSerifJp(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[900],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${visit.sekkiName} · 写真${visit.photoPaths.length}枚',
                  style: GoogleFonts.notoSerifJp(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: List.generate(5, (i) => Text(
              i < visit.mood ? '★' : '☆',
              style: TextStyle(
                fontSize: 12,
                color: i < visit.mood ? Colors.amber : Colors.grey[300],
              ),
            )),
          ),
        ],
      ),
    );
  }
}
