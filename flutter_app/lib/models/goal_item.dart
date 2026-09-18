class GoalItemModel {
  final int id;
  final String title;
  final String? targetDate;
  final int progress; // 0 to 100
  final double current;
  final double? target;
  final String? unit;
  final String status; // 'active', 'completed', 'paused'
  final String? category;
  final String? resources;
  final String? note;
  final String? period;

  GoalItemModel({
    required this.id,
    required this.title,
    this.targetDate,
    this.progress = 0,
    this.current = 0.0,
    this.target,
    this.unit,
    this.status = 'active',
    this.category,
    this.resources,
    this.note,
    this.period,
  });

  factory GoalItemModel.fromJson(Map<String, dynamic> json) {
    final cur = (json['current'] is num)
        ? (json['current'] as num).toDouble()
        : (double.tryParse(json['current']?.toString() ?? '0') ?? 0.0);
    final tgt = (json['target'] is num)
        ? (json['target'] as num).toDouble()
        : double.tryParse(json['target']?.toString() ?? '');

    int prog = 0;
    if (json['progress'] != null) {
      prog = json['progress'] is int
          ? json['progress']
          : (int.tryParse(json['progress']?.toString() ?? '0') ?? 0);
    } else if (tgt != null && tgt > 0) {
      prog = ((cur / tgt) * 100).clamp(0, 100).round();
    }

    return GoalItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      targetDate: json['deadline']?.toString() ?? json['target_date']?.toString(),
      progress: prog,
      current: cur,
      target: tgt,
      unit: json['unit']?.toString(),
      status: json['status']?.toString() ?? 'active',
      category: json['category']?.toString(),
      resources: json['resources']?.toString(),
      note: json['note']?.toString(),
      period: json['period']?.toString(),
    );
  }

  bool get isCompleted => status == 'completed' || progress >= 100;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'current': current,
      'target': target,
      'unit': unit,
      'deadline': targetDate,
      'progress': progress,
      'status': status,
      'resources': resources,
      'note': note,
      'period': period,
    };
  }

  GoalItemModel copyWith({
    int? id,
    String? title,
    String? targetDate,
    int? progress,
    double? current,
    double? target,
    String? unit,
    String? status,
    String? category,
    String? resources,
    String? note,
    String? period,
  }) {
    return GoalItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      targetDate: targetDate ?? this.targetDate,
      progress: progress ?? this.progress,
      current: current ?? this.current,
      target: target ?? this.target,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      category: category ?? this.category,
      resources: resources ?? this.resources,
      note: note ?? this.note,
      period: period ?? this.period,
    );
  }
}

class GoalLogEntryModel {
  final int id;
  final String createdAt;
  final int goalId;
  final double? delta;
  final double? currentAfter;
  final String? note;

  GoalLogEntryModel({
    required this.id,
    required this.createdAt,
    required this.goalId,
    this.delta,
    this.currentAfter,
    this.note,
  });

  factory GoalLogEntryModel.fromJson(Map<String, dynamic> json) {
    return GoalLogEntryModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      createdAt: json['created_at']?.toString() ?? '',
      goalId: json['goal_id'] is int ? json['goal_id'] : int.tryParse(json['goal_id']?.toString() ?? '0') ?? 0,
      delta: json['delta'] != null ? (json['delta'] as num).toDouble() : null,
      currentAfter: json['current_after'] != null ? (json['current_after'] as num).toDouble() : null,
      note: json['note']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'created_at': createdAt,
      'goal_id': goalId,
      'delta': delta,
      'current_after': currentAfter,
      'note': note,
    };
  }
}
