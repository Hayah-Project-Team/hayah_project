import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum _ToastKind { success, error, warning, info }

/// البانر اللي بينزل من فوق، بنفس شكل الـ toast في تصميم HTML.
///
/// نفس الأسماء القديمة (success / error / warning / info) فمش محتاج تغيّري أي شاشة.
abstract final class AppToast {
  static OverlayEntry? _entry;

  static void success(BuildContext context, String message, {String? description}) =>
      _show(context, message, description: description, kind: _ToastKind.success);

  static void error(BuildContext context, String message, {String? description}) =>
      _show(context, message, description: description, kind: _ToastKind.error);

  static void warning(BuildContext context, String message, {String? description}) =>
      _show(context, message, description: description, kind: _ToastKind.warning);

  static void info(BuildContext context, String message, {String? description}) =>
      _show(context, message, description: description, kind: _ToastKind.info);

  static void _show(
    BuildContext context,
    String message, {
    String? description,
    required _ToastKind kind,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _remove();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastBanner(
        title: message,
        description: description,
        kind: kind,
        onClosed: () {
          if (!identical(_entry, entry)) return;
          _entry = null;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (entry.mounted) entry.remove();
          });
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  static void _remove() {
    _entry?.remove();
    _entry = null;
  }
}

class _ToastBanner extends StatefulWidget {
  const _ToastBanner({
    required this.title,
    required this.description,
    required this.kind,
    required this.onClosed,
  });

  final String title;
  final String? description;
  final _ToastKind kind;
  final VoidCallback onClosed;

  @override
  State<_ToastBanner> createState() => _ToastBannerState();
}

class _ToastBannerState extends State<_ToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
    _timer = Timer(const Duration(seconds: 4), _close);
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    await _controller.reverse();
    if (mounted) widget.onClosed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Color get _accent {
    switch (widget.kind) {
      case _ToastKind.success:
        return AppColors.teal;
      case _ToastKind.error:
        return AppColors.coral;
      case _ToastKind.warning:
        return AppColors.peach;
      case _ToastKind.info:
        return AppColors.coral;
    }
  }

  IconData get _icon {
    switch (widget.kind) {
      case _ToastKind.success:
        return Icons.check_circle_outline;
      case _ToastKind.error:
        return Icons.error_outline;
      case _ToastKind.warning:
        return Icons.warning_amber_rounded;
      case _ToastKind.info:
        return Icons.notifications_active_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final description = widget.description?.trim();

    return Positioned(
      top: 0,
      left: 12,
      right: 12,
      child: SafeArea(
        bottom: false,
        child: SlideTransition(
          position: _slide,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.deep,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_icon, size: 17, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        if (description != null && description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            description,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 11.5,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: _close,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
