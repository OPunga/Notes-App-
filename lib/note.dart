class Note {
  final int? id;
  final String content;

  Note({
    this.id,
    required this.content,
  });

//fromMap
  factory Note.fromMap(Map<String, dynamic> map) => Note(
    id: map['id'] as int?,
    content: map['content'] as String,
  );

//toMap
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'content': content,
    };
    // Exclude 'id' if null to avoid constraint violation on insert
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}