/// Progress toward today's daily problems goal.
class DailyGoalProgress {
  const DailyGoalProgress({
    required this.solvedToday,
    required this.goal,
  }) : assert(solvedToday >= 0),
       assert(goal >= 1);

  final int solvedToday;
  final int goal;

  bool get isGoalReached => solvedToday >= goal;

  int get remaining => isGoalReached ? 0 : goal - solvedToday;

  double get fraction => (solvedToday / goal).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DailyGoalProgress &&
        other.solvedToday == solvedToday &&
        other.goal == goal;
  }

  @override
  int get hashCode => Object.hash(solvedToday, goal);
}
