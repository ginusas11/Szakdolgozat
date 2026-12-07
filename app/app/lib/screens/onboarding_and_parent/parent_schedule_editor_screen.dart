import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../models/schedule_models.dart';
import '../../routes/app_routes.dart';
import '../../services/notification_sync_service.dart';
import '../../services/pecs_media_service.dart';
import '../../services/schedule_database.dart';
import '../../widgets/pecs_card_widget.dart';

class ParentScheduleEditorScreen extends StatefulWidget {
  const ParentScheduleEditorScreen({super.key});

  @override
  State<ParentScheduleEditorScreen> createState() =>
      _ParentScheduleEditorScreenState();
}

class _ParentScheduleEditorScreenState
    extends State<ParentScheduleEditorScreen> {
  final _uuid = const Uuid();
  List<ScheduleTemplate> _templates = [];
  ScheduleTemplate? _selectedTemplate;
  List<TemplateItem> _items = [];
  bool _notificationsEnabled = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final enabled =
        await NotificationSyncService.instance.areNotificationsEnabled();
    final db = await ScheduleDatabase.instance.database;

    var rows = await db.query(
      'schedule_templates',
      where: 'sync_status != ?',
      whereArgs: [SyncStatus.pendingDelete.dbValue],
      orderBy: 'created_at ASC',
    );

    // Ha még nincs egyetlen sablon sem, létrehozzuk az alapértelmezettet
    if (rows.isEmpty) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final defaultTemplate = ScheduleTemplate(
        id: _uuid.v4(),
        name: 'Hétköznapi',
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
      await db.insert('schedule_templates', defaultTemplate.toMap());
      rows = [defaultTemplate.toMap()];
    }

    final templates = rows.map(ScheduleTemplate.fromMap).toList();
    final activeOrFirst = templates.firstWhere(
      (t) => t.isActive,
      orElse: () => templates.first,
    );

    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
      _templates = templates;
      _selectedTemplate = activeOrFirst;
    });

    await _loadItemsForTemplate(activeOrFirst.id);
  }

  Future<void> _loadItemsForTemplate(String templateId) async {
    final db = await ScheduleDatabase.instance.database;
    final rows = await db.query(
      'template_items',
      where: 'template_id = ? AND sync_status != ?',
      whereArgs: [templateId, SyncStatus.pendingDelete.dbValue],
      orderBy: 'sort_order ASC, start_minutes ASC',
    );
    if (!mounted) return;
    setState(() {
      _items = rows.map(TemplateItem.fromMap).toList();
      _loading = false;
    });
  }

  Future<void> _syncTodayIfSelectedActive() async {
    if (_selectedTemplate?.isActive != true) return;
    final today = DateTime.now();
    await ScheduleDatabase.instance.syncTemplateItemsToDailySchedule(today);
    final todaySchedule =
        await ScheduleDatabase.instance.ensureDailySchedule(today);
    final todayItems =
        await ScheduleDatabase.instance.getDailyItems(todaySchedule.id);
    await NotificationSyncService.instance.syncDailyNotifications(
      scheduleDate: today,
      items: todayItems,
    );
  }

  Future<void> _setActiveTemplate(ScheduleTemplate template) async {
    final db = await ScheduleDatabase.instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      await txn.update(
        'schedule_templates',
        {
          'is_active': 0,
          'updated_at': now,
          'sync_status': SyncStatus.pendingUpload.dbValue,
        },
      );
      await txn.update(
        'schedule_templates',
        {
          'is_active': 1,
          'updated_at': now,
          'sync_status': SyncStatus.pendingUpload.dbValue,
        },
        where: 'id = ?',
        whereArgs: [template.id],
      );
    });

    final today = DateTime.now();
    await ScheduleDatabase.instance.syncTemplateItemsToDailySchedule(today);
    final todaySchedule =
        await ScheduleDatabase.instance.ensureDailySchedule(today);
    final todayItems =
        await ScheduleDatabase.instance.getDailyItems(todaySchedule.id);
    await NotificationSyncService.instance.syncDailyNotifications(
      scheduleDate: today,
      items: todayItems,
    );

    await _initData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Aktív napirend: ${template.name}')),
      );
    }
  }

  Future<void> _createNewTemplateDialog() async {
    final controller = TextEditingController();
    final created = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Új napirend sablon'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'pl. Hétvégi, Speciális',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mégse'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Létrehozás'),
          ),
        ],
      ),
    );

    if (created == null || created.isEmpty) return;

    final db = await ScheduleDatabase.instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final newTemplate = ScheduleTemplate(
      id: _uuid.v4(),
      name: created,
      isActive: false,
      createdAt: now,
      updatedAt: now,
    );
    await db.insert('schedule_templates', newTemplate.toMap());
    await _initData();
  }

  Future<void> _openItemEditor({TemplateItem? existing}) async {
    if (_selectedTemplate == null) return;

    final result = await showModalBottomSheet<TemplateItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _TemplateItemEditorSheet(
        templateId: _selectedTemplate!.id,
        sortOrder: existing?.sortOrder ?? _items.length,
        existing: existing,
      ),
    );

    if (result == null) return;

    final db = await ScheduleDatabase.instance.database;
    await db.insert(
      'template_items',
      result.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _syncTodayIfSelectedActive();
    await _loadItemsForTemplate(_selectedTemplate!.id);
  }

  Future<void> _deleteItem(TemplateItem item) async {
    final db = await ScheduleDatabase.instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      'template_items',
      {
        'updated_at': now,
        'sync_status': SyncStatus.pendingDelete.dbValue,
      },
      where: 'id = ?',
      whereArgs: [item.id],
    );
    await _syncTodayIfSelectedActive();
    if (_selectedTemplate != null) {
      await _loadItemsForTemplate(_selectedTemplate!.id);
    }
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final updated = List<TemplateItem>.from(_items);
    final moved = updated.removeAt(oldIndex);
    updated.insert(newIndex, moved);

    setState(() => _items = updated);

    final db = await ScheduleDatabase.instance.database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = db.batch();
    for (int i = 0; i < updated.length; i++) {
      batch.update(
        'template_items',
        {
          'sort_order': i,
          'updated_at': now,
          'sync_status': SyncStatus.pendingUpload.dbValue,
        },
        where: 'id = ?',
        whereArgs: [updated[i].id],
      );
    }
    await batch.commit(noResult: true);
    await _syncTodayIfSelectedActive();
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Napirend és PECS szerkesztő'),
        actions: [
          IconButton(
            tooltip: 'Új sablon',
            onPressed: _createNewTemplateDialog,
            icon: const Icon(Icons.playlist_add),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openItemEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Új tevékenység'),
      ),
      body: Column(
        children: [
          if (!_notificationsEnabled)
            Material(
              color: Colors.amber.shade100,
              child: InkWell(
                onTap: () async {
                  await Navigator.pushNamed(context, AppRoutes.settings);
                  final enabled = await NotificationSyncService.instance
                      .areNotificationsEnabled();
                  if (!mounted) return;
                  setState(() => _notificationsEnabled = enabled);
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.notifications_off_outlined,
                          color: Colors.black87),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Az értesítések le vannak tiltva az eszközön – koppints a Beállításokhoz.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: Colors.black87),
                    ],
                  ),
                ),
              ),
            ),

          // Sablonválasztó sáv
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _templates.map((tpl) {
                        final selected = tpl.id == _selectedTemplate?.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              tpl.isActive ? '${tpl.name} (Aktív)' : tpl.name,
                            ),
                            selected: selected,
                            onSelected: (_) {
                              setState(() => _selectedTemplate = tpl);
                              _loadItemsForTemplate(tpl.id);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                if (_selectedTemplate != null && !_selectedTemplate!.isActive)
                  TextButton(
                    onPressed: () => _setActiveTemplate(_selectedTemplate!),
                    child: const Text('Aktiválás'),
                  ),
              ],
            ),
          ),

          const Divider(),

          // Átrendezhető tevékenységlista
          Expanded(
            child: _items.isEmpty
                ? const Center(
                    child: Text(
                      'Még nincs tevékenység ebben a sablonban.\nKoppints az „Új tevékenység” gombra!',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: _items.length,
                    onReorder: _onReorder,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Card(
                        key: ValueKey(item.id),
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          leading: PecsCardWidget(
                            cardType: item.cardType,
                            cardRef: item.cardRef,
                            size: 56,
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${_formatTime(item.startMinutes)} • Értesítés: ${item.notifyBeforeMinutes} perccel előtte',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _openItemEditor(existing: item),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _deleteItem(item),
                              ),
                              const Icon(Icons.drag_handle),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _TemplateItemEditorSheet extends StatefulWidget {
  final String templateId;
  final int sortOrder;
  final TemplateItem? existing;

  const _TemplateItemEditorSheet({
    required this.templateId,
    required this.sortOrder,
    this.existing,
  });

  @override
  State<_TemplateItemEditorSheet> createState() =>
      _TemplateItemEditorSheetState();
}

class _TemplateItemEditorSheetState extends State<_TemplateItemEditorSheet> {
  final _uuid = const Uuid();
  late TextEditingController _titleController;
  late TimeOfDay _selectedTime;
  late int _notifyBefore;
  late PecsCardType _cardType;
  late String _cardRef;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? 'Fogmosás');
    _selectedTime = e != null
        ? TimeOfDay(hour: e.startMinutes ~/ 60, minute: e.startMinutes % 60)
        : const TimeOfDay(hour: 8, minute: 0);
    _notifyBefore = e?.notifyBeforeMinutes ?? 10;
    _cardType = e?.cardType ?? PecsCardType.preset;
    _cardRef = e?.cardRef ?? 'brush_teeth';
  }

  Future<void> _pickCustomImage(ImageSource source) async {
    final path =
        await PecsMediaService.instance.pickAndSaveCustomPhoto(source: source);
    if (path != null && mounted) {
      setState(() {
        _cardType = PecsCardType.customPhoto;
        _cardRef = path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null
                  ? 'Új tevékenység felvétele'
                  : 'Tevékenység szerkesztése',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // Előnézeti PECS-kártya + saját fotó gombok
            Row(
              children: [
                PecsCardWidget(
                  cardType: _cardType,
                  cardRef: _cardRef,
                  size: 84,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            _pickCustomImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Saját kép (Galéria)'),
                      ),
                      const SizedBox(height: 6),
                      OutlinedButton.icon(
                        onPressed: () => _pickCustomImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Fotó készítése'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Beépített PECS-kártya választó
            const Text('Vagy válassz beépített rajzot:'),
            const SizedBox(height: 6),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: PecsMediaService.presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final preset = PecsMediaService.presets[idx];
                  final isSelected = _cardType == PecsCardType.preset &&
                      _cardRef == preset.key;
                  return ChoiceChip(
                    label: Text(preset.defaultLabelHu),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _cardType = PecsCardType.preset;
                        _cardRef = preset.key;
                        if (_titleController.text.trim().isEmpty ||
                            PecsMediaService.presets.any((p) =>
                                p.defaultLabelHu ==
                                _titleController.text.trim())) {
                          _titleController.text = preset.defaultLabelHu;
                        }
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Tevékenység neve',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),

            // Kezdési időpont (24 órás formátum)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Kezdési időpont'),
              trailing: FilledButton.tonal(
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _selectedTime,
                    builder: (ctx, child) => MediaQuery(
                      data: MediaQuery.of(ctx)
                          .copyWith(alwaysUse24HourFormat: true),
                      child: child!,
                    ),
                  );
                  if (picked != null && mounted) {
                    setState(() => _selectedTime = picked);
                  }
                },
                child: Text(
                  '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                ),
              ),
            ),

            // Értesítési időeltolás (X perc)
            Row(
              children: [
                const Expanded(child: Text('Értesítés előtte (perc):')),
                DropdownButton<int>(
                  value: _notifyBefore,
                  items: [0, 5, 10, 15, 20, 30]
                      .map((m) => DropdownMenuItem(
                            value: m,
                            child: Text(m == 0 ? 'Kezdéskor' : '$m perc'),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _notifyBefore = val);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final title = _titleController.text.trim();
                  if (title.isEmpty) return;
                  final now = DateTime.now().millisecondsSinceEpoch;
                  final startMins =
                      _selectedTime.hour * 60 + _selectedTime.minute;

                  Navigator.pop(
                    context,
                    TemplateItem(
                      id: widget.existing?.id ?? _uuid.v4(),
                      templateId: widget.templateId,
                      title: title,
                      sortOrder: widget.sortOrder,
                      startMinutes: startMins,
                      notifyBeforeMinutes: _notifyBefore,
                      cardType: _cardType,
                      cardRef: _cardRef,
                      updatedAt: now,
                    ),
                  );
                },
                child: const Text('Mentés'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}