import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../models/qr_item.dart';
import '../services/qr_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class QRDetailScreen extends StatefulWidget {
  final QRItem item;

  const QRDetailScreen({super.key, required this.item});

  @override
  State<QRDetailScreen> createState() => _QRDetailScreenState();
}

class _QRDetailScreenState extends State<QRDetailScreen> {
  final GlobalKey _qrKey = GlobalKey();
  late QRItem _item;

  @override
  void initState() {
    super.initState();
    _item = QRRepository.instance.byId(widget.item.id) ?? widget.item;
    _item = QRRepository.instance.markUsed(_item.id) ?? _item;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(_item.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: _editItem,
          ),
          IconButton(
            icon:
                const Icon(Icons.delete_outline, size: 20, color: AppTheme.red),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.borderColor, width: 0.5),
              ),
              child: Column(
                children: [
                  RepaintBoundary(
                    key: _qrKey,
                    child: Container(
                      width: 224,
                      height: 224,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border:
                            Border.all(color: AppTheme.borderColor, width: 0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: QrImageView(
                        data: _item.data,
                        version: QrVersions.auto,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _item.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const OfflineBadge(),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.share_outlined,
                    label: 'Share',
                    onTap: _shareQr,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.download_outlined,
                    label: 'Download',
                    onTap: _downloadQr,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.copy_outlined,
                    label: 'Copy link',
                    onTap: _copyData,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Details',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(label: 'Type', value: _item.categoryLabel),
                  _DetailRow(label: 'Data', value: _item.data, maxLines: 2),
                  _DetailRow(
                      label: 'Saved', value: _formatDate(_item.createdAt)),
                  if (_item.lastUsed != null)
                    _DetailRow(
                        label: 'Last used',
                        value: _formatDate(_item.lastUsed!)),
                  if (_item.sourceImagePath != null)
                    const _DetailRow(
                      label: 'Photo',
                      value: 'Imported photo saved with this QR',
                    ),
                  _DetailRow(
                    label: 'Storage',
                    value: 'Saved offline on device',
                    valueColor: AppTheme.primaryDark,
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> _editItem() async {
    final nameCtrl = TextEditingController(text: _item.name);
    final dataCtrl = TextEditingController(text: _item.data);
    final descCtrl = TextEditingController(text: _item.description ?? '');

    final updated = await showDialog<QRItem>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Edit QR',
              style: TextStyle(fontWeight: FontWeight.w500)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'QR name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dataCtrl,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(labelText: 'QR data'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                final data = dataCtrl.text.trim();
                if (name.isEmpty || data.isEmpty) return;
                Navigator.pop(
                  dialogContext,
                  QRItem(
                    id: _item.id,
                    name: name,
                    category: _item.category,
                    data: data,
                    description: descCtrl.text.trim().isEmpty
                        ? null
                        : descCtrl.text.trim(),
                    sourceImagePath: _item.sourceImagePath,
                    isFavourite: _item.isFavourite,
                    isOffline: _item.isOffline,
                    createdAt: _item.createdAt,
                    lastUsed: _item.lastUsed,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameCtrl.dispose();
    dataCtrl.dispose();
    descCtrl.dispose();

    if (updated == null || !mounted) return;

    QRRepository.instance.update(updated);
    setState(() => _item = updated);
    _showMessage('QR updated');
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete QR?',
            style: TextStyle(fontWeight: FontWeight.w500)),
        content: const Text('This QR code will be permanently removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              QRRepository.instance.delete(_item.id);
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.red,
              minimumSize: const Size(80, 40),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _shareQr() {
    Share.share('${_item.name}\n${_item.data}', subject: _item.name);
  }

  Future<void> _downloadQr() async {
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('QR is not ready');

      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw StateError('Could not render QR');

      final bytes = Uint8List.view(byteData.buffer);
      await ImageGallerySaver.saveImage(bytes,
          quality: 100, name: 'apnaqr_${_item.id}');

      if (!mounted) return;
      _showMessage('QR saved to gallery');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Download is not supported on this device');
    }
  }

  Future<void> _copyData() async {
    await Clipboard.setData(ClipboardData(text: _item.data));
    if (!mounted) return;
    _showMessage('QR data copied');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderColor, width: 0.5),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppTheme.primary),
            const SizedBox(height: 6),
            Text(
              label,
              style:
                  const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final int maxLines;
  final bool showDivider;

  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.maxLines = 1,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 90,
                child: Text(
                  label,
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    color: valueColor ?? Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
