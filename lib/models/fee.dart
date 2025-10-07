class Fee {
  final int? id;
  final int memberId;
  final double amount;
  final DateTime dueDate;
  final DateTime? paymentDate;
  final String status;
  final String? paymentMethod;
  final String? description;
  final double? discount;

  Fee({
    this.id,
    required this.memberId,
    required this.amount,
    required this.dueDate,
    this.paymentDate,
    this.status = 'Pending',
    this.paymentMethod,
    this.description,
    this.discount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'member_id': memberId,
      'amount': amount,
      'due_date': dueDate.toIso8601String(),
      'payment_date': paymentDate?.toIso8601String(),
      'status': status,
      'payment_method': paymentMethod,
      'description': description,
      'discount': discount,
    };
  }

  factory Fee.fromMap(Map<String, dynamic> map) {
    return Fee(
      id: map['id'],
      memberId: map['member_id'] ?? 0,
      amount: (map['amount'] ?? 0.0).toDouble(),
      dueDate: DateTime.parse(map['due_date']),
      paymentDate: map['payment_date'] != null
          ? DateTime.parse(map['payment_date'])
          : null,
      status: map['status'] ?? 'Pending',
      paymentMethod: map['payment_method'],
      description: map['description'],
      discount: map['discount']?.toDouble(),
    );
  }

  Fee copyWith({
    int? id,
    int? memberId,
    double? amount,
    DateTime? dueDate,
    DateTime? paymentDate,
    String? status,
    String? paymentMethod,
    String? description,
    double? discount,
  }) {
    return Fee(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      paymentDate: paymentDate ?? this.paymentDate,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      discount: discount ?? this.discount,
    );
  }

  double get finalAmount => amount - (discount ?? 0);
  bool get isPaid => status == 'Paid';
  bool get isOverdue => !isPaid && DateTime.now().isAfter(dueDate);
}
