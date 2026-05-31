import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/qr_item.dart';
import '../services/qr_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'add_qr_screen.dart';
import 'qr_detail_screen.dart';
import 'saved_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onSelectTab;

  const HomeScreen({super.key, this.onSelectTab});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: QRRepository.instance,
      builder: (context, _) {
        final items = QRRepository.instance.items;
        final recentItems = _recentItems(items);
        final pinnedItem = _pinnedItem(items);
        final displayName = QRRepository.instance.userDisplayName;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome back,',
                              style: TextStyle(
                                  fontSize: 13, color: AppTheme.textSecondary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Hyy $displayName',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppTheme.blueLight,
                        child: Text(
                          QRRepository.instance.userInitial,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: GestureDetector(
                    onTap: () => _openSearch(context, items),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: AppTheme.borderColor, width: 0.5),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search,
                              size: 18, color: AppTheme.textTertiary),
                          SizedBox(width: 10),
                          Text(
                            'Search your QR codes...',
                            style: TextStyle(
                                fontSize: 13, color: AppTheme.textTertiary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? _EmptyHome(onAdd: () => _openAdd(context))
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          children: [
                            if (pinnedItem != null)
                              _PinnedQRCard(
                                  item: pinnedItem,
                                  onShare: () => _share(context, pinnedItem)),
                            const SizedBox(height: 20),
                            const SectionLabel('Quick actions'),
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.55,
                              children: [
                                QuickActionButton(
                                  icon: Icons.add,
                                  iconColor: AppTheme.primaryDark,
                                  iconBg: AppTheme.primaryLight,
                                  label: 'Add QR',
                                  subtitle: 'Scan or create',
                                  onTap: () => _openAdd(context),
                                ),
                                QuickActionButton(
                                  icon: Icons.qr_code,
                                  iconColor: AppTheme.blue,
                                  iconBg: AppTheme.blueLight,
                                  label: 'Create QR',
                                  subtitle: 'Generate new',
                                  onTap: () => _openAdd(context),
                                ),
                                QuickActionButton(
                                  icon: Icons.folder_outlined,
                                  iconColor: AppTheme.amber,
                                  iconBg: AppTheme.amberLight,
                                  label: 'My Collection',
                                  subtitle: '${items.length} saved',
                                  onTap: () => _openCollection(context),
                                ),
                                QuickActionButton(
                                  icon: Icons.star_border,
                                  iconColor: AppTheme.purple,
                                  iconBg: AppTheme.purpleLight,
                                  label: 'Favourites',
                                  subtitle:
                                      '${QRRepository.instance.favouriteCount} starred',
                                  onTap: () => _openFavourites(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const SectionLabel('Recent'),
                            ...recentItems.map(
                              (item) => QRListCard(
                                item: item,
                                onTap: () => _openDetail(context, item),
                                onFavouriteToggle: () => QRRepository.instance
                                    .toggleFavourite(item.id),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<QRItem> _recentItems(List<QRItem> items) {
    final sorted = [...items]..sort((a, b) {
        final aDate = a.lastUsed ?? a.createdAt;
        final bDate = b.lastUsed ?? b.createdAt;
        return bDate.compareTo(aDate);
      });
    return sorted.take(3).toList();
  }

  QRItem? _pinnedItem(List<QRItem> items) {
    if (items.isEmpty) return null;
    for (final item in items) {
      if (item.isFavourite) return item;
    }
    return items.first;
  }

  Future<void> _openSearch(BuildContext context, List<QRItem> items) async {
    final item = await showSearch<QRItem?>(
      context: context,
      delegate: _QRSearchDelegate(items),
    );
    if (item != null && context.mounted) {
      _openDetail(context, item);
    }
  }

  void _openAdd(BuildContext context) {
    if (onSelectTab != null) {
      onSelectTab!(2);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddQRScreen()),
    );
  }

  void _openCollection(BuildContext context) {
    if (onSelectTab != null) {
      onSelectTab!(1);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SavedScreen()),
    );
  }

  void _openFavourites(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavedScreen(
          showFavouritesOnly: true,
          onAdd: () {
            Navigator.pop(context);
            _openAdd(context);
          },
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, QRItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QRDetailScreen(item: item)),
    );
  }

  void _share(BuildContext context, QRItem item) {
    Share.share('${item.name}\n${item.data}', subject: item.name);
  }
}

class _EmptyHome extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyHome({required this.onAdd});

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
              'No QR codes yet',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87),
            ),
            const SizedBox(height: 6),
            const Text(
              'Create or scan a QR code to start your collection.',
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

class _PinnedQRCard extends StatelessWidget {
  final QRItem item;
  final VoidCallback onShare;

  const _PinnedQRCard({required this.item, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pinned QR',
                  style: TextStyle(fontSize: 11, color: Color(0xFF9FE1CB)),
                ),
                const SizedBox(height: 4),
                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE1F5EE),
                  ),
                ),
                Text(
                  '${item.categoryLabel} - Offline ready',
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF5DCAA5)),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _CardActionBtn(
                      label: 'Open QR',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => QRDetailScreen(item: item)),
                      ),
                      isPrimary: true,
                    ),
                    const SizedBox(width: 10),
                    _CardActionBtn(
                        label: 'Share', onTap: onShare, isPrimary: false),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.qr_code_2, size: 40, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}

class _CardActionBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _CardActionBtn(
      {required this.label, required this.onTap, required this.isPrimary});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isPrimary ? Colors.white : Colors.white24,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isPrimary ? AppTheme.primaryDark : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _QRSearchDelegate extends SearchDelegate<QRItem?> {
  final List<QRItem> items;

  _QRSearchDelegate(this.items);

  @override
  String get searchFieldLabel => 'Search QR codes';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const BackButtonIcon(),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _SearchResults(
        items: _matches(), onSelected: (item) => close(context, item));
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _SearchResults(
        items: _matches(), onSelected: (item) => close(context, item));
  }

  List<QRItem> _matches() {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return items;

    return items.where((item) {
      return item.name.toLowerCase().contains(term) ||
          item.categoryLabel.toLowerCase().contains(term) ||
          item.data.toLowerCase().contains(term) ||
          (item.description?.toLowerCase().contains(term) ?? false);
    }).toList();
  }
}

class _SearchResults extends StatelessWidget {
  final List<QRItem> items;
  final ValueChanged<QRItem> onSelected;

  const _SearchResults({required this.items, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(
        child: Text('No matching QR codes',
            style: TextStyle(color: AppTheme.textSecondary)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return QRListCard(
          item: item,
          onTap: () => onSelected(item),
          onFavouriteToggle: () =>
              QRRepository.instance.toggleFavourite(item.id),
        );
      },
    );
  }
}
