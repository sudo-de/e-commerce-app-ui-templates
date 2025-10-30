import 'package:flutter/material.dart';

import '../../data/models/review.dart';

class ReviewsSection extends StatefulWidget {
  const ReviewsSection({super.key, required this.reviews});

  final List<Review> reviews;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  String _selectedFilter = 'Most recent';

  List<Review> get _sortedReviews {
    final reviews = List<Review>.from(widget.reviews);
    if (_selectedFilter == 'Top rated') {
      reviews.sort((a, b) => b.rating.compareTo(a.rating));
    } else {
      reviews.sort((a, b) => b.date.compareTo(a.date));
    }
    return reviews;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reviews = _sortedReviews;

    if (reviews.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reviews', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          _FilterChips(
            selected: _selectedFilter,
            onChanged: (value) => setState(() => _selectedFilter = value),
          ),
          const SizedBox(height: 12),
          Text('Be the first to leave a review!', style: theme.textTheme.bodyMedium),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Reviews (${reviews.length})', style: theme.textTheme.titleMedium),
            _FilterChips(
              selected: _selectedFilter,
              onChanged: (value) => setState(() => _selectedFilter = value),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...reviews.map((review) => _ReviewCard(review: review)).toList(),
      ],
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onChanged});

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final options = const ['Most recent', 'Top rated'];
    return Wrap(
      spacing: 8,
      children: options
          .map(
            (option) => ChoiceChip(
              label: Text(option),
              selected: selected == option,
              onSelected: (_) => onChanged(option),
              selectedColor: theme.colorScheme.primary.withOpacity(0.2),
              showCheckmark: false,
            ),
          )
          .toList(),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormatter = MaterialLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  child: Text(review.author.substring(0, 1)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.author, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        dateFormatter.formatMediumDate(review.date),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Row(
                  children: List.generate(5, (index) {
                    final active = review.rating - index > 0.5;
                    return Icon(
                      active ? Icons.star : Icons.star_border,
                      size: 18,
                      color: Colors.amber.shade400,
                    );
                  }),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              review.content,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
