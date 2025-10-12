import 'package:flutter/material.dart';
import '../models/review.dart';
import '../widgets/rating_widget.dart';

class ReviewsScreen extends StatefulWidget {
  final String restaurantId;

  const ReviewsScreen({super.key, required this.restaurantId});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;
  double _averageRating = 0.0;
  int _totalReviews = 0;
  Map<int, int> _ratingBreakdown = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadReviews();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Mock reviews data
      _reviews = [
        Review(
          id: '1',
          userId: 'user1',
          userName: 'John Doe',
          userAvatar: '',
          restaurantId: widget.restaurantId,
          rating: 5.0,
          comment:
              'Amazing food! The pizza was fresh and delicious. Delivery was quick too. Highly recommended!',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          photos: [],
          helpfulCount: 12,
        ),
        Review(
          id: '2',
          userId: 'user2',
          userName: 'Sarah Smith',
          userAvatar: '',
          restaurantId: widget.restaurantId,
          rating: 4.0,
          comment:
              'Good food overall. The burger was tasty but could use more seasoning. Service was friendly.',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          photos: [],
          helpfulCount: 8,
        ),
        Review(
          id: '3',
          userId: 'user3',
          userName: 'Mike Johnson',
          userAvatar: '',
          restaurantId: widget.restaurantId,
          rating: 3.0,
          comment:
              'Average experience. Food was okay but took longer than expected. Could be better.',
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
          photos: [],
          helpfulCount: 3,
        ),
        Review(
          id: '4',
          userId: 'user4',
          userName: 'Emma Wilson',
          userAvatar: '',
          restaurantId: widget.restaurantId,
          rating: 5.0,
          comment:
              'Excellent sushi! Fresh ingredients and great presentation. Will definitely order again.',
          createdAt: DateTime.now().subtract(const Duration(days: 12)),
          photos: [],
          helpfulCount: 15,
        ),
        Review(
          id: '5',
          userId: 'user5',
          userName: 'David Brown',
          userAvatar: '',
          restaurantId: widget.restaurantId,
          rating: 2.0,
          comment:
              'Not satisfied with the quality. Food was cold when delivered and packaging was poor.',
          createdAt: DateTime.now().subtract(const Duration(days: 15)),
          photos: [],
          helpfulCount: 1,
        ),
      ];

      _calculateRatingStats();

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _calculateRatingStats() {
    _totalReviews = _reviews.length;

    if (_totalReviews == 0) {
      _averageRating = 0.0;
      _ratingBreakdown = {};
      return;
    }

    // Calculate average rating
    double totalRating = _reviews.fold(
      0.0,
      (sum, review) => sum + review.rating,
    );
    _averageRating = totalRating / _totalReviews;

    // Calculate rating breakdown
    _ratingBreakdown = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (Review review in _reviews) {
      _ratingBreakdown[review.rating.toInt()] =
          (_ratingBreakdown[review.rating.toInt()] ?? 0) + 1;
    }
  }

