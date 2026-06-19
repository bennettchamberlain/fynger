import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/feed/presentation/feed_cubit.dart';
import 'package:fynger/features/posts/presentation/widgets/social_post_card.dart';
import 'package:fynger/features/profile/presentation/profile_cubit.dart';
import 'package:fynger/features/profile/presentation/profile_screen.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, required this.post, this.isSaved = false});

  final SocialPost post;
  final bool isSaved;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  late SocialPost _post;
  late bool _isSaved;
  var _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    _isSaved = widget.isSaved;
  }

  Future<void> _toggleLike() async {
    if (_isUpdating) return;

    final repository = context.read<SocialRepository>();
    final viewerId = repository.currentUserId;
    if (viewerId == null) return;

    final previous = _post;
    setState(() {
      _isUpdating = true;
      _post = _post.toggleLike(viewerId);
    });

    try {
      await repository.togglePostLike(previous);
    } catch (error) {
      if (!mounted) return;
      setState(() => _post = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update like: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _toggleSave() async {
    if (_isUpdating) return;

    final previous = _isSaved;
    setState(() {
      _isUpdating = true;
      _isSaved = !_isSaved;
    });

    try {
      await context.read<SocialRepository>().toggleSavedPost(_post.id);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaved = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update save: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  void _openProfile() {
    final repository = context.read<SocialRepository>();
    if (_post.authorId == repository.currentUserId) {
      Navigator.of(context).pop();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeContext) => BlocProvider(
          create: (blocContext) =>
              ProfileCubit(repository: repository, userId: _post.authorId),
          child: const InstagramProfileScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
        children: [
          SocialPostCard(
            post: _post,
            isSaved: _isSaved,
            onLike: _toggleLike,
            onSave: _toggleSave,
            onProfileTap: _openProfile,
          ),
        ],
      ),
    );
  }
}

bool readInitialSavedState(BuildContext context, String postId) {
  try {
    return context
            .read<FeedCubit>()
            .state
            .currentUser
            ?.hasSavedPost(postId) ??
        false;
  } catch (_) {
    return false;
  }
}

void openPostDetail(BuildContext context, SocialPost post) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PostDetailScreen(
        post: post,
        isSaved: readInitialSavedState(context, post.id),
      ),
    ),
  );
}
