import 'dart:math';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../models/schedule_models.dart';

class ScheduleDatabase {
  static final ScheduleDatabase instance = ScheduleDatabase._();
  ScheduleDatabase._();

  static Database? _db;
  final _uuid = const Uuid();
  final _random = Random();

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pecs_schedule.db');

    _db = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE schedule_templates (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            is_active INTEGER NOT NULL DEFAULT 0 CHECK (is_active IN (0, 1)),
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            sync_status TEXT NOT NULL DEFAULT 'pending_upload'
              CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete'))
          )
        ''');

        await db.execute('''
          CREATE TABLE template_items (
            id TEXT PRIMARY KEY,
            template_id TEXT NOT NULL,
            title TEXT NOT NULL,
            sort_order INTEGER NOT NULL DEFAULT 0,
            start_minutes INTEGER NOT NULL CHECK (start_minutes >= 0 AND start_minutes < 1440),
            notify_before_minutes INTEGER NOT NULL DEFAULT 10 CHECK (notify_before_minutes >= 0),
            card_type TEXT NOT NULL DEFAULT 'preset'
              CHECK (card_type IN ('preset', 'customPhoto', 'fallback')),
            card_ref TEXT NOT NULL,
            cloud_image_url TEXT,
            audio_ref TEXT,
            updated_at INTEGER NOT NULL,
            sync_status TEXT NOT NULL DEFAULT 'pending_upload'
              CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete')),
            FOREIGN KEY (template_id) REFERENCES schedule_templates(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE daily_schedules (
            id TEXT PRIMARY KEY,
            schedule_date TEXT NOT NULL UNIQUE,
            source_template_id TEXT,
            reward_point_awarded INTEGER NOT NULL DEFAULT 0 CHECK (reward_point_awarded IN (0, 1)),
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            sync_status TEXT NOT NULL DEFAULT 'pending_upload'
              CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete')),
            FOREIGN KEY (source_template_id) REFERENCES schedule_templates(id) ON DELETE SET NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE daily_schedule_items (
            id TEXT PRIMARY KEY,
            daily_schedule_id TEXT NOT NULL,
            template_item_id TEXT,
            title TEXT NOT NULL,
            sort_order INTEGER NOT NULL DEFAULT 0,
            planned_start_minutes INTEGER NOT NULL CHECK (planned_start_minutes >= 0 AND planned_start_minutes < 1440),
            effective_start_minutes INTEGER NOT NULL CHECK (effective_start_minutes >= 0 AND effective_start_minutes < 1440),
            notify_before_minutes INTEGER NOT NULL DEFAULT 10 CHECK (notify_before_minutes >= 0),
            card_type TEXT NOT NULL DEFAULT 'preset'
              CHECK (card_type IN ('preset', 'customPhoto', 'fallback')),
            card_ref TEXT NOT NULL,
            cloud_image_url TEXT,
            audio_ref TEXT,
            status TEXT NOT NULL DEFAULT 'pending'
              CHECK (status IN ('pending', 'completed', 'skipped', 'expired')),
            notification_id INTEGER NOT NULL,
            completed_at INTEGER,
            updated_at INTEGER NOT NULL,
            sync_status TEXT NOT NULL DEFAULT 'pending_upload'
              CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete')),
            FOREIGN KEY (daily_schedule_id) REFERENCES daily_schedules(id) ON DELETE CASCADE,
            FOREIGN KEY (template_item_id) REFERENCES template_items(id) ON DELETE SET NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE reward_ledger (
            id TEXT PRIMARY KEY,
            schedule_date TEXT NOT NULL UNIQUE,
            points INTEGER NOT NULL DEFAULT 1 CHECK (points > 0),
            reason TEXT NOT NULL DEFAULT 'Napi napirend teljesítve',
            awarded_at INTEGER NOT NULL,
            sync_status TEXT NOT NULL DEFAULT 'pending_upload'
              CHECK (sync_status IN ('synced', 'pending_upload', 'pending_delete'))
          )
        ''');

        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_template_items_template_order
            ON template_items(template_id, sort_order)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_daily_items_schedule_order
            ON daily_schedule_items(daily_schedule_id, sort_order)
        ''');
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_daily_items_status
            ON daily_schedule_items(daily_schedule_id, status)
        ''');
      },
    );
    return _db!;
  }

  String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int _generateNotificationId() => 100000 + _random.nextInt(899999);

  /// Biztosítja, hogy az adott napra ('YYYY-MM-DD') létezzen napi napirend.
  /// Ha még nincs, létrehozza az éppen aktív sablon elemeiből.
  Future<DailySchedule> ensureDailySchedule(DateTime date) async {
    final db = await database;
    final dateKey = formatDateKey(date);
    final now = DateTime.now().millisecondsSinceEpoch;

    final existingRows = await db.query(
      'daily_schedules',
      where: 'schedule_date = ?',
      whereArgs: [dateKey],
      limit: 1,
    );

    if (existingRows.isNotEmpty) {
      return DailySchedule.fromMap(existingRows.first);
    }

    // Aktív sablon keresése
    final activeTplRows = await db.query(
      'schedule_templates',
      where: 'is_active = 1 AND sync_status != ?',
      whereArgs: [SyncStatus.pendingDelete.dbValue],
      limit: 1,
    );

    final activeTemplate = activeTplRows.isNotEmpty
        ? ScheduleTemplate.fromMap(activeTplRows.first)
        : null;

    final dailySchedule = DailySchedule(
      id: _uuid.v4(),
      scheduleDate: dateKey,
      sourceTemplateId: activeTemplate?.id,
      rewardPointAwarded: false,
      createdAt: now,
      updatedAt: now,
    );

    List<TemplateItem> templateItems = [];
    if (activeTemplate != null) {
      final itemRows = await db.query(
        'template_items',
        where: 'template_id = ? AND sync_status != ?',
        whereArgs: [activeTemplate.id, SyncStatus.pendingDelete.dbValue],
        orderBy: 'sort_order ASC, start_minutes ASC',
      );
      templateItems = itemRows.map(TemplateItem.fromMap).toList();
    }

    await db.transaction((txn) async {
      await txn.insert('daily_schedules', dailySchedule.toMap());

      final batch = txn.batch();
      for (int i = 0; i < templateItems.length; i++) {
        final tplItem = templateItems[i];
        final dailyItem = DailyScheduleItem(
          id: _uuid.v4(),
          dailyScheduleId: dailySchedule.id,
          templateItemId: tplItem.id,
          title: tplItem.title,
          sortOrder: i,
          plannedStartMinutes: tplItem.startMinutes,
          effectiveStartMinutes: tplItem.startMinutes,
          notifyBeforeMinutes: tplItem.notifyBeforeMinutes,
          cardType: tplItem.cardType,
          cardRef: tplItem.cardRef,
          cloudImageUrl: tplItem.cloudImageUrl,
          audioRef: tplItem.audioRef,
          status: DailyItemStatus.pending,
          notificationId: _generateNotificationId(),
          updatedAt: now,
        );
        batch.insert('daily_schedule_items', dailyItem.toMap());
      }
      await batch.commit(noResult: true);
    });

    return dailySchedule;
  }

  Future<List<DailyScheduleItem>> getDailyItems(String dailyScheduleId) async {
    final db = await database;
    final rows = await db.query(
      'daily_schedule_items',
      where: 'daily_schedule_id = ? AND sync_status != ?',
      whereArgs: [dailyScheduleId, SyncStatus.pendingDelete.dbValue],
      orderBy: 'sort_order ASC, effective_start_minutes ASC',
    );
    return rows.map(DailyScheduleItem.fromMap).toList();
  }

  /// Csúszás alkalmazása egy elemre (és opcionálisan a későbbi elemekre)
  Future<void> delayDailyItem({
    required String dailyScheduleId,
    required String itemId,
    required int delayMinutes,
    required bool cascadeFollowing,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final items = await getDailyItems(dailyScheduleId);

    final targetIndex = items.indexWhere((e) => e.id == itemId);
    if (targetIndex == -1) return;

    final batch = db.batch();
    for (int i = targetIndex; i < items.length; i++) {
      if (i > targetIndex && !cascadeFollowing) break;
      final item = items[i];
      if (item.status == DailyItemStatus.completed ||
          item.status == DailyItemStatus.skipped) {
        continue;
      }

      final shifted =
          (item.effectiveStartMinutes + delayMinutes).clamp(0, 1439);
      batch.update(
        'daily_schedule_items',
        {
          'effective_start_minutes': shifted,
          'status': DailyItemStatus.pending.name,
          'updated_at': now,
          'sync_status': SyncStatus.pendingUpload.dbValue,
        },
        where: 'id = ?',
        whereArgs: [item.id],
      );
    }
    await batch.commit(noResult: true);
  }

  /// Egy napi elem ideiglenes kihagyása (a sablon érintetlen marad)
  Future<void> skipDailyItem(String itemId) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      'daily_schedule_items',
      {
        'status': DailyItemStatus.skipped.name,
        'updated_at': now,
        'sync_status': SyncStatus.pendingUpload.dbValue,
      },
      where: 'id = ?',
      whereArgs: [itemId],
    );
  }

  /// Lejárt, még lezáratlan elemek jelölése 'expired' állapotra
  Future<void> markExpiredItems({
    required String dailyScheduleId,
    required int currentMinutes,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.update(
      'daily_schedule_items',
      {
        'status': DailyItemStatus.expired.name,
        'updated_at': now,
        'sync_status': SyncStatus.pendingUpload.dbValue,
      },
      where:
          'daily_schedule_id = ? AND status = ? AND effective_start_minutes < ? AND sync_status != ?',
      whereArgs: [
        dailyScheduleId,
        DailyItemStatus.pending.name,
        currentMinutes,
        SyncStatus.pendingDelete.dbValue,
      ],
    );
  }

  /// Tevékenység teljesítése és jutalompont ellenőrzése
  Future<bool> completeItemAndCheckReward({
    required String dailyScheduleId,
    required String itemId,
  }) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;

    await db.update(
      'daily_schedule_items',
      {
        'status': DailyItemStatus.completed.name,
        'completed_at': now,
        'updated_at': now,
        'sync_status': SyncStatus.pendingUpload.dbValue,
      },
      where: 'id = ?',
      whereArgs: [itemId],
    );

    final remaining = await db.rawQuery(
      '''
      SELECT COUNT(*) as cnt FROM daily_schedule_items
      WHERE daily_schedule_id = ?
        AND status NOT IN ('completed', 'skipped')
        AND sync_status != 'pending_delete'
      ''',
      [dailyScheduleId],
    );

    final uncompletedCount = Sqflite.firstIntValue(remaining) ?? 0;
    if (uncompletedCount > 0) return false;

    final scheduleRows = await db.query(
      'daily_schedules',
      where: 'id = ?',
      whereArgs: [dailyScheduleId],
      limit: 1,
    );
    if (scheduleRows.isEmpty) return false;

    final schedule = DailySchedule.fromMap(scheduleRows.first);
    if (schedule.rewardPointAwarded) return false;

    await db.transaction((txn) async {
      await txn.update(
        'daily_schedules',
        {
          'reward_point_awarded': 1,
          'updated_at': now,
          'sync_status': SyncStatus.pendingUpload.dbValue,
        },
        where: 'id = ?',
        whereArgs: [dailyScheduleId],
      );

      await txn.insert(
        'reward_ledger',
        {
          'id': _uuid.v4(),
          'schedule_date': schedule.scheduleDate,
          'points': 1,
          'reason': 'Napi napirend teljesítve',
          'awarded_at': now,
          'sync_status': SyncStatus.pendingUpload.dbValue,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    });

    return true;
  }

  /// Nap végi alaphelyzetbe állítás: visszaállítja az elemeket függőben lévőre
  /// és az eredeti kezdési időkre (a jutalompontot megőrzi, ha már megszerezte).
  Future<void> resetDailySchedule(String dailyScheduleId) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    final items = await getDailyItems(dailyScheduleId);

    final batch = db.batch();
    for (final item in items) {
      batch.update(
        'daily_schedule_items',
        {
          'effective_start_minutes': item.plannedStartMinutes,
          'status': DailyItemStatus.pending.name,
          'completed_at': null,
          'updated_at': now,
          'sync_status': SyncStatus.pendingUpload.dbValue,
        },
        where: 'id = ?',
        whereArgs: [item.id],
      );
    }
    batch.update(
      'daily_schedules',
      {
        'updated_at': now,
        'sync_status': SyncStatus.pendingUpload.dbValue,
      },
      where: 'id = ?',
      whereArgs: [dailyScheduleId],
    );
    await batch.commit(noResult: true);
  }

  /// Összes eddigi jutalompont lekérése
  Future<int> getTotalRewardPoints() async {
    final db = await database;
    final res = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(points), 0) as total
      FROM reward_ledger
      WHERE sync_status != 'pending_delete'
      ''',
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }

  /// Szinkronizálja az aktív sablon elemeit az adott dátum napi napirendjébe:
  /// - hozzáadja az újonnan felvett elemeket,
  /// - frissíti a még függőben lévő (`pending`) elemek adatait,
  /// - törlésre jelöli a sablonból törölt, még függőben lévő elemeket.
  Future<int> syncTemplateItemsToDailySchedule(DateTime date) async {
    final db = await database;
    final dailySchedule = await ensureDailySchedule(date);
    final now = DateTime.now().millisecondsSinceEpoch;

    final activeTplRows = await db.query(
      'schedule_templates',
      where: 'is_active = 1 AND sync_status != ?',
      whereArgs: [SyncStatus.pendingDelete.dbValue],
      limit: 1,
    );
    if (activeTplRows.isEmpty) return 0;

    final activeTemplate = ScheduleTemplate.fromMap(activeTplRows.first);
    final tplItemRows = await db.query(
      'template_items',
      where: 'template_id = ?',
      whereArgs: [activeTemplate.id],
      orderBy: 'sort_order ASC, start_minutes ASC',
    );
    final allTemplateItems = tplItemRows.map(TemplateItem.fromMap).toList();

    final activeTemplateItems = allTemplateItems
        .where((t) => t.syncStatus != SyncStatus.pendingDelete)
        .toList();
    final deletedTemplateItemIds = allTemplateItems
        .where((t) => t.syncStatus == SyncStatus.pendingDelete)
        .map((t) => t.id)
        .toSet();

    final existingDailyRows = await db.query(
      'daily_schedule_items',
      where: 'daily_schedule_id = ? AND sync_status != ?',
      whereArgs: [dailySchedule.id, SyncStatus.pendingDelete.dbValue],
    );
    final existingDailyItems =
        existingDailyRows.map(DailyScheduleItem.fromMap).toList();

    final dailyByTemplateItemId = <String, DailyScheduleItem>{
      for (final d in existingDailyItems)
        if (d.templateItemId != null) d.templateItemId!: d,
    };

    var nextSortOrder = existingDailyItems.fold<int>(
          -1,
          (maxVal, row) => row.sortOrder > maxVal ? row.sortOrder : maxVal,
        ) +
        1;

    var changedCount = 0;
    final batch = db.batch();

    // Törölt sablonelemek eltávolítása a még függőben lévő napi elemek közül
    for (final deletedId in deletedTemplateItemIds) {
      final dailyMatch = dailyByTemplateItemId[deletedId];
      if (dailyMatch != null && dailyMatch.status == DailyItemStatus.pending) {
        batch.update(
          'daily_schedule_items',
          {
            'updated_at': now,
            'sync_status': SyncStatus.pendingDelete.dbValue,
          },
          where: 'id = ?',
          whereArgs: [dailyMatch.id],
        );
        changedCount++;
      }
    }

    // Új elemek beszúrása és meglévő függő elemek frissítése
    for (final tplItem in activeTemplateItems) {
      final dailyMatch = dailyByTemplateItemId[tplItem.id];
      if (dailyMatch == null) {
        final dailyItem = DailyScheduleItem(
          id: _uuid.v4(),
          dailyScheduleId: dailySchedule.id,
          templateItemId: tplItem.id,
          title: tplItem.title,
          sortOrder: nextSortOrder++,
          plannedStartMinutes: tplItem.startMinutes,
          effectiveStartMinutes: tplItem.startMinutes,
          notifyBeforeMinutes: tplItem.notifyBeforeMinutes,
          cardType: tplItem.cardType,
          cardRef: tplItem.cardRef,
          cloudImageUrl: tplItem.cloudImageUrl,
          audioRef: tplItem.audioRef,
          status: DailyItemStatus.pending,
          notificationId: _generateNotificationId(),
          updatedAt: now,
        );

        batch.insert('daily_schedule_items', dailyItem.toMap());
        changedCount++;
      } else if (dailyMatch.status == DailyItemStatus.pending) {
        batch.update(
          'daily_schedule_items',
          {
            'title': tplItem.title,
            'planned_start_minutes': tplItem.startMinutes,
            'effective_start_minutes': tplItem.startMinutes,
            'notify_before_minutes': tplItem.notifyBeforeMinutes,
            'card_type': tplItem.cardType.name,
            'card_ref': tplItem.cardRef,
            'cloud_image_url': tplItem.cloudImageUrl,
            'audio_ref': tplItem.audioRef,
            'updated_at': now,
            'sync_status': SyncStatus.pendingUpload.dbValue,
          },
          where: 'id = ?',
          whereArgs: [dailyMatch.id],
        );
        changedCount++;
      }
    }

    if (changedCount > 0) {
      await batch.commit(noResult: true);
    }
    return changedCount;
  }
}