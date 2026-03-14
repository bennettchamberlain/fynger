import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScrollableTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String placeholder;
  final IconData icon;
  final bool obscureText;

  const ScrollableTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.placeholder,
    required this.icon,
    this.obscureText = false,
  });

  @override
  State<ScrollableTextField> createState() => _ScrollableTextFieldState();
}

class _ScrollableTextFieldState extends State<ScrollableTextField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    if (widget.focusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted || !widget.focusNode.hasFocus) return;
        
        try {
          // Only try to ensure visible if we have a valid scrollable context
          final scrollable = Scrollable.maybeOf(context);
          if (scrollable != null) {
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: 0.1, // Position field 10% from top when scrolled
            );
          }
        } catch (e) {
          // Silently ignore if scroll position is not attached or widget is disposed
          // This can happen when the widget is being disposed or rebuilt
          // The assertion error is caught here to prevent crashes
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.systemGrey6,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: widget.focusNode.hasFocus
              ? CupertinoColors.activeBlue
              : CupertinoColors.systemGrey4,
          width: widget.focusNode.hasFocus ? 2 : 1,
        ),
      ),
      child: CupertinoTextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        placeholder: widget.placeholder,
        obscureText: widget.obscureText,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        style: TextStyle(fontSize: 16.sp, color: CupertinoColors.black),
        placeholderStyle: TextStyle(
          fontSize: 16.sp,
          color: CupertinoColors.placeholderText,
        ),
        prefix: Padding(
          padding: EdgeInsets.only(left: 12.w),
          child: Icon(
            widget.icon,
            color: widget.focusNode.hasFocus
                ? CupertinoColors.activeBlue
                : CupertinoColors.placeholderText,
            size: 22.sp,
          ),
        ),
        decoration: const BoxDecoration(),
      ),
    );
  }
}
