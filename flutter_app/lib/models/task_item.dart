class TaskModel {
  final int id;
  final String title;
  final String? date;
  final String? time;
  final bool done;
  final String? note;
  final String? resources;
  final String? category;

  TaskModel({
    required this.id,
    required this.title,
    this.date,
    this.time,
    this.done = false,
    this.note,
    this.resources,
    this.category,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      date: json['date']?.toString() ?? json['due_date']?.toString(),
      time: json['time']?.toString() ?? json['due_time']?.toString(),
      done: json['done'] == 1 || json['done'] == true || json['status'] == 'done',
      note: json['note']?.toString(),
      resources: json['resources']?.toString(),
      category: json['category']?.toString(),
    );
  }

  bool get isCompleted => done;
  String? get dueDate => date;

  /// تحديد فئة المهمة بذكاء سواء كانت محددة يدوياً أو مستنتجة تلقائياً من الكلمات المفتاحية
  String get effectiveCategory {
    if (category != null && category!.trim().isNotEmpty) {
      final c = category!.trim().toLowerCase();
      if (c == 'تدوين' || c == 'note' || c == 'notes' || c == 'tadwin' || c == 'journal' || c == 'writing' || c == 'كتابة') {
        return 'note';
      }
      if (c == 'رياضة' || c == 'sport' || c == 'fitness' || c == 'gym' || c == 'جيم') {
        return 'sport';
      }
      if (c == 'برمجة' || c == 'code' || c == 'coding' || c == 'programming' || c == 'dev' ||
          c == 'online_study' || c == 'قراية اونلاين' || c == 'course' ||
          c == 'online_work' || c == 'عمل اونلاين' || c == 'work' || c == 'remote' || c == 'online') {
        return 'online';
      }
      return c;
    }
    final t = title.toLowerCase();
    if (t.contains('رياضة') ||
        t.contains('جيم') ||
        t.contains('gym') ||
        t.contains('تمرين') ||
        t.contains('تمارين') ||
        (t.contains('حديد') && !t.contains('تحديد')) ||
        t.contains('الحديد') ||
        t.contains('مشي') ||
        t.contains('جري') ||
        t.contains('ركض') ||
        t.contains('fitness') ||
        t.contains('workout') ||
        t.contains('عضلات') ||
        t.contains('سباحة') ||
        t.contains('تدريب') ||
        t.contains('كوتش') ||
        t.contains('كرة') ||
        t.contains('pushup') ||
        t.contains('squat')) {
      return 'sport';
    }
    if (t.contains('تدوين') ||
        t.contains('ملاحظة') ||
        t.contains('ملاحظات') ||
        t.contains('كتابة') ||
        t.contains('خواطر') ||
        t.contains('دفتر') ||
        t.contains('فكرة') ||
        t.contains('أفكار') ||
        t.contains('يوميات') ||
        t.contains('مذكرات') ||
        t.contains('تدوينات') ||
        t.contains('journal') ||
        t.contains('note') ||
        t.contains('diary') ||
        t.contains('writing')) {
      return 'note';
    }
    // البرمجة، الدراسة أونلاين، والعمل أونلاين (شاشة الحاسوب المنحنية)
    if (t.contains('برمج') ||
        t.contains('برمجة') ||
        t.contains('كود') ||
        t.contains('coding') ||
        t.contains('code') ||
        t.contains('developer') ||
        t.contains('تطوير') ||
        t.contains('flutter') ||
        t.contains('python') ||
        t.contains('dart') ||
        t.contains('javascript') ||
        t.contains('github') ||
        t.contains('api') ||
        t.contains('debug') ||
        t.contains('خوارزم') ||
        t.contains('أونلاين') ||
        t.contains('اونلاين') ||
        t.contains('online') ||
        t.contains('كورس') ||
        t.contains('دورة') ||
        t.contains('course') ||
        t.contains('webinar') ||
        t.contains('tutorial') ||
        t.contains('zoom') ||
        t.contains('زوم') ||
        t.contains('meet') ||
        t.contains('teams') ||
        t.contains('meeting') ||
        t.contains('اجتماع') ||
        t.contains('freelance') ||
        t.contains('فريلانس') ||
        t.contains('remote') ||
        t.contains('حاسوب') ||
        t.contains('كمبيوتر') ||
        t.contains('شاشة') ||
        t.contains('موقع') ||
        t.contains('ويب') ||
        t.contains('تصميم') ||
        t.contains('design') ||
        t.contains('ui') ||
        t.contains('ux') ||
        t.contains('deep work')) {
      return 'online';
    }
    if (t.contains('قراءة') ||
        t.contains('كتاب') ||
        t.contains('دراسة') ||
        t.contains('مراجعة') ||
        t.contains('امتحان') ||
        t.contains('درس') ||
        t.contains('تلخيص') ||
        t.contains('حفظ') ||
        t.contains('تعلم') ||
        t.contains('learn')) {
      return 'study';
    }
    if (t.contains('مالية') ||
        t.contains('فلوس') ||
        t.contains('شراء') ||
        t.contains('دفع') ||
        t.contains('فاتورة') ||
        t.contains('بنك') ||
        t.contains('راتب') ||
        t.contains('تسوق') ||
        t.contains('مصاريف')) {
      return 'finance';
    }
    if (t.contains('صحة') ||
        t.contains('دواء') ||
        t.contains('طبيب') ||
        t.contains('نوم') ||
        t.contains('ماء') ||
        t.contains('فيتامين')) {
      return 'health';
    }
    return 'general';
  }

  TaskModel copyWith({
    int? id,
    String? title,
    String? date,
    String? time,
    bool? done,
    String? note,
    String? resources,
    String? category,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      done: done ?? this.done,
      note: note ?? this.note,
      resources: resources ?? this.resources,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'due_date': date,
      'due_time': time,
      'done': done,
      'status': done ? 'done' : 'pending',
      'note': note,
      'resources': resources,
      'category': category,
    };
  }
}
