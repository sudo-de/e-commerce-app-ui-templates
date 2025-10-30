import 'review.dart';

class Product {
  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.rating,
    required this.reviewsCount,
    required this.category,
    required this.description,
    required this.features,
    required this.specs,
    required this.images,
    required this.reviews,
    this.isFeatured = false,
    this.videoUrl,
  });

  final int id;
  final String name;
  final double price;
  final double rating;
  final int reviewsCount;
  final String category;
  final String description;
  final List<String> features;
  final Map<String, String> specs;
  final List<String> images;
  final List<Review> reviews;
  final bool isFeatured;
  final String? videoUrl;
}
