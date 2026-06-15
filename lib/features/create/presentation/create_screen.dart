import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/screen/add_post_screen.dart';
import 'package:fynger/screen/add_reels_screen.dart';
import 'package:fynger/features/stories/presentation/story_composer_screen.dart';

class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
        children: [
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Creation should feel guided, not buried.',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 10.h),
                Text(
                  'Instagram works because the creator journey is obvious: choose a format, preview the media, add story to the caption, and publish without losing momentum.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF6F7285),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.h),
          _CreateOptionCard(
            title: 'Post to the feed',
            subtitle:
                'Best for polished photos, layered captions, and content that deserves repeat views.',
            icon: Icons.grid_on_outlined,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AddPostScreen())),
          ),
          SizedBox(height: 14.h),
          _CreateOptionCard(
            title: 'Publish a reel',
            subtitle:
                'Optimized for vertical swiping, punchy captions, and high-energy discovery.',
            icon: Icons.play_circle_outline,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AddReelsScreen())),
          ),
          SizedBox(height: 14.h),
          _CreateOptionCard(
            title: 'Create a story',
            subtitle:
                'Built for quick, disposable moments that refresh the top of the home feed.',
            icon: Icons.auto_stories_outlined,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StoryComposerScreen()),
            ),
          ),
          SizedBox(height: 14.h),
          _CreateOptionCard(
            title: 'Share to inbox',
            subtitle:
                'The new in-app share flow routes posts and reels into real recipient inboxes.',
            icon: Icons.send_outlined,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Open any post or reel to use the live share sheet.',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateOptionCard extends StatelessWidget {
  const _CreateOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28.r),
      child: Container(
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F5F9),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(icon),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6F7285),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
