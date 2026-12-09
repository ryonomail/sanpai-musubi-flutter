import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../models/photo_category.dart';
import '../utils/calendar_utils.dart';
import 'visit_card_screen.dart';

class PhotoCollectionScreen extends StatefulWidget {
  final String shrineName;
  final DateTime visitDate;
  final int mood;

  const PhotoCollectionScreen({
    super.key,
    required this.shrineName,
    required this.visitDate,
    required this.mood,
  });

  @override
  State<PhotoCollectionScreen> createState() => _PhotoCollectionScreenState();
}

class _PhotoCollectionScreenState extends State<PhotoCollectionScreen> {
  final _picker = ImagePicker();
  // カテゴリ → 写真パスのマップ
  final Map<PhotoCategory, String?> _photos = {
    for (final cat in PhotoCategory.values) cat: null,
  };

  final _primaryColor = const Color(0xFFAD1457);

  int get _photoCount => _photos.values.where((p) => p != null).length;
  bool get _isComplete => _photoCount == PhotoCategory.values.length;
  bool get _canGenerateCard => _photoCount >= 3;

  Future<void> _pickPhoto(PhotoCategory category) async {
    final action = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${category.emoji} ${category.label}',
              style: GoogleFonts.notoSerifJp(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text('カメラで撮影', style: GoogleFonts.notoSerifJp()),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text('ライブラリから選択', style: GoogleFonts.notoSerifJp()),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            if (_photos[category] != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text('写真を削除', style: GoogleFonts.notoSerifJp(color: Colors.red)),
                onTap: () {
                  setState(() => _photos[category] = null);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );

    if (action == null) return;

    final picked = await _picker.pickImage(
      source: action,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() => _photos[category] = picked.path);

      // 3枚達成時の通知
      if (_photoCount == 3) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✨ 3枚撮影完了！参拝カードが生成できます',
                style: GoogleFonts.notoSerifJp(),
              ),
              backgroundColor: _primaryColor,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }

      // コンプリート時の演出
      if (_isComplete && mounted) {
        _showCompleteDialog();
      }
    }
  }

  void _showCompleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 12),
            Text(
              'コンプリート！',
              style: GoogleFonts.notoSerifJp(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFAD1457),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '9カテゴリすべて撮影しました。\n特別な参拝カードが生成されます！',
              style: GoogleFonts.notoSerifJp(fontSize: 14, height: 1.6),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('閉じる', style: GoogleFonts.notoSerifJp(color: const Color(0xFFAD1457))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFCF8F5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          color: Colors.grey[700],
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.shrineName,
          style: GoogleFonts.notoSerifJp(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.grey[900],
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 進捗バー
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '写真コレクション',
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 13,
                        color: Colors.grey[600],
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '$_photoCount / ${PhotoCategory.values.length}',
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 13,
                        color: _primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _photoCount / PhotoCategory.values.length,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(_primaryColor),
                    minHeight: 6,
                  ),
                ),
                if (_canGenerateCard)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '✨ カード生成可能',
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 11,
                        color: Colors.green[600],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 写真グリッド
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemCount: PhotoCategory.values.length,
              itemBuilder: (context, index) {
                final category = PhotoCategory.values[index];
                final photoPath = _photos[category];
                return _buildPhotoTile(category, photoPath);
              },
            ),
          ),

          // カード生成ボタン
          if (_canGenerateCard)
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final rokuyo = CalendarUtils.getRokuyo(widget.visitDate);
                    final sekki = CalendarUtils.getCurrentSekki(widget.visitDate);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VisitCardScreen(
                          shrineName: widget.shrineName,
                          visitDate: widget.visitDate,
                          rokuyo: rokuyo,
                          sekki: sekki,
                          mood: widget.mood,
                          photos: _photos,
                          isComplete: _isComplete,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isComplete ? Colors.amber[700] : _primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 3,
                  ),
                  child: Text(
                    _isComplete ? '🎉 コンプリートカードを見る' : '✨ 参拝カードを生成する',
                    style: GoogleFonts.notoSerifJp(
                      fontSize: 15,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPhotoTile(PhotoCategory category, String? photoPath) {
    return GestureDetector(
      onTap: () => _pickPhoto(category),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: photoPath != null ? _primaryColor.withAlpha(80) : Colors.grey[200]!,
            width: photoPath != null ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: photoPath != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(File(photoPath), fit: BoxFit.cover),
                    // カテゴリラベル（下部）
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black.withAlpha(160), Colors.transparent],
                          ),
                        ),
                        child: Text(
                          category.label,
                          style: GoogleFonts.notoSerifJp(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(category.emoji, style: const TextStyle(fontSize: 28)),
                    const SizedBox(height: 4),
                    Text(
                      category.label,
                      style: GoogleFonts.notoSerifJp(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Icon(Icons.add_circle_outline, size: 16, color: Colors.grey[400]),
                  ],
                ),
        ),
      ),
    );
  }
}
