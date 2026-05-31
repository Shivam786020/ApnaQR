import 'package:flutter/material.dart';
import '../models/qr_item.dart';
import '../theme/app_theme.dart';

// ─── QR Category Icon ───────────────────────────────────────────────────────
class QRCategoryIcon extends StatelessWidget {
  final QRCategory category;
  final double size;

  const QRCategoryIcon({super.key, required this.category, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final config = _config(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: config.$3,
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Icon(config.$1, color: config.$2, size: size * 0.5),
    );
  }

  (IconData, Color, Color) _config(QRCategory cat) {
    switch (cat) {
      case QRCategory.payment:
        return (
          Icons.currency_rupee,
          AppTheme.primaryDark,
          AppTheme.primaryLight
        );
      case QRCategory.wifi:
        return (Icons.wifi, AppTheme.blue, AppTheme.blueLight);
      case QRCategory.contact:
        return (Icons.person_outline, AppTheme.purple, AppTheme.purpleLight);
      case QRCategory.website:
        return (Icons.language, AppTheme.blue, AppTheme.blueLight);
      case QRCategory.business:
        return (Icons.store_outlined, AppTheme.amber, AppTheme.amberLight);
      case QRCategory.other:
        return (Icons.qr_code, Colors.grey[600]!, Colors.grey[100]!);
    }
  }
}

// ─── QR List Card ────────────────────────────────────────────────────────────
class QRListCard extends StatelessWidget {
  final QRItem item;
  final VoidCallback? onTap;
  final VoidCallback? onFavouriteToggle;

  const QRListCard({
    super.key,
    required this.item,
    this.onTap,
    this.onFavouriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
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
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onFavouriteToggle,
                child: Icon(
                  item.isFavourite ? Icons.star : Icons.star_border,
                  color: item.isFavourite
                      ? const Color(0xFFEF9F27)
                      : AppTheme.textTertiary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Offline Badge ───────────────────────────────────────────────────────────
class OfflineBadge extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const OfflineBadge({
    super.key,
    this.label = 'Offline',
    this.bgColor = AppTheme.primaryLight,
    this.textColor = AppTheme.primaryDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w500, color: textColor),
      ),
    );
  }
}

// ─── Section Label ───────────────────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String text;
  final EdgeInsets padding;

  const SectionLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.only(bottom: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: AppTheme.textTertiary,
        ),
      ),
    );
  }
}

// ─── Quick Action Button ─────────────────────────────────────────────────────
class QuickActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const QuickActionButton({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87),
              ),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Category Filter Tabs ────────────────────────────────────────────────────
class CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isActive = selectedIndex == index;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.primary : Colors.white,
                border: Border.all(
                  color: isActive ? AppTheme.primary : AppTheme.borderColor,
                  width: 0.5,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                categories[index],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isActive ? Colors.white : AppTheme.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
