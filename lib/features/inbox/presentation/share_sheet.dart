import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fynger/features/shared/data/social_repository.dart';
import 'package:fynger/features/shared/models/social_models.dart';
import 'package:fynger/util/image_cached.dart';

typedef ShareSender = Future<void> Function(String recipientId, String message);

enum ShareComposerStatus { browsing, sending, sent, failure }

class ShareComposerState {
  const ShareComposerState({
    this.status = ShareComposerStatus.browsing,
    this.query = '',
    this.users = const [],
    this.errorMessage,
  });

  final ShareComposerStatus status;
  final String query;
  final List<SocialUser> users;
  final String? errorMessage;

  ShareComposerState copyWith({
    ShareComposerStatus? status,
    String? query,
    List<SocialUser>? users,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ShareComposerState(
      status: status ?? this.status,
      query: query ?? this.query,
      users: users ?? this.users,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class ShareComposerCubit extends Cubit<ShareComposerState> {
  ShareComposerCubit({required SocialRepository repository})
    : _repository = repository,
      super(const ShareComposerState()) {
    _bindUsers();
  }

  final SocialRepository _repository;
  Stream<List<SocialUser>>? _stream;
  StreamSubscription<List<SocialUser>>? _subscription;

  void updateQuery(String query) {
    emit(state.copyWith(query: query, clearError: true));
    _bindUsers();
  }

  void _bindUsers() {
    _subscription?.cancel();
    _stream = _repository.searchUsers(state.query);
    _subscription = _stream!.listen(
      (users) => emit(
        state.copyWith(
          users: users,
          status: ShareComposerStatus.browsing,
          clearError: true,
        ),
      ),
      onError: (Object error) => emit(
        state.copyWith(
          status: ShareComposerStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  Future<void> send({
    required String recipientId,
    required String message,
    required ShareSender sender,
  }) async {
    emit(state.copyWith(status: ShareComposerStatus.sending, clearError: true));
    try {
      await sender(recipientId, message);
      emit(state.copyWith(status: ShareComposerStatus.sent, clearError: true));
    } catch (error) {
      emit(
        state.copyWith(
          status: ShareComposerStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

Future<void> showShareSheet({
  required BuildContext context,
  required String title,
  required ShareSender onSend,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider(
      create: (_) =>
          ShareComposerCubit(repository: context.read<SocialRepository>()),
      child: _ShareSheet(title: title, onSend: onSend),
    ),
  );
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.title, required this.onSend});

  final String title;
  final ShareSender onSend;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShareComposerCubit, ShareComposerState>(
      listener: (context, state) {
        if (state.status == ShareComposerStatus.sent) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Shared to inbox.')));
        }
      },
      builder: (context, state) {
        return DraggableScrollableSheet(
          initialChildSize: 0.82,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
                children: [
                  Center(
                    child: Container(
                      width: 42.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD7DAE3),
                        borderRadius: BorderRadius.circular(999.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'A real share flow should let you route content into another person’s inbox with context, not just flash a generic toast.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6F7285),
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  TextField(
                    onChanged: context.read<ShareComposerCubit>().updateQuery,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Find someone',
                    ),
                  ),
                  SizedBox(height: 12.h),
                  TextField(
                    controller: _messageController,
                    maxLines: 2,
                    decoration: const InputDecoration(hintText: 'Add a note'),
                  ),
                  if (state.errorMessage != null) ...[
                    SizedBox(height: 12.h),
                    Text(
                      state.errorMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF9E2A2B),
                      ),
                    ),
                  ],
                  SizedBox(height: 16.h),
                  ...state.users.map(
                    (user) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        radius: 24.r,
                        child: ClipOval(
                          child: SizedBox(
                            width: 48.w,
                            height: 48.w,
                            child: CachedImage(user.avatarUrl),
                          ),
                        ),
                      ),
                      title: Text(user.username),
                      subtitle: Text(
                        user.bio,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: FilledButton(
                        onPressed: state.status == ShareComposerStatus.sending
                            ? null
                            : () => context.read<ShareComposerCubit>().send(
                                recipientId: user.id,
                                message: _messageController.text,
                                sender: widget.onSend,
                              ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.black,
                        ),
                        child: const Text('Send'),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
