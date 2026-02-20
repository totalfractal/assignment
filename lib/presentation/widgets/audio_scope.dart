import 'package:flutter/material.dart';
import 'package:pipes/utils/audio_controller.dart';

/// {@template audio_scope_controller}
/// A controller that provides audio operations through the widget tree.
/// {@endtemplate}
abstract interface class AudioScopeController {
  /// Play a sound effect.
  void play(String source, {double volume = 1.0});

  /// Play background music.
  void playMusic(String source, {double volume = 0.5});

  /// Stop background music.
  void stopMusic();

  /// Stop all sounds.
  void stopAll();

  /// Set volume for all sounds.
  void setVolume(double volume);
}

/// {@template audio_scope}
/// Audio scope provides audio controller to the entire widget tree.
/// Place it at the top of the widget tree to access audio everywhere.
/// {@endtemplate}
class AudioScope extends StatefulWidget {
  /// {@macro audio_scope}
  const AudioScope({required this.child, super.key});

  /// The child widget.
  final Widget child;

  /// Get the [AudioScopeController] of the closest [AudioScope] ancestor.
  static AudioScopeController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InheritedAudioScope>()!.controller;

  @override
  State<AudioScope> createState() => _AudioScopeState();
}

class _AudioScopeState extends State<AudioScope> implements AudioScopeController {
  final AudioController _controller = AudioController();

  @override
  Widget build(BuildContext context) {
    return _InheritedAudioScope(controller: this, child: widget.child);
  }

  @override
  void play(String source, {double volume = 1.0}) {
    _controller.playSound(source, volume: volume);
  }

  @override
  void playMusic(String source, {double volume = 0.5}) {
    _controller.playMusic(source, volume: volume);
  }

  @override
  void stopMusic() {
    _controller.stopMusic();
  }

  @override
  void stopAll() {
    _controller.stopAll();
  }

  @override
  void setVolume(double volume) {
    _controller.setVolume(volume);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _InheritedAudioScope extends InheritedWidget {
  const _InheritedAudioScope({required this.controller, required super.child});

  final AudioScopeController controller;

  @override
  bool updateShouldNotify(_InheritedAudioScope oldWidget) => controller != oldWidget.controller;
}
