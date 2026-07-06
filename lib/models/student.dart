class Student {
  final String id;
  final String fullName;
  final String studentCode;
  final String email;
  final String? phone;
  final String? role;
  final String? classId;
  final String? className;
  final String? departmentName;

  Student({
    required this.id,
    required this.fullName,
    required this.studentCode,
    required this.email,
    this.phone,
    this.role,
    this.classId,
    this.className,
    this.departmentName,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    // Handling nested data structures from /auth/me or /students/{id}
    final Map<String, dynamic> root = json['data'] is Map ? json['data'] : json;
    final Map<String, dynamic> user = root['user'] is Map ? root['user'] : (root['student'] is Map ? root['student'] : root);
    
    // Sometimes student data is nested inside user object or vice versa
    final Map<String, dynamic> student = root['student'] is Map ? root['student'] : (user['student'] is Map ? user['student'] : user);

    return Student(
      id: (student['id'] ?? user['id'] ?? root['id'] ?? root['studentId'] ?? '').toString(),
      fullName: user['fullName'] ?? user['name'] ?? student['fullName'] ?? root['fullName'] ?? '',
      studentCode: student['studentCode'] ?? student['code'] ?? user['studentCode'] ?? user['code'] ?? root['studentCode'] ?? root['code'] ?? '',
      email: user['email'] ?? student['email'] ?? root['email'] ?? '',
      phone: user['phone'] ?? student['phone'] ?? root['phone'],
      role: user['role'] ?? root['role'] ?? 'STUDENT',
      classId: (student['classId'] ?? root['classId'] ?? student['class']?['id'] ?? root['class']?['id'])?.toString(),
      className: student['class']?['name'] ?? root['className'] ?? root['class']?['name'],
      departmentName: student['department']?['name'] ?? student['class']?['department']?['name'] ?? root['departmentName'],
    );
  }
}
