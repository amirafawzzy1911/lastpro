class Session {
  final String id;
  final String title;
  final String status;
  final bool isLiveServer;
  final String? instructorName;
  final String? roomName;
  final String startTime;
  final String endTime;
  final int attendanceCount;
  final String? classId;
  final String? className;
  final int? dayOfWeek;
  final String? qrToken;

  Session({
    required this.id,
    required this.title,
    required this.status,
    this.isLiveServer = false,
    this.instructorName,
    this.roomName,
    required this.startTime,
    required this.endTime,
    this.attendanceCount = 0,
    this.classId,
    this.className,
    this.dayOfWeek,
    this.qrToken,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> sessionData = json['session'] is Map ? json['session'] : json;
    
    final module = sessionData['module'] ?? {};
    final room = sessionData['room'] ?? {};
    final instructor = sessionData['instructor'] ?? sessionData['doctor'] ?? {};
    final classInfo = sessionData['class'] ?? {};
    
    String? getInstructorName() {
      if (instructor != null && instructor is Map) {
        final name = instructor['fullName'] ?? instructor['name'] ?? instructor['username'] ?? instructor['displayName'];
        if (name != null) return name.toString();
        if (instructor['user'] is Map) {
          return (instructor['user']['fullName'] ?? instructor['user']['name'])?.toString();
        }
      }
      return (instructor != null && instructor.toString() != 'null' && instructor is! Map) ? instructor.toString() : null;
    }

    return Session(
      id: (sessionData['id'] ?? json['sessionId'] ?? '').toString(),
      title: (module['name'] ?? sessionData['name'] ?? sessionData['title'] ?? 'Session').toString(),
      status: (json['status'] ?? sessionData['status'] ?? 'INACTIVE').toString().toUpperCase(),
      isLiveServer: json['isLive'] == true || json['status'] == 'ACTIVE',
      instructorName: getInstructorName(),
      roomName: (room['name'] ?? sessionData['location'] ?? sessionData['roomName'] ?? 'TBA').toString(),
      startTime: (sessionData['startTime'] ?? sessionData['start_time'] ?? '').toString(),
      endTime: (sessionData['endTime'] ?? sessionData['end_time'] ?? '').toString(),
      attendanceCount: json['_count']?['markedAttendances'] ?? json['attendanceCount'] ?? 0,
      classId: (sessionData['classId'] ?? sessionData['class_id'] ?? classInfo['id'])?.toString(),
      className: (classInfo['name'] ?? sessionData['className'] ?? 'Academic Class').toString(),
      dayOfWeek: sessionData['dayOfWeek'] is int ? sessionData['dayOfWeek'] : int.tryParse(sessionData['dayOfWeek']?.toString() ?? ''),
      qrToken: (json['qrToken'] ?? sessionData['qrToken'])?.toString(),
    );
  }

  // المحاضرة تعتبر لايف فقط إذا كانت الحالة ACTIVE وليست مغلقة أو منتهية
  bool get isLive => (status == 'ACTIVE' || isLiveServer) && status != 'CLOSED' && status != 'FINISHED';
}