  void _showWriteReviewDialog() {
    showDialog(
      context: context,
      builder: (context) => _WriteReviewDialog(
        restaurantId: widget.restaurantId,
        onReviewSubmitted: (review) {
          setState(() {
            _reviews.insert(0, review);
            _calculateRatingStats();
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reviews & Ratings'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Reviews'),
            Tab(text: 'Write Review'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildReviewsTab(), _buildWriteReviewTab()],
      ),
    );
  }

  Widget _buildReviewsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_reviews.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        // Rating Summary
        _buildRatingSummary(),

        // Reviews List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _reviews.length,
            itemBuilder: (context, index) {
              return _buildReviewCard(_reviews[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRatingSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Column(
        children: [
          Row(
            children: [
              // Average Rating
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Text(
                      _averageRating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    RatingWidget(
                      rating: _averageRating,
                      itemSize: 24,
                      ignoreGestures: true,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_totalReviews reviews',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Rating Breakdown
              Expanded(
                flex: 3,
                child: RatingBreakdown(
                  ratingCounts: _ratingBreakdown,
                  totalReviews: _totalReviews,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showWriteReviewDialog,
              icon: const Icon(Icons.edit),
              label: const Text('Write a Review'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Review review) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info and Rating
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Text(
                    review.userName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.userName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        review.timeAgo,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                RatingWidget(
                  rating: review.rating,
                  itemSize: 18,
                  ignoreGestures: true,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Review Comment
            Text(review.comment, style: const TextStyle(fontSize: 14)),

            // Photos (if any)
            if (review.photos.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: review.photos.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 80,
                      height: 80,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.image, color: Colors.grey),
                    );
                  },
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Helpful Button
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    // Mark as helpful
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Thanks for your feedback!'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.thumb_up_outlined),
                  label: Text('Helpful (${review.helpfulCount})'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWriteReviewTab() {
    return _WriteReviewForm(
      restaurantId: widget.restaurantId,
      onReviewSubmitted: (review) {
        setState(() {
          _reviews.insert(0, review);
          _calculateRatingStats();
        });
        _tabController.animateTo(0); // Switch to reviews tab
      },
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: Colors.red[400]),
          const SizedBox(height: 16),
          Text(
            'Failed to load reviews',
            style: TextStyle(fontSize: 18, color: Colors.grey[700]),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage!,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loadReviews, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.rate_review_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No reviews yet',
            style: TextStyle(fontSize: 18, color: Colors.grey[700]),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first to review this restaurant!',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _showWriteReviewDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Write First Review'),
          ),
        ],
      ),
    );
  }
}

class _WriteReviewDialog extends StatelessWidget {
  final String restaurantId;
  final Function(Review) onReviewSubmitted;

  const _WriteReviewDialog({
    required this.restaurantId,
    required this.onReviewSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(16),
        child: _WriteReviewForm(
          restaurantId: restaurantId,
          onReviewSubmitted: (review) {
            onReviewSubmitted(review);
            Navigator.pop(context);
          },
          isDialog: true,
        ),
      ),
    );
  }
}

class _WriteReviewForm extends StatefulWidget {
  final String restaurantId;
  final Function(Review) onReviewSubmitted;
  final bool isDialog;

  const _WriteReviewForm({
    required this.restaurantId,
    required this.onReviewSubmitted,
    this.isDialog = false,
  });

  @override
  State<_WriteReviewForm> createState() => _WriteReviewFormState();
}

class _WriteReviewFormState extends State<_WriteReviewForm> {
  final TextEditingController _commentController = TextEditingController();
  double _rating = 0.0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write a comment'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 1000));

      final review = Review(
        id: 'review_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'current_user',
        userName: 'You',
        userAvatar: '',
        restaurantId: widget.restaurantId,
        rating: _rating,
        comment: _commentController.text.trim(),
        createdAt: DateTime.now(),
        photos: [],
        helpfulCount: 0,
      );

      widget.onReviewSubmitted(review);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Reset form
        setState(() {
          _rating = 0.0;
          _commentController.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit review: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: widget.isDialog ? EdgeInsets.zero : const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.isDialog) ...[
            Text(
              'Write a Review',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
          ],

          // Rating Input
          RatingInput(
            initialRating: _rating,
            onRatingChanged: (rating) {
              setState(() {
                _rating = rating;
              });
            },
            title: 'Rate your experience',
            subtitle: 'Tap a star to rate',
          ),
          const SizedBox(height: 24),

          // Comment Input
          Text(
            'Write your review',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commentController,
            decoration: const InputDecoration(
              hintText: 'Tell others about your experience...',
              border: OutlineInputBorder(),
            ),
            maxLines: 4,
            maxLength: 500,
          ),
          const SizedBox(height: 16),

          // Submit Button
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitReview,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: _isSubmitting
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('Submitting...'),
                    ],
                  )
                : const Text(
                    'Submit Review',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),

          if (widget.isDialog) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ],
      ),
    );
  }
}
