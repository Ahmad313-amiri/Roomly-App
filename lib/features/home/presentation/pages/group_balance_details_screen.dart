
// ==========================================================
// Detail Screen
// ==========================================================
import 'package:flutter/material.dart';

class GroupBalanceDetailScreen extends StatelessWidget {
  final String groupId;
  final String groupName;
  final Map<String, double> netBalances;
  final String Function(String userId) getDisplayName;

  const GroupBalanceDetailScreen({
    Key? key,
    required this.groupId,
    required this.groupName,
    required this.netBalances,
    required this.getDisplayName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final entries = netBalances.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(groupName, overflow: TextOverflow.ellipsis),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: entries.isEmpty
          ? const Center(child: Text('All settled up!'))
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: entries.length,
        itemBuilder: (ctx, index) {
          final entry = entries[index];
          final name = getDisplayName(entry.key);
          final amount = entry.value.abs().toStringAsFixed(2);
          final isOwes = entry.value > 0;

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isOwes ? Colors.red.shade50 : Colors.green.shade50,
                child: Icon(
                  isOwes ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isOwes ? Colors.red.shade700 : Colors.green.shade700,
                ),
              ),
              title: Text(name, overflow: TextOverflow.ellipsis, softWrap: true),
              trailing: Text(
                isOwes ? 'owes \$$amount' : 'is owed \$$amount',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isOwes ? Colors.red.shade700 : Colors.green.shade700,
                  fontSize: 16,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
