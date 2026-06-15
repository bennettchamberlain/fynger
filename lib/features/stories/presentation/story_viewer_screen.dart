import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:fynger/util/image_cached.dart';

class StoryViewerScreen extends StatefulWidget {
  const StoryViewerScreen({
    super.key,
    required this.tray,
    required this.repository,
  });

  final StoryTray tray;
  final SocialRepository repository;

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> {
  late final PageController _controller;
  var _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _markViewed(0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _markViewed(int index) {
    final story = widget.tray.stories[index];
    widget.repository.markStoryViewed(
      storyId: story.id,
      authorId: widget.tray.authorId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.tray.stories.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
                _markViewed(index);
              },
              itemBuilder: (context, index) {
                final story = widget.tray.stories[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedImage(story.mediaUrl),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.35),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18.w,
                      right: 18.w,
                      bottom: 48.h,
                      child: Text(
                        story.caption.isEmpty
                            ? 'Story by ${story.username}'
                            : story.caption,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            Positioned(
              top: 12.h,
              left: 16.w,
              right: 16.w,
              child: Column(
                children: [
                  Row(
                    children: widget.tray.stories
                        .asMap()
                        .entries
                        .map(
                          (entry) => Expanded(
                            child: Container(
                              height: 3.h,
                              margin: EdgeInsets.symmetric(horizontal: 2.w),
                              decoration: BoxDecoration(
                                color: entry.key <= _currentIndex
                                    ? Colors.white
                                    : Colors.white24,
                                borderRadius: BorderRadius.circular(999.r),
                              ),
                            ),
                          ),
                        )
                        .toList(growable: false),
                  ),
                  SizedBox(height: 18.h),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22.r,
                        child: ClipOval(
                          child: SizedBox(
                            width: 44.w,
                            height: 44.w,
                            child: CachedImage(widget.tray.avatarUrl),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          widget.tray.username,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
