import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:fynger/features/canvas_editor/presentation/canvas_editor_screen.dart';
import 'package:fynger/screen/addpost_text.dart';
import 'package:fynger/util/imagepicker.dart';
import 'package:fynger/widgets/image_picker_empty_state.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

const _initialBatchSize = 18;
const _pageSize = 60;

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  AssetPathEntity? _album;
  final List<AssetEntity> _assets = [];

  AssetEntity? _selectedAsset;
  dynamic _file;
  int _selectedIndex = 0;
  int _currentPage = 0;
  bool _hasMoreAssets = true;

  bool _loadingInitial = false;
  bool _loadingMore = false;
  bool _loadingSelectedFile = false;
  String? _errorMessage;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      return;
    }
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed && mounted) {
        _loadInitialMedia();
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> _loadInitialMedia() async {
    if (_isDisposed || !mounted || kIsWeb) return;

    setState(() {
      _loadingInitial = true;
      _errorMessage = null;
    });

    try {
      final permission = await PhotoManager.requestPermissionExtend();
      if (_isDisposed || !mounted) return;

      if (!permission.isAuth) {
        setState(() {
          _loadingInitial = false;
          _errorMessage =
              'Photo library permission denied. Please enable photo library access in Settings to view your photos.';
        });
        return;
      }

      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
      );
      if (_isDisposed || !mounted) return;

      if (albums.isEmpty) {
        setState(() {
          _loadingInitial = false;
          _errorMessage = 'No photo albums found';
        });
        return;
      }

      _album = albums.first;
      await _appendAssetPage(size: _initialBatchSize);
      if (_isDisposed || !mounted) return;

      setState(() {
        _loadingInitial = false;
        if (_assets.isNotEmpty) {
          _selectedAsset = _assets.first;
          _selectedIndex = 0;
        }
      });

      if (_selectedAsset != null) {
        unawaited(_loadSelectedFile());
      }

      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed && mounted) {
          unawaited(_loadRemainingMedia());
        }
      });
    } catch (e) {
      if (mounted && !_isDisposed) {
        setState(() {
          _loadingInitial = false;
          _errorMessage = 'Error loading media: $e';
        });
      }
    }
  }

  Future<void> _appendAssetPage({required int size}) async {
    final album = _album;
    if (album == null || _isDisposed) return;

    final batch = await album.getAssetListPaged(page: _currentPage, size: size);
    if (_isDisposed || !mounted) return;

    _assets.addAll(batch.where((asset) => asset.type == AssetType.image));
    _currentPage++;
    _hasMoreAssets = batch.length >= size;
  }

  Future<void> _loadRemainingMedia() async {
    if (_isDisposed || !mounted || !_hasMoreAssets || _loadingMore) return;

    setState(() => _loadingMore = true);

    try {
      while (_hasMoreAssets && !_isDisposed && mounted) {
        await _appendAssetPage(size: _pageSize);
        if (_isDisposed || !mounted) return;
        setState(() {});
        await Future<void>.delayed(Duration.zero);
      }
    } finally {
      if (mounted && !_isDisposed) {
        setState(() => _loadingMore = false);
      }
    }
  }

  Future<void> _loadSelectedFile() async {
    final asset = _selectedAsset;
    if (asset == null || _isDisposed || !mounted) return;

    setState(() => _loadingSelectedFile = true);

    try {
      final file = await asset.file;
      if (_isDisposed || !mounted || _selectedAsset?.id != asset.id) return;

      setState(() {
        _file = file == null ? null : File(file.path);
        _loadingSelectedFile = false;
      });
    } catch (_) {
      if (mounted && !_isDisposed) {
        setState(() => _loadingSelectedFile = false);
      }
    }
  }

  void _selectAsset(int index) {
    if (index < 0 || index >= _assets.length) return;

    setState(() {
      _selectedIndex = index;
      _selectedAsset = _assets[index];
      _file = null;
    });
    unawaited(_loadSelectedFile());
  }

  Future<void> _pickImageFromGallery() async {
    if (_isDisposed || !mounted) return;

    try {
      final imagePicker = ImagePickerr();
      final pickedFile = await imagePicker.pickImageFromGallery();
      if (_isDisposed || !mounted || pickedFile == null) return;

      if (kIsWeb) {
        _file = pickedFile;
        if (!mounted || _isDisposed) return;
        setState(() => _selectedIndex = 0);
      } else {
        _file = File(pickedFile.path);
        if (!mounted || _isDisposed) return;
        setState(() {
          _selectedIndex = 0;
        });
      }
    } catch (e) {
      if (!mounted || _isDisposed) return;
      final errorMessage =
          e.toString().contains('permission') ||
              e.toString().contains('Permission')
          ? e.toString()
          : 'Error picking image from gallery: $e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _pickImageFromCamera() async {
    if (_isDisposed || !mounted) return;

    try {
      final imagePicker = ImagePickerr();
      final pickedFile = await imagePicker.pickImageFromCamera();
      if (_isDisposed || !mounted || pickedFile == null) return;

      if (kIsWeb) {
        _file = pickedFile;
        if (!mounted || _isDisposed) return;
        setState(() => _selectedIndex = 0);
      } else {
        _file = File(pickedFile.path);
        if (!mounted || _isDisposed) return;
        setState(() => _selectedIndex = 0);
      }
    } catch (e) {
      if (!mounted || _isDisposed) return;
      final errorMessage =
          e.toString().contains('permission') ||
              e.toString().contains('Permission')
          ? e.toString()
          : 'Error taking photo: $e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _openEditorThenCaption() async {
    if (_file == null) return;
    final composed = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CanvasEditorScreen(baseImage: _file, doneLabel: 'Next'),
      ),
    );
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddPostTextScreen(composed ?? _file),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showGallery = !kIsWeb && _errorMessage == null;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        elevation: 0,
        title: const Text('New Post', style: TextStyle(color: Colors.black)),
        centerTitle: false,
        actions: [
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: GestureDetector(
                onTap: _file == null ? null : _openEditorThenCaption,
                child: Text(
                  'Next',
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: _file == null ? Colors.grey : Colors.blue,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _errorMessage != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _loadInitialMedia,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  SizedBox(
                    height: 375.h,
                    width: double.infinity,
                    child: _buildPreview(),
                  ),
                  SizedBox(
                    height: 40.h,
                    child: Row(
                      children: [
                        SizedBox(width: 10.w),
                        Text(
                          kIsWeb ? 'Selected' : 'Recent',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_loadingMore) ...[
                          SizedBox(width: 8.w),
                          SizedBox(
                            width: 14.w,
                            height: 14.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (kIsWeb) _buildWebPickActions(),
                      ],
                    ),
                  ),
                  if (showGallery)
                    Expanded(
                      child: _loadingInitial && _assets.isEmpty
                          ? const Center(child: CircularProgressIndicator())
                          : GridView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: _assets.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    mainAxisSpacing: 1,
                                    crossAxisSpacing: 2,
                                  ),
                              itemBuilder: (context, index) {
                                return _GalleryThumbnail(
                                  asset: _assets[index],
                                  selected: index == _selectedIndex,
                                  onTap: () => _selectAsset(index),
                                );
                              },
                            ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildPreview() {
    if (kIsWeb) {
      if (_file == null) {
        return ImagePickerEmptyState(
          isWeb: true,
          onCameraTap: _pickImageFromCamera,
          onGalleryTap: _pickImageFromGallery,
        );
      }
      if (_file is XFile) {
        return FutureBuilder<Uint8List>(
          future: (_file as XFile).readAsBytes(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Image.memory(snapshot.data!, fit: BoxFit.cover);
            }
            return const Center(child: CircularProgressIndicator());
          },
        );
      }
    }

    if (_selectedAsset == null) {
      if (_loadingInitial) {
        return const Center(child: CircularProgressIndicator());
      }
      return ImagePickerEmptyState(
        onCameraTap: _pickImageFromCamera,
        onGalleryTap: _pickImageFromGallery,
      );
    }

    return _MainPreview(
      asset: _selectedAsset!,
      file: _file is File ? _file as File : null,
      loadingFile: _loadingSelectedFile,
    );
  }

  Widget _buildWebPickActions() {
    return Padding(
      padding: EdgeInsets.only(right: 10.w),
      child: Row(
        children: [
          _WebPickButton(
            tooltip: 'Take Photo',
            icon: CupertinoIcons.camera,
            onTap: _pickImageFromCamera,
          ),
          SizedBox(width: 8.w),
          _WebPickButton(
            tooltip: 'Choose from Gallery',
            icon: CupertinoIcons.photo_on_rectangle,
            onTap: _pickImageFromGallery,
          ),
        ],
      ),
    );
  }
}

class _MainPreview extends StatefulWidget {
  const _MainPreview({
    required this.asset,
    required this.file,
    required this.loadingFile,
  });

  final AssetEntity asset;
  final File? file;
  final bool loadingFile;

  @override
  State<_MainPreview> createState() => _MainPreviewState();
}

class _MainPreviewState extends State<_MainPreview> {
  Uint8List? _previewBytes;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  @override
  void didUpdateWidget(_MainPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset.id != widget.asset.id) {
      _previewBytes = null;
      _loadError = null;
      _loadPreview();
    }
  }

  Future<void> _loadPreview() async {
    final context = this.context;
    if (!context.mounted) return;

    final assetId = widget.asset.id;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final width = (MediaQuery.sizeOf(context).width * pixelRatio).round();
    final targetWidth = width.clamp(800, 2400);

    try {
      final bytes = await widget.asset.thumbnailDataWithSize(
        ThumbnailSize(targetWidth, targetWidth),
        quality: 92,
      );
      if (!mounted || widget.asset.id != assetId) return;
      setState(() {
        _previewBytes = bytes;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted || widget.asset.id != assetId) return;
      setState(() => _loadError = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.file != null) {
      return Image.file(widget.file!, fit: BoxFit.cover, width: double.infinity);
    }

    if (_previewBytes != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.memory(_previewBytes!, fit: BoxFit.cover, width: double.infinity),
          if (widget.loadingFile)
            const Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      );
    }

    if (_loadError != null) {
      return const ColoredBox(
        color: Color(0xFFF3F4F6),
        child: Center(child: Icon(Icons.broken_image_outlined)),
      );
    }

    return const ColoredBox(
      color: Color(0xFFF3F4F6),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _GalleryThumbnail extends StatelessWidget {
  const _GalleryThumbnail({
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final AssetEntity asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<Uint8List?>(
            future: asset.thumbnailDataWithSize(
              const ThumbnailSize(200, 200),
              quality: 80,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                return Image.memory(snapshot.data!, fit: BoxFit.cover);
              }
              return ColoredBox(
                color: Colors.grey.shade300,
                child: snapshot.hasError
                    ? null
                    : const Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
              );
            },
          ),
          if (selected)
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                color: Colors.black.withValues(alpha: 0.25),
              ),
              child: const Center(
                child: Icon(Icons.check_circle, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}

class _WebPickButton extends StatelessWidget {
  const _WebPickButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, -2.h),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 40.w,
              height: 40.h,
              child: Icon(icon, color: Colors.black, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
