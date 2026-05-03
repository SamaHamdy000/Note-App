import 'package:floor/floor.dart';

@Entity(tableName: 'notes')
class Note {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final String content;
  final String? location;

  Note({
    this.id,
    required this.content,
    this.location,
  });
}
