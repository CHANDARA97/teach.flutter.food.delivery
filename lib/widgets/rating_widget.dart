import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class RatingWidget extends StatelessWidget {
  final double rating;
  final double itemSize;
  final bool allowHalfRating;
  final bool ignoreGestures;
  final Function(double)? onRatingUpdate;
  final Color? activeColor;
  final Color? inactiveColor;

  const RatingWidget({
    super.key,
    required this.rating,
    this.itemSize = 20.0,
    this.allowHalfRating = true,
    this.ignoreGestures = true,
    this.onRatingUpdate,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      initialRating: rating,
      minRating: 0,
      allowHalfRating: allowHalfRating,
      ignoreGestures: ignoreGestures,
      itemCount: 5,
      itemSize: itemSize,
      itemBuilder: (context, index) =>
          Icon(Icons.star, color: activeColor ?? Colors.amber),
      unratedColor: inactiveColor ?? Colors.grey[300],
      onRatingUpdate: onRatingUpdate ?? (rating) {},
    );
  }
}

class RatingDisplay extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final double starSize;
  final bool showReviewCount;

  const RatingDisplay({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.starSize = 16.0,
    this.showReviewCount = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RatingWidget(rating: rating, itemSize: starSize, ignoreGestures: true),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: starSize * 0.8,
            color: Colors.grey[700],
          ),
        ),
        if (showReviewCount && reviewCount > 0) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewCount)',
            style: TextStyle(fontSize: starSize * 0.7, color: Colors.grey[600]),
          ),
        ],
      ],
    );
  }
}

class RatingInput extends StatefulWidget {
  final double initialRating;
  final Function(double) onRatingChanged;
  final String? title;
  final String? subtitle;
  final double starSize;

  const RatingInput({
    super.key,
    this.initialRating = 0.0,
    required this.onRatingChanged,
    this.title,
    this.subtitle,
    this.starSize = 32.0,
  });

  @override
  State<RatingInput> createState() => _RatingInputState();
}

class _RatingInputState extends State<RatingInput> {
  double _currentRating = 0.0;

  @override
  void initState() {
    super.initState();
    _currentRating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title != null) ...[
          Text(
            widget.title!,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
        ],
        if (widget.subtitle != null) ...[
          Text(
            widget.subtitle!,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
        ],
        Center(
          child: RatingBar.builder(
            initialRating: _currentRating,
            minRating: 1,
            allowHalfRating: false,
            ignoreGestures: false,
            itemCount: 5,
            itemSize: widget.starSize,
            itemBuilder: (context, index) =>
                const Icon(Icons.star, color: Colors.amber),
            unratedColor: Colors.grey[300],
            onRatingUpdate: (rating) {
              setState(() {
                _currentRating = rating;
              });
              widget.onRatingChanged(rating);
            },
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            _getRatingText(_currentRating),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: _getRatingColor(_currentRating),
            ),
          ),
        ),
      ],
    );
  }

  String _getRatingText(double rating) {
    switch (rating.toInt()) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return 'Tap to rate';
    }
  }

  Color _getRatingColor(double rating) {
    switch (rating.toInt()) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow[700]!;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

class RatingBreakdown extends StatelessWidget {
  final Map<int, int> ratingCounts;
  final int totalReviews;

  const RatingBreakdown({
    super.key,
    required this.ratingCounts,
    required this.totalReviews,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int stars = 5; stars >= 1; stars--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Text(
                  '$stars',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.star, size: 16, color: Colors.amber),
                const SizedBox(width: 8),
                Expanded(
                  child: LinearProgressIndicator(
                    value: totalReviews > 0
                        ? (ratingCounts[stars] ?? 0) / totalReviews
                        : 0,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.amber[600]!,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 30,
                  child: Text(
                    '${ratingCounts[stars] ?? 0}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
