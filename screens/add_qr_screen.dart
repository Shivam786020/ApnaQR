import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:path_provider/path_provider.dart';

import '../models/qr_item.dart';
import '../services/qr_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'qr_detail_screen.dart';
import 'qr_scanner_screen.dart';

class AddQRScreen extends StatefulWidget {
  final ValueChanged<QRItem>? onSaved;

  const AddQRScreen({super.key, this.onSaved});

  @override
  State<AddQRScreen> createState() => _AddQRScreenState();
}

class _AddQRScreenState extends State<AddQRScreen> {
  QRCategory _selectedType = QRCategory.payment;
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  final _nameCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _displayNameCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _ssidCtrl = TextEditingController();
  final _wifiPassCtrl = TextEditingController();
  final _contactNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _businessNameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _upiCtrl.dispose();
    _displayNameCtrl.dispose();
    _urlCtrl.dispose();
    _ssidCtrl.dispose();
    _wifiPassCtrl.dispose();
    _contactNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _businessNameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Add new QR'),
        leading: Navigator.canPop(context) ? const BackButton() : null,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: _ImportCard(
                    icon: Icons.qr_code_scanner,
                    label: 'Scan QR',
                    desc: 'Use camera',
                    onTap: _launchScanner,
                  ),
                ),
                const SizedBox(width: 10),
             

    Expanded(
      child: _ImportCard(
        icon: Icons.upload_file_rounded,
        label: 'Upload QR',
        desc: 'Manual image',
        onTap: _uploadQrPhoto,
      ),
    ),
    const SizedBox(width: 10),

    Expanded(
      child: _ImportCard(
        icon: Icons.photo_library_outlined,
        label: 'Read QR',
        desc: 'Detect from image',
        onTap: _pickQRImage,
      ),
    ),
  ],
),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or create new',
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            const SectionLabel('Choose QR type'),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.45,
              children: [
                _TypeCard(
                  icon: Icons.currency_rupee,
                  iconColor: AppTheme.primaryDark,
                  iconBg: AppTheme.primaryLight,
                  label: 'Payment',
                  desc: 'UPI and wallets',
                  isSelected: _selectedType == QRCategory.payment,
                  onTap: () => _selectType(QRCategory.payment),
                ),
                _TypeCard(
                  icon: Icons.language,
                  iconColor: AppTheme.blue,
                  iconBg: AppTheme.blueLight,
                  label: 'Website',
                  desc: 'Any URL or link',
                  isSelected: _selectedType == QRCategory.website,
                  onTap: () => _selectType(QRCategory.website),
                ),
                _TypeCard(
                  icon: Icons.wifi,
                  iconColor: AppTheme.amber,
                  iconBg: AppTheme.amberLight,
                  label: 'Wi-Fi',
                  desc: 'Network access',
                  isSelected: _selectedType == QRCategory.wifi,
                  onTap: () => _selectType(QRCategory.wifi),
                ),
                _TypeCard(
                  icon: Icons.person_outline,
                  iconColor: AppTheme.purple,
                  iconBg: AppTheme.purpleLight,
                  label: 'Contact',
                  desc: 'vCard details',
                  isSelected: _selectedType == QRCategory.contact,
                  onTap: () => _selectType(QRCategory.contact),
                ),
                _TypeCard(
                  icon: Icons.store_outlined,
                  iconColor: AppTheme.amber,
                  iconBg: AppTheme.amberLight,
                  label: 'Business',
                  desc: 'Shop or profile',
                  isSelected: _selectedType == QRCategory.business,
                  onTap: () => _selectType(QRCategory.business),
                ),
                _TypeCard(
                  icon: Icons.notes_outlined,
                  iconColor: AppTheme.blue,
                  iconBg: AppTheme.blueLight,
                  label: 'Other',
                  desc: 'Plain text data',
                  isSelected: _selectedType == QRCategory.other,
                  onTap: () => _selectType(QRCategory.other),
                ),
              ],
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: KeyedSubtree(
                key: ValueKey(_selectedType),
                child: _buildForm(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _generateAndSave,
              icon: const Icon(Icons.qr_code, size: 18),
              label: const Text('Generate & save QR'),
            ),
          ],
        ),
      ),
    );
  }

  void _selectType(QRCategory type) {
    setState(() => _selectedType = type);
  }

  Widget _buildForm() {
    switch (_selectedType) {
      case QRCategory.payment:
        return _FormSection(children: [
          _FormField(
              label: 'QR name',
              hint: 'e.g. My PhonePe QR',
              controller: _nameCtrl,
              validator: _required),
          _FormField(
              label: 'UPI ID',
              hint: 'yourname@upi',
              controller: _upiCtrl,
              validator: _validateUpi),
          _FormField(
              label: 'Display name',
              hint: 'Shivam Singh',
              controller: _displayNameCtrl,
              validator: _required),
        ]);
      case QRCategory.website:
        return _FormSection(children: [
          _FormField(
              label: 'QR name',
              hint: 'e.g. My Portfolio',
              controller: _nameCtrl,
              validator: _required),
          _FormField(
            label: 'URL',
            hint: 'https://yoursite.com',
            controller: _urlCtrl,
            keyboardType: TextInputType.url,
            validator: _validateUrl,
          ),
        ]);
      case QRCategory.wifi:
        return _FormSection(children: [
          _FormField(
              label: 'QR name',
              hint: 'e.g. Home Wi-Fi',
              controller: _nameCtrl,
              validator: _required),
          _FormField(
              label: 'Network name (SSID)',
              hint: 'Jio_5G_Home',
              controller: _ssidCtrl,
              validator: _required),
          _FormField(
              label: 'Password',
              hint: 'Wi-Fi password',
              controller: _wifiPassCtrl,
              obscure: true),
        ]);
      case QRCategory.contact:
        return _FormSection(children: [
          _FormField(
              label: 'Full name',
              hint: 'Shivam Singh',
              controller: _contactNameCtrl,
              validator: _required),
          _FormField(
            label: 'Phone number',
            hint: '+91 98765 43210',
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            validator: _required,
          ),
          _FormField(
            label: 'Email (optional)',
            hint: 'shivam@email.com',
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            validator: _validateOptionalEmail,
          ),
        ]);
      case QRCategory.business:
        return _FormSection(children: [
          _FormField(
              label: 'QR name',
              hint: 'e.g. Shop QR',
              controller: _nameCtrl,
              validator: _required),
          _FormField(
              label: 'Business name',
              hint: 'Apna Store',
              controller: _businessNameCtrl,
              validator: _required),
          _FormField(
            label: 'Business link',
            hint: 'https://yourstore.com',
            controller: _urlCtrl,
            keyboardType: TextInputType.url,
            validator: _validateUrl,
          ),
        ]);
      case QRCategory.other:
        return _FormSection(children: [
          _FormField(
              label: 'QR name',
              hint: 'e.g. Important note',
              controller: _nameCtrl,
              validator: _required),
          _FormField(
            label: 'QR data',
            hint: 'Paste any text, link, code, or note',
            controller: _notesCtrl,
            validator: _required,
            maxLines: 4,
          ),
        ]);
    }
  }
