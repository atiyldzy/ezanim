import 'package:hive/hive.dart';

part 'kaza_model.g.dart';

@HiveType(typeId: 7)
class KazaModel extends HiveObject {
  @HiveField(0)
  String namazType;

  @HiveField(1)
  int count;

  KazaModel({
    required this.namazType,
    required this.count,
  });
}
