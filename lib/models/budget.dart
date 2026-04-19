class Budget {
  final String id;
  final String orgId;
  final String academicYear;
  final double amount;

  Budget({
    required this.id,
    required this.orgId,
    required this.academicYear,
    required this.amount,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final rawOrgId = json['org_id'];
    final rawAcademicYear = json['academic_year'] ?? json['year'] ?? '';
    final rawAmount = json['amount'] ?? json['budget_amount'] ?? json['total_amount'] ?? 0;

    double parseAmount(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return Budget(
      id: rawId?.toString() ?? '',
      orgId: rawOrgId?.toString() ?? '',
      academicYear: rawAcademicYear.toString(),
      amount: parseAmount(rawAmount),
    );
  }
}
