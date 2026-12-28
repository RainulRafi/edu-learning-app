class Course {
  Course.fromJson(Map<String, dynamic> json)
    : id = json['course']['id'] as String,
      title = json['course']['title'] as String,
      percent = (json['percent'] as num).toInt();

  final String id;
  final String title;
  final int percent;
}

class Lesson {
  Lesson.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      type = json['type'] as String,
      content = json['content'] as String?,
      isLocked = json['isLocked'] as bool;

  final String id;
  final String title;
  final String type;
  final String? content;
  final bool isLocked;
}
