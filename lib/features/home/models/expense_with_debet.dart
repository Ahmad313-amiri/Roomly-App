import '../presentation/widgets/debet.dart';

class ExpenseWithDebts {
  final String id;
  final String groupId;
  final String description;
  final double amount;
  final DateTime date;
  final String payerId;
  final List<Debt> debts;
  final String groupKey;

  ExpenseWithDebts({
    required this.id,
    required this.groupId,
    required this.description,
    required this.amount,
    required this.date,
    required this.payerId,
    required this.debts,
    required this.groupKey,
  });
}