Future<void> _uploadQrPhoto() async {
  try {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );

    if (image == null || !mounted) return;

    final name = await _askForImportedQrName(
      suggestedName: 'My QR Image',
      source: 'Uploaded',
    );

    if (name == null || !mounted) return;

    final savedPath = await _saveImportedPhoto(image);

    final item = QRRepository.instance.createItem(
      name: name,
      category: QRCategory.other,
      data: 'manual_qr_image',
      description: 'Uploaded QR photo',
      sourceImagePath: savedPath,
    );

    QRRepository.instance.add(item);

    if (!mounted) return;

widget.onSaved?.call(item);

_showSavedMessage('QR photo uploaded successfully');

Future.delayed(const Duration(milliseconds: 300), () {
  if (mounted) {
    _openDetail(item);
  }
});
  } catch (e) {
    _showSavedMessage('Could not upload photo');
  }
}
  Future<void> _launchScanner() async {
    final scannedData = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QRScannerScreen()),
    );

    if (!mounted || scannedData == null || scannedData.trim().isEmpty) return;

    await _saveImportedQr(scannedData, source: 'Scanned');
  }

  Future<void> _pickQRImage() async {
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );

      if (!mounted || image == null) return;

      final controller = MobileScannerController();
      BarcodeCapture? capture;
      try {
        capture = await controller.analyzeImage(image.path);
      } finally {
        await controller.dispose();
      }

      final data = _firstBarcodeValue(capture);
      if (!mounted) return;

      if (data == null) {
        _showSavedMessage('No QR code found in that photo');
        return;
      }

      await _saveImportedQr(data, source: 'Photo', sourceImage: image);
    } catch (_) {
      if (!mounted) return;
      _showSavedMessage('Could not read a QR code from this photo');
    }
  }

  String? _firstBarcodeValue(BarcodeCapture? capture) {
    if (capture == null || capture.barcodes.isEmpty) return null;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();
      if (value != null && value.isNotEmpty) return value;
    }

    return null;
  }

  Future<void> _saveImportedQr(
    String qrData, {
    required String source,
    XFile? sourceImage,
  }) async {
    final data = qrData.trim();
    if (data.isEmpty) return;

    final category = _detectCategory(data);
    final name = await _askForImportedQrName(
      suggestedName: _importedName(data, source),
      source: source,
    );

    if (!mounted || name == null) return;

    final savedImagePath =
        sourceImage == null ? null : await _saveImportedPhoto(sourceImage);
    if (!mounted) return;

    final item = QRRepository.instance.createItem(
      name: name,
      category: category,
      data: data,
      description: _importedDescription(data, category, source),
      sourceImagePath: savedImagePath,
    );

    QRRepository.instance.add(item);
    widget.onSaved?.call(item);
    _showSavedMessage(
      sourceImage == null || savedImagePath != null
          ? '$source QR saved'
          : '$source QR saved, but photo copy failed',
    );
    _openDetail(item);
  }

  Future<String?> _askForImportedQrName({
    required String suggestedName,
    required String source,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: suggestedName);

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Name this $source QR',
              style: const TextStyle(fontWeight: FontWeight.w500)),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: nameCtrl,
              autofocus: true,
              textInputAction: TextInputAction.done,
              validator: _required,
              decoration: const InputDecoration(
                labelText: 'QR name',
                hintText: 'e.g. My shop payment QR',
              ),
              onFieldSubmitted: (_) {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, nameCtrl.text.trim());
                }
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, nameCtrl.text.trim());
                }
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameCtrl.dispose();
    return name;
  }

  Future<String?> _saveImportedPhoto(XFile image) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final separator = directory.path.contains(r'\') ? r'\' : '/';
      final destination =
          '${directory.path}$separator${_savedImageName(image)}';
      await image.saveTo(destination);
      return destination;
    } catch (_) {
      return null;
    }
  }

  String _savedImageName(XFile image) {
    final extension = _imageExtension(image);
    return 'apnaqr_imported_${DateTime.now().microsecondsSinceEpoch}$extension';
  }

  String _imageExtension(XFile image) {
    final source = image.name.trim().isNotEmpty ? image.name : image.path;
    final match = RegExp(r'\.[A-Za-z0-9]+$').firstMatch(source);
    final extension = match?.group(0)?.toLowerCase();
    return extension == null || extension.length > 6 ? '.jpg' : extension;
  }

  QRCategory _detectCategory(String data) {
    final trimmed = data.trim();
    final lower = trimmed.toLowerCase();

    if (lower.startsWith('upi://')) return QRCategory.payment;
    if (lower.startsWith('wifi:')) return QRCategory.wifi;
    if (lower.contains('begin:vcard')) return QRCategory.contact;
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return QRCategory.website;
    }
    return QRCategory.other;
  }

  String _importedName(String data, String source) {
    final category = _detectCategory(data);
    switch (category) {
      case QRCategory.payment:
        return '$source payment QR';
      case QRCategory.wifi:
        return '$source Wi-Fi QR';
      case QRCategory.contact:
        return '$source contact QR';
      case QRCategory.website:
        final host = Uri.tryParse(data)?.host;
        return host == null || host.isEmpty ? '$source website QR' : host;
      case QRCategory.business:
        return '$source business QR';
      case QRCategory.other:
        return '$source QR';
    }
  }

  String _importedDescription(
    String data,
    QRCategory category,
    String source,
  ) {
    switch (category) {
      case QRCategory.payment:
        final uri = Uri.tryParse(data);
        return 'UPI - ${uri?.queryParameters['pa'] ?? 'payment QR'}';
      case QRCategory.wifi:
        final ssid = RegExp(r'S:([^;]+)').firstMatch(data)?.group(1);
        return 'Wi-Fi - ${ssid ?? 'network QR'}';
      case QRCategory.contact:
        return 'Contact - imported from $source';
      case QRCategory.website:
        final host = Uri.tryParse(data)?.host;
        return 'Website - ${host?.isEmpty == false ? host : 'imported link'}';
      case QRCategory.business:
        return 'Business - imported from $source';
      case QRCategory.other:
        return 'Imported from $source';
    }
  }

  void _generateAndSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final item = _buildItem();
    QRRepository.instance.add(item);
    widget.onSaved?.call(item);
    _clearForm();
    _showSavedMessage('QR generated and saved');
    _openDetail(item);
  }

  QRItem _buildItem() {
    final name = _itemName();

    return QRRepository.instance.createItem(
      name: name,
      category: _selectedType,
      data: _qrData(),
      description: _description(),
    );
  }

  String _itemName() {
    if (_selectedType == QRCategory.contact) {
      return _contactNameCtrl.text.trim();
    }
    return _nameCtrl.text.trim();
  }

  String _qrData() {
    switch (_selectedType) {
      case QRCategory.payment:
        return Uri(
          scheme: 'upi',
          host: 'pay',
          queryParameters: {
            'pa': _upiCtrl.text.trim(),
            'pn': _displayNameCtrl.text.trim(),
          },
        ).toString();
      case QRCategory.website:
      case QRCategory.business:
        return _normalizeUrl(_urlCtrl.text);
      case QRCategory.wifi:
        final ssid = _escapeWifi(_ssidCtrl.text.trim());
        final password = _escapeWifi(_wifiPassCtrl.text.trim());
        return 'WIFI:T:WPA;S:$ssid;P:$password;;';
      case QRCategory.contact:
        final email = _emailCtrl.text.trim();
        return [
          'BEGIN:VCARD',
          'VERSION:3.0',
          'FN:${_contactNameCtrl.text.trim()}',
          'TEL:${_phoneCtrl.text.trim()}',
          if (email.isNotEmpty) 'EMAIL:$email',
          'END:VCARD',
        ].join('\n');
      case QRCategory.other:
        return _notesCtrl.text.trim();
    }
  }

  String _description() {
    switch (_selectedType) {
      case QRCategory.payment:
        return 'UPI - ${_upiCtrl.text.trim()}';
      case QRCategory.website:
        return 'Website - ${Uri.parse(_normalizeUrl(_urlCtrl.text)).host}';
      case QRCategory.wifi:
        return 'Wi-Fi - ${_ssidCtrl.text.trim()}';
      case QRCategory.contact:
        return 'Contact - ${_phoneCtrl.text.trim()}';
      case QRCategory.business:
        return 'Business - ${_businessNameCtrl.text.trim()}';
      case QRCategory.other:
        return 'Custom data';
    }
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Required' : null;
  }

  String? _validateUpi(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Required';
    if (!text.contains('@') || text.length < 5) return 'Enter a valid UPI ID';
    return null;
  }

  String? _validateUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Required';
    final uri = Uri.tryParse(_normalizeUrl(text));
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return 'Enter a valid URL';
    }
    return null;
  }

  String? _validateOptionalEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!text.contains('@') || !text.contains('.')) {
      return 'Enter a valid email';
    }
    return null;
  }

  String _normalizeUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  String _escapeWifi(String value) {
    return value
        .replaceAll('\\', '\\\\')
        .replaceAll(';', r'\;')
        .replaceAll(',', r'\,')
        .replaceAll(':', r'\:');
  }

  void _clearForm() {
    _nameCtrl.clear();
    _upiCtrl.clear();
    _displayNameCtrl.clear();
    _urlCtrl.clear();
    _ssidCtrl.clear();
    _wifiPassCtrl.clear();
    _contactNameCtrl.clear();
    _phoneCtrl.clear();
    _emailCtrl.clear();
    _businessNameCtrl.clear();
    _notesCtrl.clear();
  }

  void _showSavedMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _openDetail(QRItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QRDetailScreen(item: item)),
    );
  }
}

class _ImportCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String desc;
  final VoidCallback onTap;

  const _ImportCard({
    required this.icon,
    required this.label,
    required this.desc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor, width: 0.5),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppTheme.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppTheme.primary),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              desc,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String desc;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.desc,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.borderColor,
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: iconBg, borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, color: iconColor, size: 17),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87),
            ),
            Text(desc,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  final List<Widget> children;

  const _FormSection({required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children.expand((w) => [w, const SizedBox(height: 12)]).toList()
        ..removeLast(),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool obscure;
  final int maxLines;
  final FormFieldValidator<String>? validator;

  const _FormField({
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          validator: validator,
          maxLines: obscure ? 1 : maxLines,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}
