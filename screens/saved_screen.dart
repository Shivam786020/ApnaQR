import 'package:flutter/material.dart';

import '../models/qr_item.dart';
import '../services/qr_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'add_qr_screen.dart';
import 'qr_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  final int initialCategory;
  final bool showFavouritesOnly;
  final VoidCallback? onAdd;

  const SavedScreen({
    super.key,
    this.initialCategory = 0,
    this.showFavouritesOnly = false,
    this.onAdd,
  });

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late int _selectedCat;
  bool _sortByName = false;

  final List<QRCategory> _categoryOrder = const [
    QRCategory.payment,
    QRCategory.wifi,
    QRCategory.contact,
    QRCategory.website,
    QRCategory.business,
    QRCategory.other,
  ];

  @override
  void initState() {
    super.initState();
    _selectedCat = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: QRRepository.instance,
      builder: (context, _) {
        final baseItems = widget.showFavouritesOnly
            ? QRRepository.instance.items
                .where((item) => item.isFavourite)
                .toList()
            : QRRepository.instance.items;
        final filtered = _filtered(baseItems);

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: Text(
                widget.showFavouritesOnly ? 'Favourites' : 'My QR collection'),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune, size: 22),
                onPressed: _showSortSheet,
              ),
            ],
          ),
          body: Column(
            children: [
              const SizedBox(height: 4),
              CategoryFilterBar(
                categories: _categories(baseItems),
                selectedIndex: _selectedCat,
                onSelected: (i) => setState(() => _selectedCat = i),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? _EmptyState(onAdd: _openAdd)
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return _SavedQRCard(
                            item: item,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => QRDetailScreen(item: item)),
                            ),
                            onFavouriteToggle: () =>
                                QRRepository.instance.toggleFavourite(item.id),
                            onDelete: () => _deleteWithUndo(item),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<String> _categories(List<QRItem> items) {
    return [
      'All (${items.length})',
      for (final category in _categoryOrder)
        '${_label(category)} (${items.where((item) => item.category == category).length})',
    ];
  }

  List<QRItem> _filtered(List<QRItem> items) {
    final selectedCategory =
        _selectedCat == 0 ? null : _categoryOrder[_selectedCat - 1];
    final filtered = selectedCategory == null
        ? [...items]
        : items.where((item) => item.category == selectedCategory).toList();

    filtered.sort((a, b) {
      if (_sortByName) {
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
      final aDate = a.lastUsed ?? a.createdAt;
      final bDate = b.lastUsed ?? b.createdAt;
      return bDate.compareTo(aDate);
    });

    return filtered;
  }

  String _label(QRCategory category) {
    return QRItem(
      id: '',
      name: '',
      category: category,
      data: '',
      createdAt: DateTime.now(),
    ).categoryLabel;
  }

  void _openAdd() {
    if (widget.onAdd != null) {
      widget.onAdd!();
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddQRScreen()),
    );
  }

  void _deleteWithUndo(QRItem item) {
    QRRepository.instance.delete(item.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} deleted'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => QRRepository.instance.add(item),
        ),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Recent first'),
                trailing: !_sortByName
                    ? const Icon(Icons.check, color: AppTheme.primary)
                    : null,
                onTap: () {
                  setState(() => _sortByName = false);
                  Navigator.pop(sheetContext);
                },
              ),
              ListTile(
                leading: const Icon(Icons.sort_by_alpha),
                title: const Text('Name A-Z'),
                trailing: _sortByName
                    ? const Icon(Icons.check, color: AppTheme.primary)
                    : null,
                onTap: () {
                  setState(() => _sortByName = true);
                  Navigator.pop(sheetContext);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.filter_alt_off_outlined),
                title: const Text('Show all categories'),
                onTap: () {
                  setState(() => _selectedCat = 0);
                  Navigator.pop(sheetContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SavedQRCard extends StatelessWidget {
  final QRItem item;
  final VoidCallback onTap;
  final VoidCallback onFavouriteToggle;
  final VoidCallback onDelete;

  const _SavedQRCard({
    required this.item,
    required this.onTap,
    required this.onFavouriteToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.redLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppTheme.red),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                QRCategoryIcon(category: item.category),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.description ?? item.categoryLabel,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onFavouriteToggle,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      item.isFavourite ? Icons.star : Icons.star_border,
                      color: item.isFavourite
                          ? const Color(0xFFEF9F27)
                          : AppTheme.textTertiary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.qr_code_2,
                  size: 48, color: AppTheme.primary),
            ),
            const SizedBox(height: 16),
            const Text(
              'No QR codes here',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add your first QR code to see it here',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 160,
              child: ElevatedButton(
                onPressed: onAdd,
                child: const Text('Add QR'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
