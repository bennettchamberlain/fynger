import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/saved/presentation/saved_posts_cubit.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/util/image_cached.dart';

class SavedPostsScreen extends StatelessWidget {
  const SavedPostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SavedPostsCubit(repository: context.read<SocialRepository>()),
      child: const _SavedPostsView(),
    );
  }
}

class _SavedPostsView extends StatelessWidget {
  const _SavedPostsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SavedPostsCubit, SavedPostsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Saved posts')),
          body: switch (state.status) {
            SavedPostsStatus.loading => const Center(
              child: CircularProgressIndicator.adaptive(),
            ),
            SavedPostsStatus.failure => Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Text(
                  state.errorMessage ?? 'Saved posts are unavailable.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            SavedPostsStatus.ready =>
              state.posts.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 28.w),
                        child: Text(
                          'Bookmark posts from the feed and they will collect here for quick return visits.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 6,
                            mainAxisSpacing: 6,
                          ),
                      itemCount: state.posts.length,
                      itemBuilder: (context, index) => Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18.r),
                            child: CachedImage(state.posts[index].imageUrl),
                          ),
                          Positioned(
                            top: 8.h,
                            right: 8.w,
                            child: IconButton.filledTonal(
                              onPressed: () => context
                                  .read<SavedPostsCubit>()
                                  .toggleSavedPost(state.posts[index].id),
                              icon: const Icon(Icons.bookmark),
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
