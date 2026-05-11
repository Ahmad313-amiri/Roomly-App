import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/util/app_logger.dart';
import '../../../../core/util/error_handler.dart';
import '../../../activity/presentation/activity_page.dart';
import '../../../activity/presentation/activity_widget.dart';
import '../../../activity/presentation/controller/activity_controller.dart';
import '../../../activity/domain/entity/activity.dart';
import '../../../groups/presentation/controller/group_controller.dart';
import '../widgets/owed_card.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  late GroupsController groupController;
  late ActivityController activityController;
  bool _dataFetchStarted = false;
  bool _groupsLoadError = false;
  bool _activitiesLoadError = false;

  @override
  void initState() {
    super.initState();
    groupController = Get.find<GroupsController>();
    if (!Get.isRegistered<ActivityController>()) {
      Get.put(ActivityController());
    }
    activityController = Get.find<ActivityController>();
    _startBackgroundFetch();
  }

  void _startBackgroundFetch() {
    if (_dataFetchStarted) return;
    _dataFetchStarted = true;

    groupController.fetchGroups(initialLoad: true).catchError((e) {
      if (mounted) setState(() => _groupsLoadError = true);
      AppLogger.e('Dashboard groups fetch error');
    });

    // fetchAllActivities
    activityController.fetchAllActivities(initialLoad: true).catchError((e) {
      if (mounted) setState(() => _activitiesLoadError = true);
      AppLogger.e('Dashboard activities fetch error');
    });
  }

  Future<void> _onRefresh() async {
    try {
      if (mounted) {
        setState(() {
          _groupsLoadError = false;
          _activitiesLoadError = false;
        });
      }
      await Future.wait([
        groupController.refreshGroups(),
        activityController.refreshAll(),
      ]);
      if (mounted) ErrorHandler.showSuccess('Refreshed', 'Dashboard updated');
    } catch (e) {
      AppLogger.e('Refresh error', e);
      ErrorHandler.handleError(
          'Refresh Failed', ErrorHandler.getUserFriendlyException(e));
    }
  }

  //  refresh
  Future<void> _reloadAfterReturn() async {
    if (!mounted) return;
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await activityController.fetchAllActivities(initialLoad: false);
  }

  String _formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Today';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) {
      final w = (diff.inDays / 7).floor();
      return '$w week${w > 1 ? 's' : ''} ago';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // ── Net Standing Card ──
            Obx(() {
              final owed = activityController.totalYouAreOwed.value;
              final owe = activityController.totalYouOwe.value;
              final net = owed - owe;
              final isLoading = activityController.isLoading.value &&
                  owed == 0 &&
                  owe == 0 &&
                  !_activitiesLoadError;

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF3B82F6),
                      Color(0xFF2563EB),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.2),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Text(
                          'TOTAL NET STANDING',
                          style: TextStyle(
                            color: Colors.grey[200],
                            fontSize: 12,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    /// Content
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _activitiesLoadError
                          ? const Text(
                        'Could not load balance',
                        key: ValueKey('error'),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      )

                          : isLoading
                          ? const ShimmerLine(
                        width: 120,
                        height: 28,
                      )

                          : owed == 0 && owe == 0
                          ? const Row(
                        key: ValueKey('settled'),
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.greenAccent,
                            size: 22,
                          ),

                          SizedBox(width: 8),

                          Text(
                            'All settled up',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      )

                          : Row(
                        key: const ValueKey('balance'),
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [

                          Text(
                            '${net >= 0 ? '+' : '-'}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: net >= 0
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                            ),
                          ),

                          Text(
                            '\$${net.abs().toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 32,
                              height: 1,
                              fontWeight: FontWeight.bold,
                              color: net >= 0
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),

            // ── Owed Cards ──
            Obx(() {
              final owed = activityController.totalYouAreOwed.value;
              final owe = activityController.totalYouOwe.value;
              final isLoading = activityController.isLoading.value &&
                  owed == 0 &&
                  owe == 0 &&
                  !_activitiesLoadError;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: isLoading
                          ? const ShimmerCard()
                          : OwedCard(
                        icon: Icons.north_east_outlined,
                        iconColor: Colors.green,
                        owedText: 'you are owed',
                        amount: owed.toStringAsFixed(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: isLoading
                          ? const ShimmerCard()
                          : OwedCard(
                        icon: Icons.south_west_rounded,
                        iconColor: Colors.red,
                        owedText: 'you owe',
                        amount: owe.toStringAsFixed(2),
                      ),
                    ),
                  ],
                ),
              );
            }),

            // ── Recent Activity Header ──
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Activity',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  GestureDetector(
                    onTap: () async {
                      // ActivityScreen بدون groupId = همه گروه‌ها
                      await Get.to(() => const ActivityScreen());
                      if (mounted) _reloadAfterReturn();
                    },
                    child: const Text(
                      'View all',
                      style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),

            // ── Recent Activity List ──
            Expanded(
              child: Obx(() {
                if (_activitiesLoadError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 48),
                        const SizedBox(height: 12),
                        const Text(
                          'Could not load activities',
                          style: TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                          onPressed: _onRefresh,
                        ),
                      ],
                    ),
                  );
                }

                if (activityController.isLoading.value &&
                    activityController.activities.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                final recent = activityController.activities.take(5).toList();

                if (recent.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          'No activity yet across your groups.',
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 15),
                        ),
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: recent.length,
                    itemBuilder: (context, index) {
                      final act = recent[index];
                      return GestureDetector(
                        onTap: () async {
                          final gId = act.groupId;
                          if (gId.isNotEmpty) {
                            await Get.toNamed('/group-details',
                                arguments: {'groupId': gId});
                            if (mounted) _reloadAfterReturn();
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ActivityCard(
                            icon: act.type == ActivityType.expense
                                ? Icons.receipt_long
                                : Icons.swap_horiz,
                            amount: act.amount ?? 0.0,
                            description: act.type == ActivityType.expense
                                ? (act.description ?? 'Expense')
                                : 'Settlement',
                            status: act.status ?? '',
                            time: _formatRelativeDate(act.date),
                            title: act.type == ActivityType.expense
                                ? (act.description ?? 'Expense')
                                : 'Settlement',
                            iconColor: act.type == ActivityType.expense
                                ? Colors.blue
                                : Colors.green,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

// ── Shimmer widgets ──
class ShimmerLine extends StatelessWidget {
  final double width;
  final double height;
  const ShimmerLine({super.key, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 40, width: 40, color: Colors.grey.shade300),
            const SizedBox(height: 8),
            Container(height: 12, width: 80, color: Colors.grey.shade300),
            const SizedBox(height: 4),
            Container(height: 20, width: 60, color: Colors.grey.shade300),
          ],
        ),
      ),
    );
  }
}