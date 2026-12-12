import 'user_model.dart';

double _d(dynamic v) => (v is num) ? v.toDouble() : double.tryParse('$v') ?? 0;

class OrderItem {
  final String bookId;
  final String title;
  final String author;
  final String coverImage;
  final double price;
  final int quantity;
  OrderItem({
    required this.bookId,
    required this.title,
    required this.author,
    required this.coverImage,
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        bookId: '${j['book'] ?? ''}',
        title: j['title'] ?? '',
        author: j['author'] ?? '',
        coverImage: j['coverImage'] ?? '',
        price: _d(j['price']),
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
      );
}

class TrackingStep {
  final String status;
  final String note;
  final DateTime? date;
  TrackingStep({required this.status, required this.note, this.date});

  factory TrackingStep.fromJson(Map<String, dynamic> j) => TrackingStep(
        status: j['status'] ?? '',
        note: j['note'] ?? '',
        date: j['date'] != null ? DateTime.tryParse('${j['date']}') : null,
      );
}

class OrderModel {
  final String id;
  final String orderNumber;
  final List<OrderItem> items;
  final Address shippingAddress;
  final String paymentMethod;
  final String paymentInfo;
  final double totalAmount;
  final String status;
  final List<TrackingStep> tracking;
  final DateTime? createdAt;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.items,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.paymentInfo,
    required this.totalAmount,
    required this.status,
    required this.tracking,
    this.createdAt,
  });

  bool get canCancel => status == 'Processing';
  int get totalQuantity => items.fold(0, (s, i) => s + i.quantity);

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
        id: '${j['id']}',
        orderNumber: j['orderNumber'] ?? '',
        items: (j['items'] as List? ?? []).map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e))).toList(),
        shippingAddress: Address.fromJson(Map<String, dynamic>.from(j['shippingAddress'] ?? {})),
        paymentMethod: j['paymentMethod'] ?? 'COD',
        paymentInfo: j['paymentInfo'] ?? '',
        totalAmount: _d(j['totalAmount']),
        status: j['status'] ?? 'Processing',
        tracking: (j['tracking'] as List? ?? []).map((e) => TrackingStep.fromJson(Map<String, dynamic>.from(e))).toList(),
        createdAt: j['createdAt'] != null ? DateTime.tryParse('${j['createdAt']}') : null,
      );
}
