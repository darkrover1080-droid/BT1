/// Model bài viết trả về từ API: { id, title, body }
class Post {
  final int id;
  final String title;
  final String body;

  const Post({required this.id, required this.title, required this.body});

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'title': title, 'body': body};
}

/// Thông tin sinh viên trả về khi đăng nhập / gọi /api/auth/me
class Student {
  final String mssv;
  final String fullName;
  final String className;

  const Student({
    required this.mssv,
    required this.fullName,
    required this.className,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      mssv: json['mssv']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      className: json['class_name']?.toString() ?? '',
    );
  }
}
