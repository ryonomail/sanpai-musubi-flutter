import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/visit.dart';
import '../utils/calendar_utils.dart';
import 'photo_collection_screen.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  final _shrineController = TextEditingController();
  final _locationController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  PurposeCategory? _selectedPurpose;
  int _selectedMood = 3;

  final _primaryColor = const Color(0xFFAD1457);

  @override
  void dispose() {
    _shrineController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_shrineController.text.isEmpty || _selectedPurpose == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '神社名と願い事を入力してください',
            style: GoogleFonts.notoSerifJp(),
          ),
          backgroundColor: _primaryColor,
        ),
      );
      return;
    }

    // TODO: 保存処理（Supabase連携時に実装）
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PhotoCollectionScreen(
          shrineName: _shrineController.text,
          visitDate: _selectedDate,
          mood: _selectedMood,
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('ja'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: _primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rokuyo = CalendarUtils.getRokuyo(_selectedDate);
    final sekki = CalendarUtils.getCurrentSekki(_selectedDate);
    final weekday = CalendarUtils.getWeekday(_selectedDate);

    return Scaffold(
      backgroundColor: const Color(0xFFFCF8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCF8F5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          color: Colors.grey[700],
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '参拝を記録する',
          style: GoogleFonts.notoSerifJp(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.grey[900],
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _onSave,
            child: Text(
              '保存',
              style: GoogleFonts.notoSerifJp(
                color: _primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 神社名
            _buildSectionLabel('神社名', required: true),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _shrineController,
              hint: '例：明治神宮',
              icon: Icons.temple_buddhist_outlined,
            ),

            const SizedBox(height: 20),

            // 場所
            _buildSectionLabel('市町村'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _locationController,
              hint: '例：渋谷区',
              icon: Icons.location_on_outlined,
            ),

            const SizedBox(height: 20),

            // 参拝日
            _buildSectionLabel('参拝日', required: true),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _selectDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: Colors.grey[500], size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${_selectedDate.year}年${_selectedDate.month}月${_selectedDate.day}日（$weekday）',
                        style: GoogleFonts.notoSerifJp(fontSize: 15, color: Colors.grey[800]),
                      ),
                    ),
                    // 六曜バッジ
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Color(CalendarUtils.getRokuyoColorValue(rokuyo)),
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
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${sekki.emoji} ${sekki.name}',
                        style: GoogleFonts.notoSerifJp(
                          color: Colors.grey[700],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 願い事カテゴリ
            _buildSectionLabel('願い事', required: true),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: PurposeCategory.values.map((cat) {
                final isSelected = _selectedPurpose == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPurpose = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? _primaryColor : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? _primaryColor : Colors.grey[200]!,
                      ),
                      boxShadow: isSelected
                          ? [BoxShadow(color: _primaryColor.withAlpha(60), blurRadius: 8, offset: const Offset(0, 2))]
                          : [],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(cat.emoji, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Text(
                          cat.label,
                          style: GoogleFonts.notoSerifJp(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // 気分
            _buildSectionLabel('気分', required: true),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(5, (i) {
                  final mood = i + 1;
                  final isSelected = _selectedMood == mood;
                  final emojis = ['😔', '😕', '😊', '😄', '🥰'];
                  final labels = ['つらい', 'いまいち', 'ふつう', 'よかった', '最高'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMood = mood),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isSelected ? _primaryColor.withAlpha(20) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? _primaryColor : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(emojis[i], style: TextStyle(fontSize: isSelected ? 30 : 24)),
                          const SizedBox(height: 4),
                          Text(
                            labels[i],
                            style: GoogleFonts.notoSerifJp(
                              fontSize: 10,
                              color: isSelected ? _primaryColor : Colors.grey[500],
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 32),

            // 保存ボタン
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 3,
                  shadowColor: _primaryColor.withAlpha(80),
                ),
                child: Text(
                  '記録する',
                  style: GoogleFonts.notoSerifJp(
                    fontSize: 16,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label, {bool required = false}) {
    return Row(
      children: [
        Text(
          label,
          style: GoogleFonts.notoSerifJp(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        if (required) ...[
          const SizedBox(width: 4),
          Text('*', style: TextStyle(color: _primaryColor, fontSize: 14)),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: GoogleFonts.notoSerifJp(fontSize: 15, color: Colors.grey[800]),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.notoSerifJp(color: Colors.grey[400], fontSize: 15),
        prefixIcon: Icon(icon, color: Colors.grey[400], size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _primaryColor, width: 1.5),
        ),
      ),
    );
  }
}
