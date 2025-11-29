class JobCard {
  final String id;
  final String productName;
  final int targetQty;

  JobCard({
    required this.id,
    required this.productName,
    required this.targetQty,
  });

  factory JobCard.fromJson(Map<String, dynamic> json) {
    return JobCard(
      id: json['id'],
      productName: json['productName'],
      targetQty: json['targetQty'],
    );
  }
}