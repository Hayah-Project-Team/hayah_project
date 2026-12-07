import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

abstract final class AppToast {
  static const _ink = Color(0xFF153943);
  static const _teal = Color(0xFF2A9D8F);
  static const _coral = Color(0xFFE76F51);
  static const _amber = Color(0xFFF4A261);

  static void success(
    BuildContext context,
    String message, {
    String? description,
  }) {
    _show(
      context,
      message,
      description: description,
      type: ToastificationType.success,
      color: _teal,
    );
  }

  static void error(
    BuildContext context,
    String message, {
    String? description,
  }) {
    _show(
      context,
      message,
      description: description,
      type: ToastificationType.error,
      color: _coral,
    );
  }

  static void info(
    BuildContext context,
    String message, {
    String? description,
  }) {
    _show(
      context,
      message,
      description: description,
      type: ToastificationType.info,
      color: _ink,
    );
  }

  static void warning(
    BuildContext context,
    String message, {
    String? description,
  }) {
    _show(
      context,
      message,
      description: description,
      type: ToastificationType.warning,
      color: _amber,
    );
  }

  static void _show(
    BuildContext context,
    String message, {
    String? description,
    required ToastificationType type,
    required Color color,
  }) {
    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.flat,
      alignment: Alignment.topCenter,
      direction: TextDirection.rtl,
      autoCloseDuration: const Duration(seconds: 4),
      title: Text(message, textDirection: TextDirection.rtl),
      description: description == null || description.isEmpty
          ? null
          : Text(description, textDirection: TextDirection.rtl),
      primaryColor: color,
      backgroundColor: Colors.white,
      foregroundColor: _ink,
      borderRadius: BorderRadius.circular(14),
      margin: const EdgeInsets.all(12),
      showProgressBar: false,
    );
  }
}
