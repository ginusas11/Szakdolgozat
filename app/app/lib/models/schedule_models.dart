enum PecsCardType { preset, customPhoto, fallback }

enum DailyItemStatus { pending, completed, skipped, expired }

enum SyncStatus { synced, pendingUpload, pendingDelete }

extension SyncStatusDbX on SyncStatus {
  String get dbValue {
    switch (this) {
      case SyncStatus.synced:
        return 'synced';
      case SyncStatus.pendingUpload:
        return 'pending_upload';
      case SyncStatus.pendingDelete:
        return 'pending_delete';
    }
  }

  static SyncStatus fromDb(String? value) {
    switch (value) {
      case 'synced':
        return SyncStatus.synced;
      case 'pending_delete':
        return SyncStatus.pendingDelete;
      case 'pending_upload':
      default:
        return SyncStatus.pendingUpload;
    }
  }
}

class ScheduleTemplate {
  final String id;
  final String name;
  final bool isActive;
  final int createdAt;
  final int updatedAt;
  final SyncStatus syncStatus;

  const ScheduleTemplate({
    required this.id,
    required this.name,
    this.isActive = false,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.pendingUpload,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'is_active': isActive ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'sync_status': syncStatus.dbValue,
      };

  factory ScheduleTemplate.fromMap(Map<String, dynamic> map) =>
      ScheduleTemplate(
        id: map['id'] as String,
        name: map['name'] as String,
        isActive: (map['is_active'] as int) == 1,
        createdAt: map['created_at'] as int,
        updatedAt: map['updated_at'] as int,
        syncStatus: SyncStatusDbX.fromDb(map['sync_status'] as String?),
      );
}

class TemplateItem {
  final String id;
  final String templateId;
  final String title;
  final int sortOrder;
  final int startMinutes;
  final int notifyBeforeMinutes;
  final PecsCardType cardType;
  final String cardRef;
  final String? cloudImageUrl;
  final String? audioRef;
  final int updatedAt;
  final SyncStatus syncStatus;

  const TemplateItem({
    required this.id,
    required this.templateId,
    required this.title,
    required this.sortOrder,
    required this.startMinutes,
    this.notifyBeforeMinutes = 10,
    required this.cardType,
    required this.cardRef,
    this.cloudImageUrl,
    this.audioRef,
    required this.updatedAt,
    this.syncStatus = SyncStatus.pendingUpload,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'template_id': templateId,
        'title': title,
        'sort_order': sortOrder,
        'start_minutes': startMinutes,
        'notify_before_minutes': notifyBeforeMinutes,
        'card_type': cardType.name,
        'card_ref': cardRef,
        'cloud_image_url': cloudImageUrl,
        'audio_ref': audioRef,
        'updated_at': updatedAt,
        'sync_status': syncStatus.dbValue,
      };

  factory TemplateItem.fromMap(Map<String, dynamic> map) => TemplateItem(
        id: map['id'] as String,
        templateId: map['template_id'] as String,
        title: map['title'] as String,
        sortOrder: map['sort_order'] as int,
        startMinutes: map['start_minutes'] as int,
        notifyBeforeMinutes: map['notify_before_minutes'] as int,
        cardType: PecsCardType.values.byName(map['card_type'] as String),
        cardRef: map['card_ref'] as String,
        cloudImageUrl: map['cloud_image_url'] as String?,
        audioRef: map['audio_ref'] as String?,
        updatedAt: map['updated_at'] as int,
        syncStatus: SyncStatusDbX.fromDb(map['sync_status'] as String?),
      );
}

class DailySchedule {
  final String id;
  final String scheduleDate;
  final String? sourceTemplateId;
  final bool rewardPointAwarded;
  final int createdAt;
  final int updatedAt;
  final SyncStatus syncStatus;

  const DailySchedule({
    required this.id,
    required this.scheduleDate,
    this.sourceTemplateId,
    this.rewardPointAwarded = false,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.pendingUpload,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'schedule_date': scheduleDate,
        'source_template_id': sourceTemplateId,
        'reward_point_awarded': rewardPointAwarded ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'sync_status': syncStatus.dbValue,
      };

  factory DailySchedule.fromMap(Map<String, dynamic> map) => DailySchedule(
        id: map['id'] as String,
        scheduleDate: map['schedule_date'] as String,
        sourceTemplateId: map['source_template_id'] as String?,
        rewardPointAwarded: (map['reward_point_awarded'] as int) == 1,
        createdAt: map['created_at'] as int,
        updatedAt: map['updated_at'] as int,
        syncStatus: SyncStatusDbX.fromDb(map['sync_status'] as String?),
      );
}

class DailyScheduleItem {
  final String id;
  final String dailyScheduleId;
  final String? templateItemId;
  final String title;
  final int sortOrder;
  final int plannedStartMinutes;
  final int effectiveStartMinutes;
  final int notifyBeforeMinutes;
  final PecsCardType cardType;
  final String cardRef;
  final String? cloudImageUrl;
  final String? audioRef;
  final DailyItemStatus status;
  final int notificationId;
  final int? completedAt;
  final int updatedAt;
  final SyncStatus syncStatus;

  const DailyScheduleItem({
    required this.id,
    required this.dailyScheduleId,
    this.templateItemId,
    required this.title,
    required this.sortOrder,
    required this.plannedStartMinutes,
    required this.effectiveStartMinutes,
    this.notifyBeforeMinutes = 10,
    required this.cardType,
    required this.cardRef,
    this.cloudImageUrl,
    this.audioRef,
    this.status = DailyItemStatus.pending,
    required this.notificationId,
    this.completedAt,
    required this.updatedAt,
    this.syncStatus = SyncStatus.pendingUpload,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'daily_schedule_id': dailyScheduleId,
        'template_item_id': templateItemId,
        'title': title,
        'sort_order': sortOrder,
        'planned_start_minutes': plannedStartMinutes,
        'effective_start_minutes': effectiveStartMinutes,
        'notify_before_minutes': notifyBeforeMinutes,
        'card_type': cardType.name,
        'card_ref': cardRef,
        'cloud_image_url': cloudImageUrl,
        'audio_ref': audioRef,
        'status': status.name,
        'notification_id': notificationId,
        'completed_at': completedAt,
        'updated_at': updatedAt,
        'sync_status': syncStatus.dbValue,
      };

  factory DailyScheduleItem.fromMap(Map<String, dynamic> map) =>
      DailyScheduleItem(
        id: map['id'] as String,
        dailyScheduleId: map['daily_schedule_id'] as String,
        templateItemId: map['template_item_id'] as String?,
        title: map['title'] as String,
        sortOrder: map['sort_order'] as int,
        plannedStartMinutes: map['planned_start_minutes'] as int,
        effectiveStartMinutes: map['effective_start_minutes'] as int,
        notifyBeforeMinutes: map['notify_before_minutes'] as int,
        cardType: PecsCardType.values.byName(map['card_type'] as String),
        cardRef: map['card_ref'] as String,
        cloudImageUrl: map['cloud_image_url'] as String?,
        audioRef: map['audio_ref'] as String?,
        status: DailyItemStatus.values.byName(map['status'] as String),
        notificationId: map['notification_id'] as int,
        completedAt: map['completed_at'] as int?,
        updatedAt: map['updated_at'] as int,
        syncStatus: SyncStatusDbX.fromDb(map['sync_status'] as String?),
      );
}