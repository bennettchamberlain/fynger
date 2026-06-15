import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:fynger/features/explore/presentation/explore_cubit.dart';
import 'package:fynger/features/profile/presentation/profile_cubit.dart';
import 'package:fynger/features/profile/presentation/profile_screen.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:fynger/util/image_cached.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();

    return BlocBuilder<ExploreCubit, ExploreState>(
      builder: (context, state) {
        controller.value = TextEditingValue(
          text: state.query,
          selection: TextSelection.collapsed(offset: state.query.length),
        );

        return Scaffold(
          appBar: AppBar(
            title: TextField(
              controller: controller,
              onChanged: context.read<ExploreCubit>().updateQuery,
              decoration: InputDecoration(
                hintText: 'Search creators, moods, and ideas',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: state.query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () =>
                            context.read<ExploreCubit>().updateQuery(''),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          body: switch (state.status) {
            ExploreStatus.loading => const Center(
              child: CircularProgressIndicator.adaptive(),
            ),
            ExploreStatus.failure => Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Text(
                  state.errorMessage ?? 'Explore could not load right now.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            _ =>
              state.showingSearchResults
                  ? _SearchResults(users: state.users)
                  : _DiscoverGrid(posts: state.posts),
          },
        );
      },
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.users});

  final List<SocialUser> users;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 28.w),
          child: Text(
            'No matching creators yet. Try another name or interest.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 18.h),
      itemBuilder: (context, index) {
        final user = users[index];
        return ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
          onTap: () => _openProfile(context, user.id),
          leading: CircleAvatar(
            radius: 28.r,
            child: ClipOval(
              child: SizedBox(
                width: 56.w,
                height: 56.w,
                child: CachedImage(user.avatarUrl),
              ),
            ),
          ),
          title: Text(
            user.username,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            user.bio,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
          ),
          trailing: Text(
            '${user.followersCount} followers',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemCount: users.length,
    );
  }
}

class _DiscoverGrid extends StatelessWidget {
  const _DiscoverGrid({required this.posts});

  final List<SocialPost> posts;

  @override
  Widget build(BuildContext context) {
    final tags = _buildTags(posts);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 10.h),
            child: Text(
              'Discovery should feel exploratory in seconds: visual grid first, intent second, search results only when you ask for them.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF6F7285),
                height: 1.5,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 40.h,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) => Chip(
                label: Text(tags[index]),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999.r),
                ),
              ),
              separatorBuilder: (context, index) => SizedBox(width: 8.w),
              itemCount: tags.length,
            ),
          ),
        ),
        if (posts.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text('Explore fills up once posts land in Firestore.'),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(22.r),
                  child: CachedImage(posts[index].imageUrl),
                ),
                childCount: posts.length,
              ),
              gridDelegate: SliverQuiltedGridDelegate(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                pattern: [
                  const QuiltedGridTile(2, 2),
                  const QuiltedGridTile(1, 1),
                  const QuiltedGridTile(1, 1),
                  const QuiltedGridTile(1, 1),
                  const QuiltedGridTile(1, 2),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

List<String> _buildTags(List<SocialPost> posts) {
  final values = <String>{'For you', 'Creators', 'Photography'};

  for (final post in posts) {
    if (post.location.isNotEmpty) {
      values.add(post.location);
    }
  }

  return values.take(6).toList(growable: false);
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
