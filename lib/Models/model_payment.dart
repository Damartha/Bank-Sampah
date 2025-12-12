class Payment {
  final String paymentUrl;

  Payment({required this.paymentUrl});

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      paymentUrl: json['payment_url'] ?? '',
    );
  }
}
