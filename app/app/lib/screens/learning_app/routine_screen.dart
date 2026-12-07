import 'package:flutter/material.dart';
import '../../models/schedule_models.dart';
import '../../routes/app_routes.dart';
import '../../services/notification_sync_service.dart';
import '../../services/schedule_database.dart';
import '../../widgets/pecs_card_widget.dart';

class DailyScheduleScreen extends StatefulWidget {
  final DateTime? scheduleDate;

  const DailyScheduleScreen({super.key, this.scheduleDate});

  @override
  State<DailyScheduleScreen> createState() => _DailyScheduleScreenState();
}

class _DailyScheduleScreenState extends State<DailyScheduleScreen> {
  late final DateTime _scheduleDate;
  DailySchedule? _dailySchedule;
  List<DailyScheduleItem> _items = [];
  int _totalRewardPoints = 0;
  bool _parentMode = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _scheduleDate = widget.scheduleDate ?? DateTime.now();
    _refreshSchedule();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _refreshSchedule() async {
    await ScheduleDatabase.instance
        .syncTemplateItemsToDailySchedule(_scheduleDate);
    final schedule =
        await ScheduleDatabase.instance.ensureDailySchedule(_scheduleDate);

    final now = DateTime.now();
    if (_isSameDay(_scheduleDate, now)) {
      final currentMinutes = now.hour * 60 + now.minute;
      await ScheduleDatabase.instance.markExpiredItems(
        dailyScheduleId: schedule.id,
        currentMinutes: currentMinutes,
      );
    }

    final items = await ScheduleDatabase.instance.getDailyItems(schedule.id);
    final points = await ScheduleDatabase.instance.getTotalRewardPoints();

    await NotificationSyncService.instance.syncDailyNotifications(
      scheduleDate: _scheduleDate,
      items: items,
    );

    if (!mounted) return;
    setState(() {
      _dailySchedule = schedule;
      _items = items;
      _totalRewardPoints = points;
      _loading = false;
    });
  }

