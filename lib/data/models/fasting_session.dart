/// Supported intermittent fasting plans.
enum FastingPlan {
  f12_12('12:12', 12, 'Einsteiger-Fasten (12h Fasten / 12h Essen)'),
  f14_10('14:10', 14, 'Sanftes Intervallfasten (14h Fasten / 10h Essen)'),
  f16_8('16:8', 16, 'Klassiker (16h Fasten / 8h Essen)'),
  f18_6('18:6', 18, 'Fortgeschritten (18h Fasten / 6h Essen)'),
  f20_4('20:4', 20, 'Intensiv / Warrior (20h Fasten / 4h Essen)');

  final String label;
  final int fastingHours;
  final String description;

  const FastingPlan(this.label, this.fastingHours, this.description);

  int get eatingHours => 24 - fastingHours;
}

/// Metabolic phase reached during an active fasting session.
class FastingPhaseInfo {
  final String title;
  final String description;
  final int startHour;

  const FastingPhaseInfo({
    required this.title,
    required this.description,
    required this.startHour,
  });

  static FastingPhaseInfo forElapsed(Duration elapsed) {
    final hours = elapsed.inMinutes / 60.0;
    if (hours < 4) {
      return const FastingPhaseInfo(
        title: 'Verdauungsphase',
        description: 'Dein Körper verarbeitet die letzte Mahlzeit.',
        startHour: 0,
      );
    } else if (hours < 12) {
      return const FastingPhaseInfo(
        title: 'Blutzucker stabilisiert sich',
        description: 'Der Insulinspiegel sinkt, Glykogenspeicher werden genutzt.',
        startHour: 4,
      );
    } else if (hours < 16) {
      return const FastingPhaseInfo(
        title: 'Fettverbrennung aktiv',
        description: 'Dein Stoffwechsel schaltet verstärkt auf Fettreserven um.',
        startHour: 12,
      );
    } else {
      return const FastingPhaseInfo(
        title: 'Autophagie & Zellreinigung',
        description: 'Zellerneuerung und tiefere Ketose werden angeregt.',
        startHour: 16,
      );
    }
  }
}

/// Represents a single active or completed fasting session.
class FastingSession {
  final String id;
  final FastingPlan plan;
  final DateTime startTime;
  final DateTime? endTime;
  final int targetHours;

  const FastingSession({
    required this.id,
    required this.plan,
    required this.startTime,
    this.endTime,
    required this.targetHours,
  });

  bool get isActive => endTime == null;

  DateTime get targetEndTime => startTime.add(Duration(hours: targetHours));

  Duration elapsed([DateTime? now]) {
    final ref = endTime ?? now ?? DateTime.now();
    final diff = ref.difference(startTime);
    return diff.isNegative ? Duration.zero : diff;
  }

  Duration remaining([DateTime? now]) {
    final target = Duration(hours: targetHours);
    final diff = target - elapsed(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  double progress([DateTime? now]) {
    final totalSeconds = targetHours * 3600;
    if (totalSeconds <= 0) return 1.0;
    return (elapsed(now).inSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  bool get goalReached => elapsed().inHours >= targetHours;

  FastingSession copyWith({DateTime? endTime}) {
    return FastingSession(
      id: id,
      plan: plan,
      startTime: startTime,
      endTime: endTime ?? this.endTime,
      targetHours: targetHours,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'plan': plan.name,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime?.toIso8601String(),
    'targetHours': targetHours,
  };

  factory FastingSession.fromJson(Map<String, dynamic> json) {
    final planName = json['plan'] as String? ?? 'f16_8';
    final plan = FastingPlan.values.firstWhere(
      (p) => p.name == planName,
      orElse: () => FastingPlan.f16_8,
    );
    return FastingSession(
      id: json['id'] as String,
      plan: plan,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.tryParse(json['endTime'] as String)
          : null,
      targetHours: (json['targetHours'] as num?)?.toInt() ?? plan.fastingHours,
    );
  }
}
