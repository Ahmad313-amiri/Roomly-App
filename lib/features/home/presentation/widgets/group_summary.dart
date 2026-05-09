class GroupSummary {
  final String groupId;
  final String groupName;
  final double totalExpenses;
  final Map<String, double> netBalances;

  GroupSummary({
    required this.groupId,
    required this.groupName,
    required this.totalExpenses,
    required this.netBalances,
  });
}