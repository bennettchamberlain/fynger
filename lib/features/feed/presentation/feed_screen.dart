import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/feed/presentation/feed_cubit.dart';
import 'package:fynger/features/inbox/presentation/activity_screen.dart';
import 'package:fynger/features/inbox/presentation/inbox_screen.dart';
import 'package:fynger/features/profile/presentation/profile_cubit.dart';
import 'package:fynger/features/profile/presentation/profile_screen.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:fynger/features/stories/presentation/story_composer_screen.dart';
import 'package:fynger/features/stories/presentation/story_viewer_screen.dart';
import 'package:fynger/features/posts/presentation/widgets/social_post_card.dart';
import 'package:fynger/util/image_cached.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, state) {
        final currentUser = state.currentUser;
        final storyTrays = state.storyTrays
            .where((tray) => tray.authorId != currentUser?.id)
            .toList(growable: false);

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
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ActivityScreen()),
                ),
                icon: const Icon(CupertinoIcons.heart),
              ),
              IconButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const InboxScreen())),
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
                    child: SizedBox(
                      height: 124.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return _CurrentUserStoryAvatar(
                              user: currentUser,
                              ownTray: state.storyTrays
                                  .where(
                                    (tray) => tray.authorId == currentUser?.id,
                                  )
                                  .cast<StoryTray?>()
                                  .firstOrNull,
                            );
                          }

                          final tray = storyTrays[index - 1];
                          return _StoryAvatar(
                            tray: tray,
                            onTap: () => _openStoryViewer(context, tray),
                          );
                        },
                        separatorBuilder: (context, index) =>
                            SizedBox(width: 14.w),
                        itemCount: 1 + storyTrays.length,
                      ),
                    ),
                  ),
                  if (state.posts.isEmpty && state.pendingUploads.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _FeedEmptyView(),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                      sliver: SliverList.separated(
                        itemBuilder: (context, index) {
                          if (index < state.pendingUploads.length) {
                            final pending = state.pendingUploads[index];
                            return _PendingPostCard(
                              pending: pending,
                              user: currentUser,
                              onRetry: () => context
                                  .read<FeedCubit>()
                                  .retryPostUpload(pending.id),
                              onDismiss: () => context
                                  .read<FeedCubit>()
                                  .dismissFailedUpload(pending.id),
                            );
                          }

                          final postIndex = index - state.pendingUploads.length;
                          final post = state.posts[postIndex];
                          return SocialPostCard(
                            post: post,
                            isSaved:
                                currentUser?.hasSavedPost(post.id) ?? false,
                            onLike: () =>
                                context.read<FeedCubit>().toggleLike(post.id),
                            onSave: () => context
                                .read<FeedCubit>()
                                .toggleSavedPost(post.id),
                            onProfileTap: () =>
                                _openProfile(context, post.authorId),
                          );
                        },
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 18.h),
                        itemCount:
                            state.pendingUploads.length + state.posts.length,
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

class _CurrentUserStoryAvatar extends StatelessWidget {
  const _CurrentUserStoryAvatar({required this.user, required this.ownTray});

  final SocialUser? user;
  final StoryTray? ownTray;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = user?.avatarUrl ?? '';
    return SizedBox(
      width: 78.w,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              InkWell(
                onTap: () {
                  if (ownTray != null) {
                    _openStoryViewer(context, ownTray!);
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StoryComposerScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(24.r),
                child: Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFCBD5E1), Color(0xFFE2E8F0)],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 30.r,
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: SizedBox(
                        width: 56.w,
                        height: 56.w,
                        child: CachedImage(avatarUrl),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -2.w,
                bottom: -2.h,
                child: IconButton.filled(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const StoryComposerScreen(),
                    ),
                  ),
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black,
                    minimumSize: Size(26.w, 26.w),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'Your story',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.black87),
          ),
        ],
      ),
    );
  }
}

class _StoryAvatar extends StatelessWidget {
  const _StoryAvatar({required this.tray, required this.onTap});

  final StoryTray tray;
  final VoidCallback onTap;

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
                gradient: tray.hasUnseen
                    ? const LinearGradient(
                        colors: [
                          Color(0xFFFEDA75),
                          Color(0xFFD62976),
                          Color(0xFF4F5BD5),
                        ],
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFCBD5E1), Color(0xFFE2E8F0)],
                      ),
              ),
              child: CircleAvatar(
                radius: 30.r,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: SizedBox(
                    width: 56.w,
                    height: 56.w,
                    child: CachedImage(tray.avatarUrl),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              tray.username,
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

class _PendingPostCard extends StatelessWidget {
  const _PendingPostCard({
    required this.pending,
    required this.user,
    required this.onRetry,
    required this.onDismiss,
  });

  final PendingPostUpload pending;
  final SocialUser? user;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final isUploading = pending.status == PendingUploadStatus.uploading;
    final username = user?.username ?? 'You';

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
            leading: CircleAvatar(
              radius: 22.r,
              child: ClipOval(
                child: SizedBox(
                  width: 44.w,
                  height: 44.w,
                  child: CachedImage(user?.avatarUrl ?? ''),
                ),
              ),
            ),
            title: Text(
              username,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              isUploading ? 'Posting…' : 'Upload failed',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isUploading
                    ? const Color(0xFF6F7285)
                    : const Color(0xFF9E2A2B),
              ),
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (pending.localPreviewPath.isNotEmpty)
                    Image.file(
                      File(pending.localPreviewPath),
                      fit: BoxFit.cover,
                    )
                  else
                    const ColoredBox(color: Color(0xFFF3F4F6)),
                  if (isUploading)
                    Container(
                      color: Colors.black.withValues(alpha: 0.35),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator.adaptive(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Uploading post',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 14.h, 12.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (pending.caption.isNotEmpty)
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyMedium,
                      children: [
                        TextSpan(
                          text: '$username ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: pending.caption),
                      ],
                    ),
                  ),
                if (!isUploading) ...[
                  if (pending.caption.isNotEmpty) SizedBox(height: 12.h),
                  Row(
                    children: [
                      TextButton(onPressed: onRetry, child: const Text('Retry')),
                      TextButton(
                        onPressed: onDismiss,
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                ],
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
            'No posts yet',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8.h),
          Text(
            'When people you follow share posts, they\'ll show up here.',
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

void _openProfile(BuildContext context, String userId) {
  final repository = context.read<SocialRepository>();
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (routeContext) => BlocProvider(
        create: (blocContext) =>
            ProfileCubit(repository: repository, userId: userId),
        child: const InstagramProfileScreen(),
      ),
    ),
  );
}

void _openStoryViewer(BuildContext context, StoryTray tray) {
  final repository = context.read<SocialRepository>();
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => StoryViewerScreen(tray: tray, repository: repository),
    ),
  );
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
