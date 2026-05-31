import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/qr_item.dart';

class QRRepository extends ChangeNotifier {
  QRRepository._() : _items = List<QRItem>.from(sampleQRItems);

  static final QRRepository instance = QRRepository._();

  static const String _boxName = 'apna_qr_store';
  static const String _itemsKey = 'items';
  static const String _userNameKey = 'userName';
  static const String _userEmailKey = 'userEmail';

  Box<dynamic>? _box;
  List<QRItem> _items;
  String? _userName;
  String? _userEmail;

  List<QRItem> get items => List<QRItem>.unmodifiable(_items);
  int get totalCount => _items.length;
  int get favouriteCount => _items.where((item) => item.isFavourite).length;
  int get scannedCount => _items.where((item) => item.lastUsed != null).length;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  bool get isSignedIn =>
      (_userName?.trim().isNotEmpty ?? false) &&
      (_userEmail?.trim().isNotEmpty ?? false);
  String get userDisplayName =>
      _userName?.trim().isNotEmpty == true ? _userName!.trim() : 'Guest';
  String get userInitial {
    final name = userDisplayName.trim();
    return name.isEmpty ? 'G' : name[0].toUpperCase();
  }

  Future<void> init() async {
    try {
      await Hive.initFlutter();
      _box = await Hive.openBox<dynamic>(_boxName);
      final storedItems = _box?.get(_itemsKey);
      _userName = _box?.get(_userNameKey)?.toString();
      _userEmail = _box?.get(_userEmailKey)?.toString();

      if (storedItems is List && storedItems.isNotEmpty) {
        _items = storedItems
            .whereType<Map<dynamic, dynamic>>()
            .map(QRItem.fromMap)
            .where((item) => item.data.trim().isNotEmpty)
            .toList();
      }

      if (_items.isEmpty) {
        _items = List<QRItem>.from(sampleQRItems);
      }

      await _persist();
    } catch (_) {
      _items = List<QRItem>.from(sampleQRItems);
    }

    notifyListeners();
  }

  void updateProfile({required String name, required String email}) {
    _userName = name.trim();
    _userEmail = email.trim();
    _persistProfile().catchError((_) {});
    notifyListeners();
  }

  void clearProfile() {
    _userName = null;
    _userEmail = null;
    _persistProfile().catchError((_) {});
    notifyListeners();
  }

  void add(QRItem item) {
    _items = [item, ..._items];
    _saveAndNotify();
  }

  void update(QRItem item) {
    _items = [
      for (final current in _items)
        if (current.id == item.id) item else current,
    ];
    _saveAndNotify();
  }

  void delete(String id) {
    _items = _items.where((item) => item.id != id).toList();
    _saveAndNotify();
  }

  void toggleFavourite(String id) {
    _items = [
      for (final item in _items)
        if (item.id == id)
          item.copyWith(isFavourite: !item.isFavourite)
        else
          item,
    ];
    _saveAndNotify();
  }

  QRItem? markUsed(String id) {
    QRItem? updated;
    _items = [
      for (final item in _items)
        if (item.id == id)
          updated = item.copyWith(lastUsed: DateTime.now())
        else
          item,
    ];
    _saveAndNotify();
    return updated;
  }

  QRItem createItem({
    required String name,
    required QRCategory category,
    required String data,
    String? description,
    String? sourceImagePath,
    bool isFavourite = false,
  }) {
    return QRItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      category: category,
      data: data.trim(),
      description:
          description?.trim().isEmpty == true ? null : description?.trim(),
      sourceImagePath: sourceImagePath,
      isFavourite: isFavourite,
      createdAt: DateTime.now(),
    );
  }

  QRItem? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  void _saveAndNotify() {
    _persist().catchError((_) {});
    notifyListeners();
  }

  Future<void> _persist() async {
    final box = _box;
    if (box == null) return;
    await box.put(_itemsKey, _items.map((item) => item.toMap()).toList());
  }

  Future<void> _persistProfile() async {
    final box = _box;
    if (box == null) return;
    if (_userName?.trim().isNotEmpty == true) {
      await box.put(_userNameKey, _userName!.trim());
    } else {
      await box.delete(_userNameKey);
    }

    if (_userEmail?.trim().isNotEmpty == true) {
      await box.put(_userEmailKey, _userEmail!.trim());
    } else {
      await box.delete(_userEmailKey);
    }
  }
}
