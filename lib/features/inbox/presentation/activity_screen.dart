import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/inbox/presentation/activity_cubit.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/util/image_cached.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ActivityCubit(repository: context.read<SocialRepository>()),
      child: const _ActivityView(),
    );
  }
}

class _ActivityView extends StatelessWidget {
  const _ActivityView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActivityCubit, ActivityState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Activity')),
          body: switch (state.status) {
            ActivityStatus.loading => const Center(
              child: CircularProgressIndicator.adaptive(),
            ),
            ActivityStatus.failure => Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Text(
                  state.errorMessage ?? 'Activity is unavailable right now.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            ActivityStatus.ready =>
              state.entries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 28.w),
                        child: Text(
                          'Likes, follows, shares, and other signals will show up here as soon as your network interacts.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                      itemBuilder: (context, index) {
                        final entry = state.entries[index];
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 24.r,
                            child: ClipOval(
                              child: SizedBox(
                                width: 48.w,
                                height: 48.w,
                                child: CachedImage(entry.actorAvatarUrl),
                              ),
                            ),
                          ),
                          title: Text(entry.previewText),
                          subtitle: Text(_relativeDate(entry.createdAt)),
                          trailing: entry.previewUrl.isEmpty
                              ? null
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: SizedBox(
                                    width: 48.w,
                                    height: 48.w,
                                    child: CachedImage(entry.previewUrl),
                                  ),
                                ),
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemCount: state.entries.length,
                    ),
          },
        );
      },
    );
  }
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
  return '${difference.inDays}d ago';
}
