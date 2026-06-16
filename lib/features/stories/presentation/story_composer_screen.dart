import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/canvas_editor/presentation/canvas_editor_screen.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/stories/presentation/story_composer_cubit.dart';
import 'package:fynger/features/stories/presentation/story_viewer_screen.dart';
import 'package:image_picker/image_picker.dart';

class StoryComposerScreen extends StatelessWidget {
  const StoryComposerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          StoryComposerCubit(repository: context.read<SocialRepository>()),
      child: const _StoryComposerView(),
    );
  }
}

class _StoryComposerView extends StatefulWidget {
  const _StoryComposerView();

  @override
  State<_StoryComposerView> createState() => _StoryComposerViewState();
}

class _StoryComposerViewState extends State<_StoryComposerView> {
  final _captionController = TextEditingController();
  final _picker = ImagePicker();
  XFile? _selectedImage;

  /// The flattened, decorated canvas (File on mobile / XFile on web) returned
  /// by the canvas editor. This is what actually gets uploaded.
  dynamic _composed;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );

    if (!mounted || image == null) {
      return;
    }

    setState(() {
      _selectedImage = image;
    });

    await _openEditor();
  }

  Future<void> _openEditor() async {
    if (_selectedImage == null) return;
    final base = kIsWeb ? _selectedImage : File(_selectedImage!.path);
    final composed = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CanvasEditorScreen(baseImage: base, doneLabel: 'Done'),
      ),
    );
    if (!mounted) return;
    setState(() {
      // Fall back to the plain photo if the user backed out of the editor.
      _composed = composed ?? _composed ?? base;
    });
  }

  Future<void> _submit(StoryComposerState state) async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a photo for your story first.')),
      );
      return;
    }

    final imageFile =
        _composed ?? (kIsWeb ? _selectedImage : File(_selectedImage!.path));
    await context.read<StoryComposerCubit>().submitStory(
      imageFile: imageFile,
      caption: _captionController.text,
    );
  }

  Widget _previewImage() {
    final composed = _composed;
    if (composed is XFile) {
      return kIsWeb
          ? Image.network(composed.path, fit: BoxFit.cover, width: double.infinity)
          : Image.file(File(composed.path), fit: BoxFit.cover, width: double.infinity);
    }
    if (composed is File) {
      return Image.file(composed, fit: BoxFit.cover, width: double.infinity);
    }
    // No decorated render yet: fall back to the raw pick.
    return kIsWeb
        ? Image.network(_selectedImage!.path, fit: BoxFit.cover, width: double.infinity)
        : Image.file(File(_selectedImage!.path), fit: BoxFit.cover, width: double.infinity);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StoryComposerCubit, StoryComposerState>(
      listener: (context, state) {
        final createdTray = state.createdTray;
        if (state.status == StoryComposerStatus.success && createdTray != null) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => StoryViewerScreen(
                tray: createdTray,
                repository: context.read<SocialRepository>(),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Create story')),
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
                      'Stories should feel fast, expressive, and disposable.',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'Pick a photo, add a quick caption if it helps, and post it with almost no friction. That top-of-feed rhythm matters.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF6F7285),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18.h),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 420.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28.r),
                    child: _selectedImage == null
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 42,
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  'Choose story image',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          )
                        : _previewImage(),
                  ),
                ),
              ),
              if (_selectedImage != null) ...[
                SizedBox(height: 12.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _openEditor,
                    icon: const Icon(Icons.brush_outlined, size: 18),
                    label: const Text('Edit canvas'),
                  ),
                ),
              ],
              SizedBox(height: 16.h),
              TextField(
                controller: _captionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Story caption',
                  hintText: 'Optional context for the moment',
                ),
              ),
              if (state.errorMessage != null) ...[
                SizedBox(height: 14.h),
                Text(
                  state.errorMessage!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF9E2A2B),
                  ),
                ),
              ],
              SizedBox(height: 20.h),
              FilledButton(
                onPressed: state.status == StoryComposerStatus.submitting
                    ? null
                    : () => _submit(state),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                ),
                child: state.status == StoryComposerStatus.submitting
                    ? SizedBox(
                        width: 20.h,
                        height: 20.h,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Share story'),
              ),
            ],
          ),
        );
      },
    );
  }
}
