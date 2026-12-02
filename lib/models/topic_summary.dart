/// Aggregated practice metrics for a single topic.
class TopicSummary {
  const TopicSummary({
    required this.name,
    required this.isCustom,
    required this.totalSolved,
    required this.easyCount,
    required this.mediumCount,
    required this.hardCount,
    required this.totalMinutes,
    required this.shareOfTotal,
  });

  final String name;
  final bool isCustom;
  final int totalSolved;
  final int easyCount;
  final int mediumCount;
  final int hardCount;
  final int totalMinutes;
  final double shareOfTotal;

  bool get isUntouched => totalSolved == 0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TopicSummary &&
        other.name == name &&
        other.isCustom == isCustom &&
        other.totalSolved == totalSolved &&
        other.easyCount == easyCount &&
        other.mediumCount == mediumCount &&
        other.hardCount == hardCount &&
        other.totalMinutes == totalMinutes &&
        other.shareOfTotal == shareOfTotal;
  }

  @override
  int get hashCode => Object.hash(
        name,
        isCustom,
        totalSolved,
        easyCount,
        mediumCount,
        hardCount,
        totalMinutes,
        shareOfTotal,
      );
}
