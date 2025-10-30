class Review {
  Review({
    required this.author,
    required this.rating,
    required this.content,
    required this.date,
    this.verified = false,
  });

  final String author;
  final double rating;
  final String content;
  final DateTime date;
  final bool verified;
}
