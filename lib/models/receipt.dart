class Receipt {
  final String id;
  final String transactionId;
  final String imageUrl;
  final double? subtotal;
  final double? tax;
  final double? total;

  Receipt({
    required this.id,
    required this.transactionId,
    required this.imageUrl,
    this.subtotal,
    this.tax,
    this.total,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'] as String,
      transactionId: json['transaction_id'] as String,
      imageUrl: json['image_url'] as String,
      subtotal: json['subtotal'] != null ? (json['subtotal'] as num).toDouble() : null,
      tax: json['tax'] != null ? (json['tax'] as num).toDouble() : null,
      total: json['total'] != null ? (json['total'] as num).toDouble() : null,
    );
  }
}