// Data returned by the Cholpon Academy API (`/api/v1`).

typedef Json = Map<String, dynamic>;

int _int(Object? value) => value is int ? value : int.tryParse('$value') ?? 0;

double _double(Object? value) => value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

DateTime? _date(Object? value) => value is String ? DateTime.tryParse(value)?.toLocal() : null;

List<T> _list<T>(Object? value, T Function(Json json) parse) =>
    value is List ? value.whereType<Map<String, dynamic>>().map(parse).toList() : <T>[];

/// A language, country or profession the student can pick.
class PathItem {
  const PathItem({
    required this.id,
    required this.name,
    this.code,
    this.nativeName,
    this.slug,
    this.description,
    this.imageUrl,
  });

  factory PathItem.fromJson(Json json) => PathItem(
        id: _int(json['id']),
        name: '${json['name'] ?? ''}',
        code: json['code'] as String?,
        nativeName: json['native_name'] as String?,
        slug: json['slug'] as String?,
        description: json['description'] as String?,
        imageUrl: json['image_url'] as String?,
      );

  final int id;
  final String name;
  final String? code;
  final String? nativeName;
  final String? slug;
  final String? description;
  final String? imageUrl;

}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.initials,
    required this.hasPath,
    this.language,
    this.country,
    this.profession,
  });

  factory AppUser.fromJson(Json json) {
    final path = json['path'];
    PathItem? item(String key) =>
        path is Map<String, dynamic> && path[key] is Map<String, dynamic> ? PathItem.fromJson(path[key] as Json) : null;

    return AppUser(
      id: _int(json['id']),
      name: '${json['name'] ?? ''}',
      email: '${json['email'] ?? ''}',
      initials: '${json['initials'] ?? '?'}',
      hasPath: json['has_path'] == true,
      language: item('language'),
      country: item('country'),
      profession: item('profession'),
    );
  }

  final int id;
  final String name;
  final String email;
  final String initials;
  final bool hasPath;
  final PathItem? language;
  final PathItem? country;
  final PathItem? profession;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get pathLabel => [language?.name, country?.name, profession?.name].whereType<String>().join(' · ');
}

class Catalog {
  const Catalog({required this.languages, required this.countries, required this.professions});

  factory Catalog.fromJson(Json json) => Catalog(
        languages: _list(json['languages'], PathItem.fromJson),
        countries: _list(json['countries'], PathItem.fromJson),
        professions: _list(json['professions'], PathItem.fromJson),
      );

  final List<PathItem> languages;
  final List<PathItem> countries;
  final List<PathItem> professions;
}

class Playback {
  const Playback({required this.type, required this.src});

  factory Playback.fromJson(Json json) => Playback(type: '${json['type']}', src: '${json['src']}');

  /// `video` plays in the app; `iframe` and `link` open the provider's player.
  final String type;
  final String src;

  bool get isNative => type == 'video';
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.isPreview,
    required this.isLocked,
    required this.isCompleted,
    this.playback,
  });

  factory Lesson.fromJson(Json json) => Lesson(
        id: _int(json['id']),
        title: '${json['title'] ?? ''}',
        description: json['description'] as String?,
        durationMinutes: json['duration_minutes'] == null ? null : _int(json['duration_minutes']),
        isPreview: json['is_preview'] == true,
        isLocked: json['is_locked'] == true,
        isCompleted: json['is_completed'] == true,
        playback: json['playback'] is Map<String, dynamic> ? Playback.fromJson(json['playback'] as Json) : null,
      );

  final int id;
  final String title;
  final String? description;
  final int? durationMinutes;
  final bool isPreview;
  final bool isLocked;
  final bool isCompleted;
  final Playback? playback;
}

class Course {
  const Course({
    required this.id,
    required this.slug,
    required this.title,
    required this.summary,
    required this.description,
    required this.price,
    required this.currency,
    required this.levelLabel,
    required this.lessonsCount,
    required this.completedLessonsCount,
    required this.progress,
    required this.isEnrolled,
    required this.lessons,
    this.language,
    this.country,
    this.profession,
    this.imageUrl,
    this.webUrl,
  });

  factory Course.fromJson(Json json) {
    PathItem? item(String key) => json[key] is Map<String, dynamic> ? PathItem.fromJson(json[key] as Json) : null;
    final level = json['level'];

    return Course(
      id: _int(json['id']),
      slug: '${json['slug'] ?? ''}',
      title: '${json['title'] ?? ''}',
      summary: json['summary'] as String?,
      description: json['description'] as String?,
      price: '${json['price'] ?? '0'}',
      currency: '${json['currency'] ?? 'USD'}',
      levelLabel: level is Map ? '${level['label'] ?? ''}' : '',
      lessonsCount: _int(json['lessons_count']),
      completedLessonsCount: _int(json['completed_lessons_count']),
      progress: _double(json['progress']).clamp(0, 1).toDouble(),
      isEnrolled: json['is_enrolled'] == true,
      lessons: _list(json['lessons'], Lesson.fromJson),
      language: item('language'),
      country: item('country'),
      profession: item('profession'),
      imageUrl: json['image_url'] as String?,
      webUrl: json['web_url'] as String?,
    );
  }

