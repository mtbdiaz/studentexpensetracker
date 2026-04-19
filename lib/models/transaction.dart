class Transaction {
  final String id;
  final String orgId;
  final String title;
  final double amount;
  final String type; // 'income' or 'expense'
  final DateTime date;
  final String? receiptUrl;

  Transaction({
    required this.id,
    required this.orgId,
    required this.title,
    required this.amount,
    required this.type,
    required this.date,
    this.receiptUrl,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawOrgId = json['org_id'] ?? json['organization_id'];
    final rawTitle = json['description'] ?? json['title'] ?? 'Transaction';
    final rawType = json['type'] ?? json['transaction_type'] ?? 'expense';
    final rawDate = json['transaction_date'] ?? json['date'] ?? json['created_at'];
    final rawAmount = json['amount'] ?? json['value'] ?? 0;

    DateTime parseDate(dynamic value) {
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    double parseAmount(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return Transaction(
      id: rawId?.toString() ?? '',
      orgId: rawOrgId?.toString() ?? '',
      title: rawTitle.toString(),
      amount: parseAmount(rawAmount),
      type: rawType.toString().toLowerCase(),
      date: parseDate(rawDate),
      receiptUrl: json['receipt_url']?.toString(),
    );
  }
}