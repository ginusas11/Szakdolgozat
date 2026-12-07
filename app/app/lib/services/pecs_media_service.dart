import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class PresetPecsItem {
  final String key;
  final String defaultLabelHu;

  const PresetPecsItem({required this.key, required this.defaultLabelHu});
}

class PecsMediaService {
  static final PecsMediaService instance = PecsMediaService._();
  PecsMediaService._();

  final _picker = ImagePicker();
  final _uuid = const Uuid();

  /// Alapértelmezett magyar PECS-kártyák (nyelvfüggetlen kulcs + magyar címke)
  static const List<PresetPecsItem> presets = [
    PresetPecsItem(key: 'wake_up', defaultLabelHu: 'Ébredés'),
    PresetPecsItem(key: 'brush_teeth', defaultLabelHu: 'Fogmosás'),
    PresetPecsItem(key: 'get_dressed', defaultLabelHu: 'Öltözködés'),
    PresetPecsItem(key: 'breakfast', defaultLabelHu: 'Reggeli'),
    PresetPecsItem(key: 'lunch', defaultLabelHu: 'Ebéd'),
    PresetPecsItem(key: 'dinner', defaultLabelHu: 'Vacsora'),
    PresetPecsItem(key: 'play_time', defaultLabelHu: 'Játékidő'),
    PresetPecsItem(key: 'bath', defaultLabelHu: 'Fürdés'),
    PresetPecsItem(key: 'sleep', defaultLabelHu: 'Alvás'),
  ];

  /// Saját kép választása galériából vagy kamerából, mentés UUID fájlnévvel
  Future<String?> pickAndSaveCustomPhoto({required ImageSource source}) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return null;

    final appDir = await getApplicationDocumentsDirectory();
    final pecsDir = Directory(p.join(appDir.path, 'custom_pecs'));
    if (!await pecsDir.exists()) {
      await pecsDir.create(recursive: true);
    }

    final ext = p.extension(picked.path).isNotEmpty ? p.extension(picked.path) : '.jpg';
    final targetPath = p.join(pecsDir.path, '${_uuid.v4()}$ext');
    final savedFile = await File(picked.path).copy(targetPath);

    return savedFile.path;
  }
}