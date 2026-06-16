import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fynger/features/canvas_editor/presentation/canvas_editor_screen.dart';
import 'package:fynger/screen/addpost_text.dart';
import 'package:fynger/util/imagepicker.dart';
import 'package:fynger/widgets/image_picker_empty_state.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_manager/photo_manager.dart';

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final List<Widget> _mediaList = [];
  final List<dynamic> path =
      []; // Changed to dynamic to support both File and XFile
  dynamic _file; // Changed to dynamic to support both File and XFile
  int currentPage = 0;
  int? lastPage;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _isDisposed = false;
    // Reset state when widget is initialized
    _resetState();
    _fetchNewMedia();
  }

  void _resetState() {
    if (!mounted) return;
    _mediaList.clear();
    path.clear();
    _file = null;
    currentPage = 0;
    lastPage = null;
    _isLoading = false;
    _errorMessage = null;
    indexx = 0;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> _fetchNewMedia() async {
    if (_isDisposed || !mounted) return;

    if (kIsWeb) {
      // On web, use image_picker directly
      await _fetchMediaForWeb();
    } else {
      // On mobile/desktop, use photo_manager
      await _fetchMediaForMobile();
    }
  }

  Future<void> _fetchMediaForWeb() async {
    if (_isDisposed || !mounted) return;

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      // On web, we'll show a button to pick images instead of loading gallery
      // For now, we'll just show an empty state with a pick button
      if (mounted && !_isDisposed) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted && !_isDisposed) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Error loading media: $e';
        });
      }
    }
  }

  Future<void> _fetchMediaForMobile() async {
    if (_isDisposed || !mounted) return;

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      lastPage = currentPage;
      final PermissionState ps = await PhotoManager.requestPermissionExtend();

      if (_isDisposed || !mounted) return;

      if (!ps.isAuth) {
        if (mounted && !_isDisposed) {
          setState(() {
            _isLoading = false;
            _errorMessage =
                'Photo library permission denied. Please enable photo library access in Settings to view your photos.';
          });
        }
        return;
      }

      List<AssetPathEntity> album = await PhotoManager.getAssetPathList(
        type: RequestType.image,
      );

      if (_isDisposed || !mounted) return;

      if (album.isEmpty) {
        if (mounted && !_isDisposed) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'No photo albums found';
          });
        }
        return;
      }

      List<AssetEntity> media = await album[0].getAssetListPaged(
        page: currentPage,
        size: 60,
      );

      if (_isDisposed || !mounted) return;

      for (var asset in media) {
        if (_isDisposed || !mounted) break;

        if (asset.type == AssetType.image) {
          final file = await asset.file;
          if (file != null && !_isDisposed && mounted) {
            path.add(File(file.path));
            if (_file == null) {
              _file = path[0];
            }
          }
        }
      }

      if (_isDisposed || !mounted) return;

      List<Widget> temp = [];
      for (var asset in media) {
        if (_isDisposed || !mounted) break;

        temp.add(
          FutureBuilder(
            future: asset.thumbnailDataWithSize(ThumbnailSize(200, 200)),
            builder: (context, snapshot) {
              // Check if widget is still mounted before building
              if (!mounted) {
                return const SizedBox.shrink();
              }

              if (snapshot.connectionState == ConnectionState.done &&
                  snapshot.hasData) {
                return Container(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.memory(snapshot.data!, fit: BoxFit.cover),
                      ),
                    ],
                  ),
                );
              }

              return Container(
                color: Colors.grey[300],
                child: const Center(child: CircularProgressIndicator()),
              );
            },
          ),
        );
      }

      if (mounted && !_isDisposed) {
        setState(() {
          _mediaList.addAll(temp);
          currentPage++;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted && !_isDisposed) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Error loading media: $e';
        });
      }
    }
  }

  Future<void> _pickImageFromGallery() async {
    if (_isDisposed || !mounted) return;

    try {
      final imagePicker = ImagePickerr();
      final XFile? pickedFile = await imagePicker.pickImageFromGallery();

      if (_isDisposed || !mounted) return;

      if (pickedFile != null) {
        if (kIsWeb) {
          // On web, use XFile directly
          _file = pickedFile;
          final bytes = await pickedFile.readAsBytes();

          if (mounted && !_isDisposed) {
            setState(() {
              _mediaList.insert(0, Image.memory(bytes, fit: BoxFit.cover));
              path.insert(0, pickedFile);
              indexx = 0;
            });
          }
        } else {
          // On mobile, convert to File
          _file = File(pickedFile.path);

          if (mounted && !_isDisposed) {
            setState(() {
              _mediaList.insert(
                0,
                Image.file(_file as File, fit: BoxFit.cover),
              );
              path.insert(0, _file);
              indexx = 0;
            });
          }
        }
      }
    } catch (e) {
      if (mounted && !_isDisposed) {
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
  }

  Future<void> _pickImageFromCamera() async {
    if (_isDisposed || !mounted) return;

    try {
      final imagePicker = ImagePickerr();
      final XFile? pickedFile = await imagePicker.pickImageFromCamera();

      if (_isDisposed || !mounted) return;

      if (pickedFile != null) {
        if (kIsWeb) {
          // On web, use XFile directly
          _file = pickedFile;
          final bytes = await pickedFile.readAsBytes();

          if (mounted && !_isDisposed) {
            setState(() {
              _mediaList.insert(0, Image.memory(bytes, fit: BoxFit.cover));
              path.insert(0, pickedFile);
              indexx = 0;
            });
          }
        } else {
          // On mobile, convert to File
          _file = File(pickedFile.path);

          if (mounted && !_isDisposed) {
            setState(() {
              _mediaList.insert(
                0,
                Image.file(_file as File, fit: BoxFit.cover),
              );
              path.insert(0, _file);
              indexx = 0;
            });
          }
        }
      }
    } catch (e) {
      if (mounted && !_isDisposed) {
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
  }

  int indexx = 0;

  /// Open the canvas editor on the selected photo, then continue to the
  /// caption screen with the decorated result (or the raw photo if the user
  /// backed out of the editor).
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
                  style: TextStyle(fontSize: 15.sp, color: Colors.blue),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_errorMessage!),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _fetchNewMedia,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                child: Container(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 375.h,
                        child: _file == null
                            ? ImagePickerEmptyState(
                                isWeb: kIsWeb,
                                onCameraTap: _pickImageFromCamera,
                                onGalleryTap: _pickImageFromGallery,
                              )
                            : GridView.builder(
                                itemCount: _mediaList.isEmpty
                                    ? _mediaList.length
                                    : 1,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 1,
                                      mainAxisSpacing: 1,
                                      crossAxisSpacing: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  return _mediaList[indexx];
                                },
                              ),
                      ),
                      Container(
                        width: double.infinity,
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
                            const Spacer(),
                            if (kIsWeb)
                              Padding(
                                padding: EdgeInsets.only(right: 10.w),
                                child: Row(
                                  children: [
                                    Transform.translate(
                                      offset: Offset(0, -2.h),
                                      child: Tooltip(
                                        message: 'Take Photo',
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap: _pickImageFromCamera,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Container(
                                              width: 40.w,
                                              height: 40.h,
                                              alignment: Alignment.center,
                                              child: const Icon(
                                                CupertinoIcons.camera,
                                                color: Colors.black,
                                                size: 24,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Transform.translate(
                                      offset: Offset(0, -2.h),
                                      child: Tooltip(
                                        message: 'Choose from Gallery',
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap: _pickImageFromGallery,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Container(
                                              width: 40.w,
                                              height: 40.h,
                                              alignment: Alignment.center,
                                              child: const Icon(
                                                CupertinoIcons
                                                    .photo_on_rectangle,
                                                color: Colors.black,
                                                size: 24,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        itemCount: _mediaList.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 1,
                              crossAxisSpacing: 2,
                            ),
                        itemBuilder: (context, index) {
                          if (index >= _mediaList.length ||
                              index >= path.length) {
                            return const SizedBox.shrink();
                          }
                          return GestureDetector(
                            onTap: () {
                              if (mounted && !_isDisposed) {
                                setState(() {
                                  indexx = index;
                                  _file = path[index];
                                });
                              }
                            },
                            child: _mediaList[index],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
