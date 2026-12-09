import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/visit_record.dart';
import '../models/photo_category.dart';
import '../utils/calendar_utils.dart';

class VisitService {
  static const _boxName = 'visits';
  static final _uuid = Uuid();

  static Box<VisitRecord> get _box => Hive.box<VisitRecord>(_boxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(VisitRecordAdapter());
    await Hive.openBox<VisitRecord>(_boxName);
  }

  // 参拝記録を保存
  static Future<VisitRecord> saveVisit({
    required String shrineName,
    String? location,
    required DateTime date,
    required String purpose,
    required int mood,
    required Map<PhotoCategory, String?> photos,
    double? latitude,
    double? longitude,
  }) async {
    final rokuyo = CalendarUtils.getRokuyo(date);
    final sekki = CalendarUtils.getCurrentSekki(date);
    final photoPaths = photos.values.whereType<String>().toList();

    final record = VisitRecord()
      ..id = _uuid.v4()
      ..shrineName = shrineName
      ..location = location
      ..date = date
      ..purpose = purpose
      ..mood = mood
      ..rokuyo = rokuyo.label
      ..sekkiName = sekki.name
      ..photoPaths = photoPaths
      ..createdAt = DateTime.now()
      ..latitude = latitude
      ..longitude = longitude;

    await _box.put(record.id, record);
    return record;
  }

  // 全記録を取得（新しい順）
  static List<VisitRecord> getAllVisits() {
    final visits = _box.values.toList();
    visits.sort((a, b) => b.date.compareTo(a.date));
    return visits;
  }

  // マップ用：位置情報あり記録を取得
  static List<VisitRecord> getVisitsWithLocation() {
    return _box.values
        .where((v) => v.latitude != null && v.longitude != null)
        .toList();
  }

  // 神社名でユニーク一覧
  static List<String> getUniqueShrine() {
    final names = _box.values.map((v) => v.shrineName).toSet().toList();
    names.sort();
    return names;
  }

  // 記録数
  static int get count => _box.length;

  // コンプリート神社数（9枚撮影）
  static int get completeCount {
    return _box.values
        .where((v) => v.photoPaths.length >= PhotoCategory.values.length)
        .length;
  }
}