  final int id;
  final String slug;
  final String title;
  final String? summary;
  final String? description;
  final String price;
  final String currency;
  final String levelLabel;
  final int lessonsCount;
  final int completedLessonsCount;
  final double progress;
  final bool isEnrolled;
  final List<Lesson> lessons;
  final PathItem? language;
  final PathItem? country;
  final PathItem? profession;
  final String? imageUrl;
  final String? webUrl;

  String get pathLabel => [language?.name, country?.name, profession?.name].whereType<String>().join(' · ');

  int get totalMinutes => lessons.fold(0, (sum, lesson) => sum + (lesson.durationMinutes ?? 0));
}

class Order {
  const Order({
    required this.id,
    required this.reference,
    required this.courseTitle,
    required this.amount,
    required this.currency,
    required this.statusValue,
    required this.statusLabel,
    required this.canPay,
    this.courseSlug,
    this.paymeAmountSum,
    this.createdAt,
    this.paidAt,
  });

  factory Order.fromJson(Json json) {
    final course = json['course'] is Map ? json['course'] as Map : const {};
    final status = json['status'] is Map ? json['status'] as Map : const {};

    return Order(
      id: _int(json['id']),
      reference: '${json['reference'] ?? ''}',
      courseTitle: '${course['title'] ?? ''}',
      courseSlug: course['slug'] as String?,
      amount: '${json['amount'] ?? '0'}',
      currency: '${json['currency'] ?? 'USD'}',
      paymeAmountSum: json['payme_amount_sum'] == null ? null : _int(json['payme_amount_sum']),
      statusValue: '${status['value'] ?? ''}',
      statusLabel: '${status['label'] ?? ''}',
      canPay: json['can_pay'] == true,
      createdAt: _date(json['created_at']),
      paidAt: _date(json['paid_at']),
    );
  }

  final int id;
  final String reference;
  final String courseTitle;
  final String? courseSlug;
  final String amount;
  final String currency;
  final int? paymeAmountSum;
  final String statusValue;
  final String statusLabel;
  final bool canPay;
  final DateTime? createdAt;
  final DateTime? paidAt;

  bool get isPaid => statusValue == 'paid';

  bool get isPending => statusValue == 'pending';
}

class DayActivity {
  const DayActivity({required this.date, required this.lessons, required this.minutes});

  factory DayActivity.fromJson(Json json) => DayActivity(
        date: DateTime.tryParse('${json['date']}') ?? DateTime.now(),
        lessons: _int(json['lessons']),
        minutes: _int(json['minutes']),
      );

  final DateTime date;
  final int lessons;
  final int minutes;
}

class DashboardStats {
  const DashboardStats({
    required this.enrolledCourses,
    required this.completedLessons,
    required this.totalLessons,
    required this.learningMinutes,
    required this.streakDays,
    required this.pendingOrders,
    required this.weekMinutes,
  });

  factory DashboardStats.fromJson(Json json) => DashboardStats(
        enrolledCourses: _int(json['enrolled_courses']),
        completedLessons: _int(json['completed_lessons']),
        totalLessons: _int(json['total_lessons']),
        learningMinutes: _int(json['learning_minutes']),
        streakDays: _int(json['streak_days']),
        pendingOrders: _int(json['pending_orders']),
        weekMinutes: _int(json['week_minutes']),
      );

  final int enrolledCourses;
  final int completedLessons;
  final int totalLessons;
  final int learningMinutes;
  final int streakDays;
  final int pendingOrders;
  final int weekMinutes;
}

class Dashboard {
  const Dashboard({
    required this.user,
    required this.stats,
    required this.week,
    required this.enrolled,
    required this.recommended,
    this.continueCourse,
    this.continueLessonTitle,
  });

  factory Dashboard.fromJson(Json json) {
    final next = json['continue'];

    return Dashboard(
      user: AppUser.fromJson(json['user'] as Json),
      stats: DashboardStats.fromJson(json['stats'] as Json),
      week: _list(json['week'], DayActivity.fromJson),
      enrolled: _list(json['enrolled'], Course.fromJson),
      recommended: _list(json['recommended'], Course.fromJson),
      continueCourse: next is Map<String, dynamic> && next['course'] is Map<String, dynamic>
          ? Course.fromJson(next['course'] as Json)
          : null,
      continueLessonTitle: next is Map<String, dynamic> ? next['lesson_title'] as String? : null,
    );
  }

  final AppUser user;
  final DashboardStats stats;
  final List<DayActivity> week;
  final List<Course> enrolled;
  final List<Course> recommended;
  final Course? continueCourse;
  final String? continueLessonTitle;
}

class MentorMessage {
  const MentorMessage({required this.id, required this.body, this.adminReply, this.repliedAt, this.createdAt});

  factory MentorMessage.fromJson(Json json) => MentorMessage(
        id: _int(json['id']),
        body: '${json['body'] ?? ''}',
        adminReply: json['admin_reply'] as String?,
        repliedAt: _date(json['replied_at']),
        createdAt: _date(json['created_at']),
      );

  final int id;
  final String body;
  final String? adminReply;
  final DateTime? repliedAt;
  final DateTime? createdAt;
}
