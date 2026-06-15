import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/feed/presentation/feed_cubit.dart';
import 'package:fynger/features/profile/presentation/profile_cubit.dart';
import 'package:fynger/features/profile/presentation/profile_screen.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:fynger/features/shell/presentation/shell_cubit.dart';
import 'package:fynger/util/image_cached.dart';
import 'package:fynger/widgets/comment.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'fynger',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _showComingSoon(context, 'Activity'),
                icon: const Icon(CupertinoIcons.heart),
              ),
              IconButton(
                onPressed: () => _showComingSoon(context, 'Inbox'),
                icon: const Icon(CupertinoIcons.paperplane),
              ),
            ],
          ),
          body: switch (state.status) {
            FeedStatus.loading => const Center(
              child: CircularProgressIndicator.adaptive(),
            ),
            FeedStatus.failure => _FeedErrorView(
              message: state.errorMessage ?? 'Unable to load your feed.',
            ),
            FeedStatus.ready => RefreshIndicator.adaptive(
              onRefresh: () async {},
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                      child: _FeedIntroCard(
                        onCreateTap: () => context.read<ShellCubit>().goTo(2),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 118.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        itemBuilder: (context, index) {
                          final storyUser = state.storyUsers[index];
                          return _StoryAvatar(
                            user: storyUser,
                            isCurrentUser: index == 0,
                            onTap: () => _openProfile(context, storyUser.id),
                          );
                        },
                        separatorBuilder: (context, index) =>
                            SizedBox(width: 14.w),
                        itemCount: state.storyUsers.length,
                      ),
                    ),
                  ),
                  if (state.posts.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _FeedEmptyView(),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                      sliver: SliverList.separated(
                        itemBuilder: (context, index) => _PostCard(
                          post: state.posts[index],
                          onLike: () => context.read<FeedCubit>().toggleLike(
                            state.posts[index].id,
                          ),
                          onProfileTap: () => _openProfile(
                            context,
                            state.posts[index].authorId,
                          ),
                        ),
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 18.h),
                        itemCount: state.posts.length,
                      ),
                    ),
                ],
              ),
            ),
          },
        );
      },
    );
  }
}

class _FeedIntroCard extends StatelessWidget {
  const _FeedIntroCard({required this.onCreateTap});

  final VoidCallback onCreateTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The first 10 seconds feel like Instagram.',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 10.h),
          Text(
            'Stories anchor the top, your feed picks up where you left off, and the creation flow stays one tap away so the experience feels alive instead of static.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF6F7285),
              height: 1.5,
            ),
          ),
          SizedBox(height: 14.h),
          FilledButton.icon(
            onPressed: onCreateTap,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Create your next post'),
            style: FilledButton.styleFrom(backgroundColor: Colors.black),
          ),
        ],
      ),
    );
  }
}

class _StoryAvatar extends StatelessWidget {
  const _StoryAvatar({
    required this.user,
    required this.onTap,
    this.isCurrentUser = false,
  });

  final SocialUser user;
  final VoidCallback onTap;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      child: SizedBox(
        width: 72.w,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isCurrentUser
                    ? const LinearGradient(
                        colors: [Color(0xFFCBD5E1), Color(0xFFE2E8F0)],
                      )
                    : const LinearGradient(
                        colors: [
                          Color(0xFFFEDA75),
                          Color(0xFFD62976),
                          Color(0xFF4F5BD5),
                        ],
                      ),
              ),
              child: CircleAvatar(
                radius: 30.r,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: SizedBox(
                    width: 56.w,
                    height: 56.w,
                    child: CachedImage(user.avatarUrl),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              isCurrentUser ? 'Your story' : user.username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.onLike,
    required this.onProfileTap,
  });

  final SocialPost post;
  final VoidCallback onLike;
  final VoidCallback onProfileTap;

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
                      onPressed: () => _showComingSoon(context, 'Share'),
                      icon: const Icon(CupertinoIcons.paperplane),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _showComingSoon(context, 'Saved posts'),
                      icon: const Icon(CupertinoIcons.bookmark),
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
                  _relativeDate(post.createdAt),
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

class _FeedErrorView extends StatelessWidget {
  const _FeedErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _FeedEmptyView extends StatelessWidget {
  const _FeedEmptyView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(CupertinoIcons.photo_on_rectangle, size: 48),
          SizedBox(height: 16.h),
          Text(
            'Your feed is ready for creators.',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8.h),
          Text(
            'Once your community starts posting, home will feel story-first and instantly scrollable.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF6F7285),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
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
    SnackBar(content: Text('$label is next on the Instagram polish pass.')),
  );
}

void _openProfile(BuildContext context, String userId) {
  final repository = context.read<SocialRepository>();
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => ProfileCubit(repository: repository, userId: userId),
        child: const InstagramProfileScreen(),
      ),
    ),
  );
}

String _relativeDate(DateTime date) {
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
