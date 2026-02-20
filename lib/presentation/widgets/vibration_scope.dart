import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:vibration/vibration.dart';

/// {@template vibration_scope_controller}
/// A controller that provides vibration operations through the widget tree.
/// {@endtemplate}
abstract interface class VibrationScopeController {
  /// Trigger light haptic feedback (for taps).
  void tap();

  /// Trigger medium haptic feedback.
  void medium();

  /// Trigger heavy haptic feedback.
  void heavy();

  /// Trigger victory vibration pattern.
  void victory();

  /// Stop all vibrations.
  void stop();
}

/// {@template vibration_scope}
/// Vibration scope provides haptic feedback controller to the entire widget tree.
/// Place it at the top of the widget tree to access vibrations everywhere.
/// {@endtemplate}
class VibrationScope extends StatefulWidget {
  /// {@macro vibration_scope}
  const VibrationScope({required this.child, super.key});

  /// The child widget.
  final Widget child;

  /// Get the [VibrationScopeController] of the closest [VibrationScope] ancestor.
  static VibrationScopeController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InheritedVibrationScope>()!.controller;

  @override
  State<VibrationScope> createState() => _VibrationScopeState();
}

class _VibrationScopeState extends State<VibrationScope> implements VibrationScopeController {
  @override
  Widget build(BuildContext context) {
    return _InheritedVibrationScope(controller: this, child: widget.child);
  }

  @override
  void tap() {
    Vibration.vibrate(duration: 50);
  }

  @override
  void medium() {
    Vibration.vibrate(duration: 100);
  }

  @override
  void heavy() {
    Vibration.vibrate(duration: 200);
  }

  @override
  void victory() {
    Vibration.vibrate(
      pattern: [0, 200, 100, 200, 100, 200, 100, 400],
      intensities: [0, 128, 0, 128, 0, 128, 0, 255],
    );
  }

  @override
  void stop() {
    Vibration.cancel();
  }

  @override
  void dispose() {
    Vibration.cancel();
    super.dispose();
  }
}

class _InheritedVibrationScope extends InheritedWidget {
  const _InheritedVibrationScope({required this.controller, required super.child});

  final VibrationScopeController controller;

  @override
  bool updateShouldNotify(_InheritedVibrationScope oldWidget) => controller != oldWidget.controller;
}
