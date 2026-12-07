import 'package:app/services/notification_sync_service.dart';
import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  bool _notificationsEnabled = false;
  bool _loadingNotifications = true;
  bool _updatingNotifications = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshNotificationStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshNotificationStatus();
    }
  }

  Future<void> _refreshNotificationStatus() async {
    final enabled =
        await NotificationSyncService.instance.areNotificationsEnabled();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = enabled;
      _loadingNotifications = false;
    });
  }

  Future<void> _openSystemNotificationSettings() async {
    await AppSettings.openAppSettings(type: AppSettingsType.notification);
  }

  Future<void> _handleNotificationToggle(bool value) async {
    if (_updatingNotifications) return;

    setState(() => _updatingNotifications = true);
    try {
      if (value) {
        await NotificationSyncService.instance.requestPermissions();
        var enabled =
            await NotificationSyncService.instance.areNotificationsEnabled();

        if (!enabled) {
          await _openSystemNotificationSettings();
          enabled =
              await NotificationSyncService.instance.areNotificationsEnabled();
        }

        if (!mounted) return;
        setState(() => _notificationsEnabled = enabled);

        if (!enabled) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Az értesítések továbbra is le vannak tiltva. Ellenőrizd az alkalmazás Értesítések beállítását az eszközön.',
              ),
            ),
          );
        }
      } else {
        await _openSystemNotificationSettings();
        final enabled =
            await NotificationSyncService.instance.areNotificationsEnabled();
        if (!mounted) return;
        setState(() => _notificationsEnabled = enabled);
      }
    } finally {
      if (mounted) {
        setState(() => _updatingNotifications = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beállítások')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active),
            title: const Text('Értesítések'),
            subtitle: Text(
              _loadingNotifications
                  ? 'Állapot ellenőrzése...'
                  : _notificationsEnabled
                      ? 'Engedélyezve az eszközön'
                      : 'Letiltva – koppints az engedélyezéshez vagy a rendszerbeállításokhoz',
            ),
            value: _notificationsEnabled,
            onChanged: (_loadingNotifications || _updatingNotifications)
                ? null
                : _handleNotificationToggle,
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Rendszer értesítési beállításai'),
            subtitle: const Text(
              'Az alkalmazás értesítéseinek megnyitása az eszköz beállításaiban',
            ),
            onTap: (_loadingNotifications || _updatingNotifications)
                ? null
                : _openSystemNotificationSettings,
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.volume_up),
            title: Text('Hangok és visszajelzések'),
            subtitle: Text('Visszajelző hangok beállítása'),
          ),
          const ListTile(
            leading: Icon(Icons.storage),
            title: Text('Lokális adatbázis (SQLite) és szinkronizáció'),
            subtitle: Text('Helyi tárolás és felhős mentés állapota'),
          ),
        ],
      ),
    );
  }
}