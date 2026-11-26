class Review {
  const Review({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    required this.date,
  });

  final double rating;
  final String comment;
  final String reviewerName;
  final DateTime date;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        rating: (json['rating'] as num).toDouble(),
        comment: json['comment'] as String,
        reviewerName: json['reviewerName'] as String,
        date: DateTime.parse(json['date'] as String),
      );
}