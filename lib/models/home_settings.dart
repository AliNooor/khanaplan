enum Goal { lose, keep, gain }

extension GoalX on Goal {
  String get label => switch (this) { Goal.lose => 'Lose', Goal.keep => 'Keep', Goal.gain => 'Gain' };

  /// Daily calorie target for one person.
  int get calories => switch (this) { Goal.lose => 1700, Goal.keep => 2000, Goal.gain => 2400 };
}

/// Home details and reminder choices. Saved as one row in the settings table.
class HomeSettings {
  const HomeSettings({
    this.weeklyBudget = 7500,
    this.familySize = 4,
    this.goal = Goal.keep,
    this.maxTwice = true,
    this.avoidFoods = const [],
    this.reminderOn = false,
    this.reminderDay = DateTime.sunday,
    this.reminderHour = 19,
    this.reminderMinute = 0,
  });

  final int weeklyBudget; // Rs for the whole family
  final int familySize;
  final Goal goal;
  final bool maxTwice; // same dish at most 2 times a week
  final List<String> avoidFoods;
  final bool reminderOn;
  final int reminderDay; // 1 = Monday ... 7 = Sunday
  final int reminderHour;
  final int reminderMinute;

  int get maxUses => maxTwice ? 2 : 7;

  HomeSettings copyWith({
    int? weeklyBudget,
    int? familySize,
    Goal? goal,
    bool? maxTwice,
    List<String>? avoidFoods,
    bool? reminderOn,
    int? reminderDay,
    int? reminderHour,
    int? reminderMinute,
  }) =>
      HomeSettings(
        weeklyBudget: weeklyBudget ?? this.weeklyBudget,
        familySize: familySize ?? this.familySize,
        goal: goal ?? this.goal,
        maxTwice: maxTwice ?? this.maxTwice,
        avoidFoods: avoidFoods ?? this.avoidFoods,
        reminderOn: reminderOn ?? this.reminderOn,
        reminderDay: reminderDay ?? this.reminderDay,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
      );
}
