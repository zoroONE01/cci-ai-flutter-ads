import 'package:flutter/material.dart';
import '../../constants/constants.dart';

/// Comment item data model
class AppCommentItem {
  final String id;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final DateTime createdAt;
  final int likeCount;
  final bool isLiked;
  final List<AppCommentItem>? replies;

  const AppCommentItem({
    required this.id,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    required this.createdAt,
    this.likeCount = 0,
    this.isLiked = false,
    this.replies,
  });
}

/// Comment widget for displaying user comments
class AppComment extends StatelessWidget {
  const AppComment({
    super.key,
    required this.comment,
    this.onLike,
    this.onReply,
    this.onReport,
  });

  final AppCommentItem comment;
  final VoidCallback? onLike;
  final VoidCallback? onReply;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          _buildAvatar(),
          const SizedBox(width: AppSpacing.sm),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author name and time
                Row(
                  children: [
                    Text(
                      comment.authorName,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: AppTypography.fontSize13,
                        fontWeight: AppTypography.semiBold,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      _formatTime(comment.createdAt),
                      style: TextStyle(
                        color: AppColors.grey400,
                        fontSize: AppTypography.fontSize11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                // Comment content
                Text(
                  comment.content,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: AppTypography.fontSize14,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Action buttons
                Row(
                  children: [
                    _buildActionButton(
                      icon: comment.isLiked
                          ? Icons.favorite
                          : Icons.favorite_border,
                      label: comment.likeCount > 0
                          ? comment.likeCount.toString()
                          : 'Thích',
                      isActive: comment.isLiked,
                      onTap: onLike,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _buildActionButton(
                      icon: Icons.reply,
                      label: 'Trả lời',
                      onTap: onReply,
                    ),
                    const Spacer(),
                    if (onReport != null)
                      _buildActionButton(
                        icon: Icons.more_horiz,
                        label: '',
                        onTap: onReport,
                      ),
                  ],
                ),
                // Replies
                if (comment.replies != null && comment.replies!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.only(left: AppSpacing.md),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: AppColors.grey200, width: 2),
                      ),
                    ),
                    child: Column(
                      children: comment.replies!
                          .map((reply) => AppComment(
                                comment: reply,
                                onLike: onLike,
                                onReply: onReply,
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      radius: 18,
      backgroundColor: AppColors.grey100,
      backgroundImage: comment.authorAvatar != null
          ? NetworkImage(comment.authorAvatar!)
          : null,
      child: comment.authorAvatar == null
          ? Text(
              comment.authorName.isNotEmpty
                  ? comment.authorName[0].toUpperCase()
                  : '?',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppTypography.fontSize14,
              ),
            )
          : null,
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: AppSpacing.iconXs,
            color: isActive ? AppColors.primary : AppColors.grey400,
          ),
          if (label.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.xxs),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppColors.primary : AppColors.grey400,
                fontSize: AppTypography.fontSize12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} ngày trước';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} phút trước';
    } else {
      return 'Vừa xong';
    }
  }
}

/// Comment form widget for creating new comments
class AppCommentForm extends StatefulWidget {
  const AppCommentForm({
    super.key,
    this.initialValue,
    this.onSubmit,
    this.onCancel,
    this.placeholder = 'Viết bình luận...',
  });

  final String? initialValue;
  final ValueChanged<String>? onSubmit;
  final VoidCallback? onCancel;
  final String placeholder;

  @override
  State<AppCommentForm> createState() => _AppCommentFormState();
}

class _AppCommentFormState extends State<AppCommentForm> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.grey200),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: widget.placeholder,
                hintStyle: TextStyle(
                  color: AppColors.grey400,
                  fontSize: AppTypography.fontSize14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
                  borderSide: BorderSide(color: AppColors.grey200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
                  borderSide: BorderSide(color: AppColors.grey200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
                  borderSide: BorderSide(color: AppColors.primary),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
              ),
              maxLines: 3,
              minLines: 1,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            onPressed: () {
              widget.onSubmit?.call(_controller.text);
              _controller.clear();
            },
            icon: Icon(
              Icons.send,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Rating stars widget
class AppRatingStars extends StatelessWidget {
  const AppRatingStars({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.size = AppSpacing.iconSm,
    this.activeColor = AppColors.warning,
    this.inactiveColor = AppColors.grey200,
    this.onRatingChanged,
  });

  final double rating;
  final int maxRating;
  final double size;
  final Color activeColor;
  final Color inactiveColor;
  final ValueChanged<double>? onRatingChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxRating, (index) {
        final starValue = index + 1;
        final isActive = starValue <= rating;
        final isHalf = starValue > rating && starValue - 0.5 <= rating;

        return GestureDetector(
          onTap: () {
            onRatingChanged?.call(starValue.toDouble());
          },
          child: Icon(
            isActive
                ? Icons.star
                : isHalf
                    ? Icons.star_half
                    : Icons.star_border,
            size: size,
            color: isActive || isHalf ? activeColor : inactiveColor,
          ),
        );
      }),
    );
  }
}

/// Rating summary widget
class AppRatingSummary extends StatelessWidget {
  const AppRatingSummary({
    super.key,
    required this.averageRating,
    this.totalReviews = 0,
    this.ratingDistribution = const {},
  });

  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          // Average rating
          Column(
            children: [
              Text(
                averageRating.toStringAsFixed(1),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: AppTypography.fontSize36,
                  fontWeight: AppTypography.bold,
                ),
              ),
              AppRatingStars(
                rating: averageRating,
                size: AppSpacing.iconSm,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '$totalReviews đánh giá',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppTypography.fontSize12,
                ),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.lg),
          // Rating distribution bars
          Expanded(
            child: Column(
              children: [5, 4, 3, 2, 1].map((star) {
                final count = ratingDistribution[star] ?? 0;
                final percentage = totalReviews > 0
                    ? (count / totalReviews)
                    : 0.0;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        '$star',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppTypography.fontSize12,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.star,
                        size: 12,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: percentage,
                          backgroundColor: AppColors.grey200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.warning,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '$count',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppTypography.fontSize12,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}