import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/inbox/presentation/inbox_cubit.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:fynger/util/image_cached.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InboxCubit(repository: context.read<SocialRepository>()),
      child: const _InboxView(),
    );
  }
}

class _InboxView extends StatelessWidget {
  const _InboxView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InboxCubit, InboxState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Inbox')),
          body: switch (state.status) {
            InboxStatus.loading => const Center(
              child: CircularProgressIndicator.adaptive(),
            ),
            InboxStatus.failure => Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Text(
                  state.errorMessage ?? 'Inbox is unavailable right now.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            InboxStatus.ready =>
              state.entries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 28.w),
                        child: Text(
                          'Shared posts and reels land here so the in-app share flow feels real instead of decorative.',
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
                          contentPadding: EdgeInsets.zero,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => InboxDetailScreen(entry: entry),
                            ),
                          ),
                          leading: CircleAvatar(
                            radius: 24.r,
                            child: ClipOval(
                              child: SizedBox(
                                width: 48.w,
                                height: 48.w,
                                child: CachedImage(entry.senderAvatarUrl),
                              ),
                            ),
                          ),
                          title: Text(
                            '${entry.senderUsername} shared a ${entry.contentType}',
                          ),
                          subtitle: Text(
                            entry.message.isEmpty
                                ? entry.previewBody
                                : entry.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: ClipRRect(
                            borderRadius: BorderRadius.circular(12.r),
                            child: SizedBox(
                              width: 52.w,
                              height: 52.w,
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

class InboxDetailScreen extends StatelessWidget {
  const InboxDetailScreen({super.key, required this.entry});

  final InboxEntry entry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(entry.senderUsername)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          Container(
            padding: EdgeInsets.all(18.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28.r),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24.r,
                  child: ClipOval(
                    child: SizedBox(
                      width: 48.w,
                      height: 48.w,
                      child: CachedImage(entry.senderAvatarUrl),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    '${entry.senderUsername} sent you a ${entry.contentType} from fynger.',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(28.r),
            child: AspectRatio(
              aspectRatio: 1,
              child: CachedImage(entry.previewUrl),
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            entry.previewTitle,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 8.h),
          Text(entry.previewBody),
          if (entry.message.isNotEmpty) ...[
            SizedBox(height: 18.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: Text(entry.message),
            ),
          ],
        ],
      ),
    );
  }
}
