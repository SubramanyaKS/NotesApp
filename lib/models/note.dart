import 'package:hive/hive.dart';

part 'note.g.dart';

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  int id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String body;
  @HiveField(3)
  DateTime created;
  @HiveField(4)
  String priority;
  @HiveField(5)
  bool pinned;
  @HiveField(6)
  DateTime? updatedAt;
  @HiveField(7, defaultValue: <String>[])
  List<String> tags;
  @HiveField(8, defaultValue: false)
  bool archived;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.created,
    required this.priority,
    required this.pinned,
    this.updatedAt,
    List<String>? tags,
    this.archived = false,
  }) : tags = List<String>.from(tags ?? const []);

  DateTime get lastModified => updatedAt ?? created;
}
