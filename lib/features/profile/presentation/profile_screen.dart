import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/auth/presentation/auth_cubits.dart';
import 'package:fynger/features/posts/presentation/post_detail_screen.dart';
import 'package:fynger/features/profile/presentation/profile_cubit.dart';
import 'package:fynger/features/saved/presentation/saved_posts_screen.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/util/image_cached.dart';

class InstagramProfileScreen extends StatelessWidget {
  const InstagramProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final cubit = context.read<ProfileCubit>();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.user?.username ?? 'Profile',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            actions: [
              if (cubit.isCurrentUser)
                IconButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SavedPostsScreen()),
                  ),
                  icon: const Icon(CupertinoIcons.bookmark),
                ),
              IconButton(
                onPressed: () => _showComingSoon(context, 'Profile settings'),
                icon: const Icon(CupertinoIcons.line_horizontal_3),
              ),
            ],
          ),
          body: switch (state.status) {
            ProfileStatus.loading => const Center(
              child: CircularProgressIndicator.adaptive(),
            ),
            ProfileStatus.failure => Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Text(
                  state.errorMessage ?? 'Profile unavailable.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            ProfileStatus.ready =>
              state.user == null
                  ? const SizedBox.shrink()
                  : CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                            child: _ProfileHero(
                              state: state,
                              isCurrentUser: cubit.isCurrentUser,
                              onFollowTap: cubit.toggleFollow,
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(child: SizedBox(height: 18.h)),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 42.h,
                            child: ListView(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              scrollDirection: Axis.horizontal,
                              children: const [
                                _HighlightPill(label: 'Highlights'),
                                _HighlightPill(label: 'Behind the scenes'),
                                _HighlightPill(label: 'Pinned moments'),
                                _HighlightPill(label: 'Creator notes'),
                              ],
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              16.w,
                              18.h,
                              16.w,
                              14.h,
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Icon(CupertinoIcons.square_grid_2x2),
                                ),
                                Expanded(
                                  child: Icon(
                                    CupertinoIcons.play_rectangle,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                Expanded(
                                  child: Icon(
                                    CupertinoIcons.person_crop_rectangle,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (state.posts.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 28.w),
                                child: Text(
                                  'No posts yet.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
                            sliver: SliverGrid(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final post = state.posts[index];
                                  return GestureDetector(
                                    onTap: () => openPostDetail(context, post),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(18.r),
                                      child: CachedImage(post.imageUrl),
                                    ),
                                  );
                                },
                                childCount: state.posts.length,
                              ),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 6,
                                    mainAxisSpacing: 6,
                                  ),
                            ),
                          ),
                      ],
                    ),
          },
        );
      },
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.state,
    required this.isCurrentUser,
    required this.onFollowTap,
  });

  final ProfileState state;
  final bool isCurrentUser;
  final Future<void> Function() onFollowTap;

  @override
  Widget build(BuildContext context) {
    final user = state.user!;
    final viewerId = context.read<SocialRepository>().currentUserId;
    final isFollowing = user.isFollowedBy(viewerId);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 42.r,
                child: ClipOval(
                  child: SizedBox(
                    width: 84.w,
                    height: 84.w,
                    child: CachedImage(user.avatarUrl),
                  ),
                ),
              ),
              SizedBox(width: 18.w),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatColumn(label: 'Posts', value: '${state.posts.length}'),
                    _StatColumn(
                      label: 'Followers',
                      value: '${user.followersCount}',
                    ),
                    _StatColumn(
                      label: 'Following',
                      value: '${user.followingCount}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            user.username,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 8.h),
          Text(
            user.bio,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF6F7285),
              height: 1.5,
            ),
          ),
          SizedBox(height: 18.h),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: isCurrentUser ? null : onFollowTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: isCurrentUser
                        ? const Color(0xFFF3F4F8)
                        : (isFollowing
                              ? const Color(0xFFF3F4F8)
                              : Colors.black),
                    foregroundColor: isCurrentUser || isFollowing
                        ? Colors.black
                        : Colors.white,
                    disabledBackgroundColor: const Color(0xFFF3F4F8),
                    disabledForegroundColor: Colors.black,
                  ),
                  child: Text(
                    isCurrentUser
                        ? 'Edit profile'
                        : (isFollowing ? 'Following' : 'Follow'),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: OutlinedButton(
                  onPressed: isCurrentUser
                      ? () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SavedPostsScreen(),
                          ),
                        )
                      : () => _showComingSoon(context, 'Messages'),
                  child: Text(isCurrentUser ? 'Saved posts' : 'Message'),
                ),
              ),
            ],
          ),
          if (isCurrentUser) ...[
            SizedBox(height: 14.h),
            TextButton.icon(
              onPressed: context.read<SessionAuthCubit>().signOut,
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.black87),
        ),
      ],
    );
  }
}

class _HighlightPill extends StatelessWidget {
  const _HighlightPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 10.w),
      child: Chip(label: Text(label)),
    );
  }
}

void _showComingSoon(BuildContext context, String label) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('$label is still being refined.')));
}
