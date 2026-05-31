enum QRCategory { payment, wifi, contact, website, business, other }

class QRItem {
  final String id;
  final String name;
  final QRCategory category;
  final String data; // The actual QR content/data
  final String? description;
  final String? sourceImagePath;
  final bool isFavourite;
  final bool isOffline;
  final DateTime createdAt;
  final DateTime? lastUsed;

  const QRItem({
    required this.id,
    required this.name,
    required this.category,
    required this.data,
    this.description,
    this.sourceImagePath,
    this.isFavourite = false,
    this.isOffline = true,
    required this.createdAt,
    this.lastUsed,
  });

  QRItem copyWith({
    String? name,
    QRCategory? category,
    String? data,
    String? description,
    String? sourceImagePath,
    bool? isFavourite,
    bool? isOffline,
    DateTime? lastUsed,
  }) {
    return QRItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      data: data ?? this.data,
      description: description ?? this.description,
      sourceImagePath: sourceImagePath ?? this.sourceImagePath,
      isFavourite: isFavourite ?? this.isFavourite,
      isOffline: isOffline ?? this.isOffline,
      createdAt: createdAt,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'data': data,
      'description': description,
      'sourceImagePath': sourceImagePath,
      'isFavourite': isFavourite,
      'isOffline': isOffline,
      'createdAt': createdAt.toIso8601String(),
      'lastUsed': lastUsed?.toIso8601String(),
    };
  }

  factory QRItem.fromMap(Map<dynamic, dynamic> map) {
    return QRItem(
      id: map['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: map['name']?.toString() ?? 'Untitled QR',
      category: QRCategory.values.firstWhere(
        (category) => category.name == map['category'],
        orElse: () => QRCategory.other,
      ),
      data: map['data']?.toString() ?? '',
      description: map['description']?.toString(),
      sourceImagePath: map['sourceImagePath']?.toString(),
      isFavourite: map['isFavourite'] == true,
      isOffline: map['isOffline'] != false,
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      lastUsed: DateTime.tryParse(map['lastUsed']?.toString() ?? ''),
    );
  }

  String get categoryLabel {
    switch (category) {
      case QRCategory.payment:
        return 'Payment';
      case QRCategory.wifi:
        return 'Wi-Fi';
      case QRCategory.contact:
        return 'Contact';
      case QRCategory.website:
        return 'Website';
      case QRCategory.business:
        return 'Business';
      case QRCategory.other:
        return 'Other';
    }
  }
}

// Sample data for the app
final List<QRItem> sampleQRItems = [
  QRItem(
    id: '1',
    name: 'PhonePe Payment',
    category: QRCategory.payment,
    data: 'upi://pay?pa=shivam@okicici&pn=Shivam+Singh',
    description: 'UPI • shivam@okicici',
    isFavourite: true,
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
    lastUsed: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  QRItem(
    id: '2',
    name: 'Google Pay UPI',
    category: QRCategory.payment,
    data: 'upi://pay?pa=shivam@oksbi&pn=Shivam+Singh',
    description: 'UPI • shivam@oksbi',
    isFavourite: true,
    createdAt: DateTime.now().subtract(const Duration(days: 8)),
    lastUsed: DateTime.now().subtract(const Duration(hours: 5)),
  ),
  QRItem(
    id: '3',
    name: 'Home Wi-Fi',
    category: QRCategory.wifi,
    data: 'WIFI:S:Jio_5G_Home;T:WPA;P:mypassword123;;',
    description: 'Wi-Fi • Jio_5G_Home',
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
  QRItem(
    id: '4',
    name: 'My Business Card',
    category: QRCategory.contact,
    data:
        'BEGIN:VCARD\nVERSION:3.0\nFN:Shivam Singh\nTEL:+919876543210\nEND:VCARD',
    description: 'Contact • vCard',
    createdAt: DateTime.now().subtract(const Duration(days: 3)),
  ),
  QRItem(
    id: '5',
    name: 'My Portfolio Site',
    category: QRCategory.website,
    data: 'https://shivam.dev',
    description: 'Website • shivam.dev',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  QRItem(
    id: '6',
    name: 'Shop QR',
    category: QRCategory.business,
    data: 'https://dukaan.io/shop/shivam',
    description: 'Business • Dukaan',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
];
