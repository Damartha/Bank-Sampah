class Membership {
  final int id;
  final int userId;
  final String invoiceNumber;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? paymentUrl;

  Membership({
    required this.id,
    required this.userId,
    required this.invoiceNumber,
    required this.createdAt,
    required this.updatedAt,
    this.paymentUrl,
  });

  factory Membership.fromJson(Map<String, dynamic> json) {
    return Membership(
      id: json['id'],
      userId: json['user_id'],
      invoiceNumber: json['invoice_number'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      paymentUrl: json['payment_url'], // bisa null
    );
  }
}
