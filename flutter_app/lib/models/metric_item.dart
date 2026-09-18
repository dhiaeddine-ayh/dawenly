class MetricDayEntry {
  final String entryDate;
  final double value;

  MetricDayEntry({required this.entryDate, required this.value});

  factory MetricDayEntry.fromJson(Map<String, dynamic> json) {
    return MetricDayEntry(
      entryDate: json['entry_date']?.toString() ?? '',
      value: (json['value'] is num)
          ? (json['value'] as num).toDouble()
          : (double.tryParse(json['value']?.toString() ?? '0') ?? 0.0),
    );
  }

  Map<String, dynamic> toJson() => {
        'entry_date': entryDate,
        'value': value,
      };
}

class MetricStats {
  final double? today;
  final double weekTotal;
  final double weekAvg;
  final double monthTotal;
  final List<MetricDayEntry> last7;
  final List<String> sparkDays;

  MetricStats({
    this.today,
    this.weekTotal = 0.0,
    this.weekAvg = 0.0,
    this.monthTotal = 0.0,
    this.last7 = const [],
    this.sparkDays = const [],
  });

  factory MetricStats.fromJson(Map<String, dynamic> json) {
    final rawLast7 = json['last7'] as List? ?? [];
    final rawSparkDays = json['spark_days'] as List? ?? [];

    return MetricStats(
      today: json['today'] != null
          ? ((json['today'] is num)
              ? (json['today'] as num).toDouble()
              : double.tryParse(json['today'].toString()))
          : null,
      weekTotal: (json['week_total'] is num)
          ? (json['week_total'] as num).toDouble()
          : (double.tryParse(json['week_total']?.toString() ?? '0') ?? 0.0),
      weekAvg: (json['week_avg'] is num)
          ? (json['week_avg'] as num).toDouble()
          : (double.tryParse(json['week_avg']?.toString() ?? '0') ?? 0.0),
      monthTotal: (json['month_total'] is num)
          ? (json['month_total'] as num).toDouble()
          : (double.tryParse(json['month_total']?.toString() ?? '0') ?? 0.0),
      last7: rawLast7.map((e) => MetricDayEntry.fromJson(Map<String, dynamic>.from(e))).toList(),
      sparkDays: rawSparkDays.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'today': today,
        'week_total': weekTotal,
        'week_avg': weekAvg,
        'month_total': monthTotal,
        'last7': last7.map((e) => e.toJson()).toList(),
        'spark_days': sparkDays,
      };
}

class MetricItemModel {
  final int id;
  final String title;
  final String? unit;
  final String? emoji;
  final double? dailyTarget;
  final MetricStats stats;

  MetricItemModel({
    required this.id,
    required this.title,
    this.unit,
    this.emoji,
    this.dailyTarget,
    MetricStats? stats,
  }) : stats = stats ?? MetricStats();

  factory MetricItemModel.fromJson(Map<String, dynamic> json) {
    return MetricItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title']?.toString() ?? '',
      unit: json['unit']?.toString(),
      emoji: json['emoji']?.toString(),
      dailyTarget: json['daily_target'] != null
          ? ((json['daily_target'] is num)
              ? (json['daily_target'] as num).toDouble()
              : double.tryParse(json['daily_target'].toString()))
          : null,
      stats: json['stats'] is Map<String, dynamic>
          ? MetricStats.fromJson(Map<String, dynamic>.from(json['stats']))
          : (json['stats'] is Map
              ? MetricStats.fromJson(Map<String, dynamic>.from(json['stats']))
              : MetricStats()),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'unit': unit,
        'emoji': emoji,
        'daily_target': dailyTarget,
        'stats': stats.toJson(),
      };
}

class MetricLogEntryModel {
  final int id;
  final String entryDate;
  final double value;
  final String? note;

  MetricLogEntryModel({
    required this.id,
    required this.entryDate,
    required this.value,
    this.note,
  });

  factory MetricLogEntryModel.fromJson(Map<String, dynamic> json) {
    return MetricLogEntryModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      entryDate: json['entry_date']?.toString() ?? '',
      value: (json['value'] is num)
          ? (json['value'] as num).toDouble()
          : (double.tryParse(json['value']?.toString() ?? '0') ?? 0.0),
      note: json['note']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'entry_date': entryDate,
        'value': value,
        'note': note,
      };
}
