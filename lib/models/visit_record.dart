import 'package:hive/hive.dart';

part 'visit_record.g.dart';

@HiveType(typeId: 0)
class VisitRecord extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String shrineName;

  @HiveField(2)
  String? location;

  @HiveField(3)
  late DateTime date;

  @HiveField(4)
  late String purpose; // PurposeCategoryのname

  @HiveField(5)
  late int mood;

  @HiveField(6)
  late String rokuyo;

  @HiveField(7)
  late String sekkiName;

  @HiveField(8)
  late List<String> photoPaths;

  @HiveField(9)
  late DateTime createdAt;

  @HiveField(10)
  double? latitude;

  @HiveField(11)
  double? longitude;

  @HiveField(12)
  String? result; // '良い' | '悪い' | '変化なし'
}