  Future<void> _markCompleted(DailyScheduleItem item) async {
    final schedule = _dailySchedule;
    if (schedule == null) return;

    final earnedPoint =
        await ScheduleDatabase.instance.completeItemAndCheckReward(
      dailyScheduleId: schedule.id,
      itemId: item.id,
    );

    await _refreshSchedule();

    if (earnedPoint && mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Ügyes vagy! ⭐', textAlign: TextAlign.center),
          content: const Text(
            'Minden mai tevékenységet megcsináltál, szereztél 1 jutalompontot!',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Szuper!'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _applyDelay({
    required DailyScheduleItem item,
    required int delayMinutes,
    required bool cascadeFollowing,
  }) async {
    final schedule = _dailySchedule;
    if (schedule == null) return;

    await ScheduleDatabase.instance.delayDailyItem(
      dailyScheduleId: schedule.id,
      itemId: item.id,
      delayMinutes: delayMinutes,
      cascadeFollowing: cascadeFollowing,
    );

    await _refreshSchedule();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cascadeFollowing
                ? '+$delayMinutes perc csúsztatás alkalmazva erre és a későbbi elemekre.'
                : '+$delayMinutes perc csúsztatás alkalmazva: ${item.title}.',
          ),
        ),
      );
    }
  }

  Future<void> _skipItem(DailyScheduleItem item) async {
    await ScheduleDatabase.instance.skipDailyItem(item.id);
    await _refreshSchedule();
  }

  Future<void> _resetToday() async {
    final schedule = _dailySchedule;
    if (schedule == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nap alaphelyzetbe állítása'),
        content: const Text(
          'Minden mai tevékenység visszaáll függőben lévő állapotra és az eredeti kezdési időpontra. Folytatod?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Mégse'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Alaphelyzet'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ScheduleDatabase.instance.resetDailySchedule(schedule.id);
    await _refreshSchedule();
  }

  void _openParentItemActions(DailyScheduleItem item) {
    bool cascadeFollowing = true;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${item.title} (${_formatTime(item.effectiveStartMinutes)})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Későbbi tevékenységek is csússzanak'),
                value: cascadeFollowing,
                onChanged: (val) => setSheetState(() => cascadeFollowing = val),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _applyDelay(
                          item: item,
                          delayMinutes: 10,
                          cascadeFollowing: cascadeFollowing,
                        );
                      },
                      icon: const Icon(Icons.schedule),
                      label: const Text('+10 perc'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _applyDelay(
                          item: item,
                          delayMinutes: 15,
                          cascadeFollowing: cascadeFollowing,
                        );
                      },
                      icon: const Icon(Icons.schedule),
                      label: const Text('+15 perc'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _skipItem(item);
                },
                icon: const Icon(Icons.skip_next),
                label: const Text('Kihagyás mára'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleParentMode() {
    if (_parentMode) {
      setState(() => _parentMode = false);
      return;
    }

    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Szülői vezérlés'),
        content: const Text(
          'Bekapcsolod a napközbeni szülői módosításokat (csúsztatás, kihagyás, alaphelyzet)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Mégse'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Bekapcsolás'),
          ),
        ],
      ),
    ).then((ok) {
      if (ok == true && mounted) {
        setState(() => _parentMode = true);
      }
    });
  }

  String _formatTime(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final nextIndex =
        _items.indexWhere((e) => e.status == DailyItemStatus.pending);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text('Mai napirend'),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Összesített jutalompont jelvény
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Chip(
              avatar: const Icon(Icons.star, color: Colors.amber, size: 18),
              label: Text('$_totalRewardPoints'),
            ),
          ),
          if (_parentMode)
            IconButton(
              tooltip: 'Nap alaphelyzetbe állítása',
              onPressed: _resetToday,
              icon: const Icon(Icons.refresh),
            ),
          IconButton(
            tooltip: _parentMode ? 'Gyermek nézet' : 'Szülői vezérlés',
            onPressed: _toggleParentMode,
            icon: Icon(_parentMode ? Icons.lock_open : Icons.lock_outline),
          ),
        ],
      ),
      body: _items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'A mai napirend még üres.',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Állíts össze egy sablont a szülői szerkesztőben, majd állítsd vissza a napot.',
                      textAlign: TextAlign.center,
                    ),
                    if (_parentMode) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () async {
                          await Navigator.pushNamed(
                              context, AppRoutes.scheduleEditor);
                          await _resetToday();
                        },
                        icon: const Icon(Icons.edit_calendar),
                        label: const Text('Napirend szerkesztése'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = _items[index];
                final isCurrentFocus = index == nextIndex;
                final isDone = item.status == DailyItemStatus.completed;
                final isSkipped = item.status == DailyItemStatus.skipped;
                final isExpired = item.status == DailyItemStatus.expired;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isCurrentFocus
                          ? Theme.of(context).colorScheme.primary
                          : isExpired
                              ? Colors.orange.shade200
                              : Colors.grey.shade200,
                      width: isCurrentFocus ? 2.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Opacity(
                        opacity: isDone || isSkipped ? 0.45 : 1.0,
                        child: PecsCardWidget(
                          cardType: item.cardType,
                          cardRef: item.cardRef,
                          size: isCurrentFocus ? 104 : 84,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isCurrentFocus)
                              _StatusBadge(
                                label: 'Most következik',
                                bgColor: Colors.blue.shade50,
                                textColor:
                                    Theme.of(context).colorScheme.primary,
                              ),
                            if (isExpired)
                              _StatusBadge(
                                label: 'Időpontja elmúlt',
                                bgColor: Colors.orange.shade50,
                                textColor: Colors.orange.shade800,
                              ),
                            Text(
                              item.title,
                              style: TextStyle(
                                fontSize: isCurrentFocus ? 22 : 18,
                                fontWeight: FontWeight.bold,
                                decoration:
                                    isDone ? TextDecoration.lineThrough : null,
                                color: isDone || isSkipped
                                    ? Colors.grey
                                    : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isSkipped
                                  ? 'Ma kihagyva'
                                  : _formatTime(item.effectiveStartMinutes),
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_parentMode && !isDone && !isSkipped)
                        IconButton(
                          tooltip: 'Csúsztatás / kihagyás',
                          onPressed: () => _openParentItemActions(item),
                          icon: const Icon(Icons.tune),
                        ),
                      if (!isSkipped)
                        IconButton.filledTonal(
                          iconSize: 32,
                          onPressed: isDone ? null : () => _markCompleted(item),
                          icon: Icon(
                            isDone
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: isDone ? Colors.green : Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const _StatusBadge({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}