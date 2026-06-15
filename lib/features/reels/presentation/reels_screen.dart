import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/inbox/presentation/share_sheet.dart';
import 'package:fynger/features/reels/presentation/reels_cubit.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:fynger/util/image_cached.dart';
import 'package:fynger/widgets/comment.dart';
import 'package:video_player/video_player.dart';

class ReelsScreen extends StatelessWidget {
  const ReelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReelsCubit, ReelsState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: switch (state.status) {
            ReelsStatus.loading => const Center(
              child: CircularProgressIndicator.adaptive(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            ReelsStatus.failure => Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28.w),
                child: Text(
                  state.errorMessage ?? 'Reels could not load.',
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            ReelsStatus.ready =>
              state.reels.isEmpty
                  ? const Center(
                      child: Text(
                        'Reels will appear here once creators publish video.',
                        style: TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : PageView.builder(
                      scrollDirection: Axis.vertical,
                      itemCount: state.reels.length,
                      itemBuilder: (context, index) => _ReelPage(
                        reel: state.reels[index],
                        onLike: () => context.read<ReelsCubit>().toggleLike(
                          state.reels[index].id,
                        ),
                      ),
                    ),
          },
        );
      },
    );
  }
}

class _ReelPage extends StatefulWidget {
  const _ReelPage({required this.reel, required this.onLike});

  final SocialReel reel;
  final VoidCallback onLike;

  @override
  State<_ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<_ReelPage> {
  late final VideoPlayerController _controller;
  var _ready = false;
  var _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _controller =
        VideoPlayerController.networkUrl(Uri.parse(widget.reel.videoUrl))
          ..initialize().then((_) {
            if (!mounted) {
              return;
            }
            _controller
              ..setLooping(true)
              ..play();
            setState(() {
              _ready = true;
            });
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayback() {
    if (!_ready) {
      return;
    }

    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _controller.play();
      } else {
        _controller.pause();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewerId = context.read<SocialRepository>().currentUserId;
    final isLiked = widget.reel.isLikedBy(viewerId);

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onDoubleTap: widget.onLike,
          onTap: _togglePlayback,
          child: _ready
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                )
              : const ColoredBox(
                  color: Colors.black,
                  child: Center(
                    child: CircularProgressIndicator.adaptive(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
        ),
        if (!_isPlaying)
          Center(
            child: CircleAvatar(
              radius: 32.r,
              backgroundColor: Colors.black45,
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        Positioned(
          top: 56.h,
          left: 20.w,
          child: Text(
            'Reels',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Positioned(
          right: 12.w,
          bottom: 120.h,
          child: Column(
            children: [
              _ReelActionButton(
                icon: isLiked ? Icons.favorite : Icons.favorite_border,
                label: '${widget.reel.likeCount}',
                onTap: widget.onLike,
                color: isLiked ? const Color(0xFFD62976) : Colors.white,
              ),
              SizedBox(height: 18.h),
              _ReelActionButton(
                icon: Icons.mode_comment_outlined,
                label: 'Reply',
                onTap: () => _showComments(
                  context,
                  type: 'reels',
                  postId: widget.reel.id,
                ),
              ),
              SizedBox(height: 18.h),
              _ReelActionButton(
                icon: Icons.send_outlined,
                label: 'Share',
                onTap: () => showShareSheet(
                  context: context,
                  title: 'Share this reel',
                  onSend: (recipientId, message) =>
                      context.read<SocialRepository>().shareReel(
                        reel: widget.reel,
                        recipientId: recipientId,
                        message: message,
                      ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 16.w,
          right: 90.w,
          bottom: 48.h,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CircleAvatar(
                radius: 22.r,
                child: ClipOval(
                  child: SizedBox(
                    width: 44.w,
                    height: 44.w,
                    child: CachedImage(widget.reel.avatarUrl),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.reel.username,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      widget.reel.caption,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReelActionButton extends StatelessWidget {
  const _ReelActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: color, size: 30),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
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
