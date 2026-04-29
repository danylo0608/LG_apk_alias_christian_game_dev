import 'package:hive/hive.dart';

part 'group.g.dart';

@HiveType(typeId: 1)
class WordGroup extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? description;

  WordGroup({
    required this.id,
    required this.name,
    this.description,
  });
}
