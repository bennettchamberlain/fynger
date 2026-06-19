import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/inbox/presentation/share_sheet.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:fynger/util/image_cached.dart';
import 'package:fynger/widgets/comment.dart';

class SocialPostCard extends StatelessWidget {
  const SocialPostCard({
    super.key,
    required this.post,
    required this.isSaved,
    required this.onLike,
    required this.onSave,
    this.onProfileTap,
  });

  final SocialPost post;
  final bool isSaved;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<SocialRepository>();
    final viewerId = repository.currentUserId;
    final isLiked = post.isLikedBy(viewerId);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 6.h,
            ),
            onTap: onProfileTap,
            leading: CircleAvatar(
              radius: 22.r,
              child: ClipOval(
                child: SizedBox(
                  width: 44.w,
                  height: 44.w,
                  child: CachedImage(post.avatarUrl),
                ),
              ),
            ),
            title: Text(
              post.username,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              post.location.isEmpty ? 'For you' : post.location,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            trailing: IconButton(
              onPressed: () => _showComingSoon(context, 'Post options'),
              icon: const Icon(CupertinoIcons.ellipsis),
            ),
          ),
          GestureDetector(
            onDoubleTap: onLike,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24.r),
              child: AspectRatio(
                aspectRatio: 1,
                child: CachedImage(post.imageUrl),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 14.h, 12.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: onLike,
                      icon: Icon(
                        isLiked
                            ? CupertinoIcons.heart_fill
                            : CupertinoIcons.heart,
                        color: isLiked ? const Color(0xFFD62976) : Colors.black,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showComments(
                        context,
                        type: 'posts',
                        postId: post.id,
                      ),
                      icon: const Icon(CupertinoIcons.chat_bubble),
                    ),
                    IconButton(
                      onPressed: () => showShareSheet(
                        context: context,
                        title: 'Share this post',
                        onSend: (recipientId, message) => repository.sharePost(
                          post: post,
                          recipientId: recipientId,
                          message: message,
                        ),
                      ),
                      icon: const Icon(CupertinoIcons.paperplane),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onSave,
                      icon: Icon(
                        isSaved
                            ? CupertinoIcons.bookmark_fill
                            : CupertinoIcons.bookmark,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${post.likeCount} likes',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 8.h),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      TextSpan(
                        text: '${post.username} ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: post.caption),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  formatRelativeDate(post.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String formatRelativeDate(DateTime date) {
  final difference = DateTime.now().difference(date);

  if (difference.inMinutes < 1) {
    return 'Just now';
  }
  if (difference.inHours < 1) {
    return '${difference.inMinutes}m ago';
  }
  if (difference.inDays < 1) {
    return '${difference.inHours}h ago';
  }
  if (difference.inDays < 7) {
    return '${difference.inDays}d ago';
  }
  return '${(difference.inDays / 7).floor()}w ago';
}

void _showComments(
  BuildContext context, {
  required String type,
  required String postId,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, controller) => Comment(type, postId),
    ),
  );
}

void _showComingSoon(BuildContext context, String label) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('$label is not available yet.')),
  );
}
