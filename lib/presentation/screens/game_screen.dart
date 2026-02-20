import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipes/domain/board_controller.dart';
import 'package:pipes/domain/models/pipe.dart';
import 'package:pipes/presentation/widgets/audio_scope.dart';
import 'package:pipes/presentation/widgets/game/pipe_tile.dart';
import 'package:pipes/presentation/widgets/game/status_bar.dart';
import 'package:pipes/presentation/widgets/vibration_scope.dart';
import 'package:pipes/utils/audio_sounds.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({required this.size, super.key});

  final int size;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final BoardController _controller = BoardController();
  late AudioScopeController _audio;
  late VibrationScopeController _vibration;
  bool _victoryTriggered = false;

  @override
  void initState() {
    super.initState();
    _controller
      ..generateBoard(widget.size)
      ..addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (_controller.isVictory && !_victoryTriggered) {
      _victoryTriggered = true;
      _audio.play(AudioSounds.victory, volume: 0.7);
      _vibration.victory();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio = AudioScope.of(context);
    _vibration = VibrationScope.of(context);
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Logopotam Assignment'), centerTitle: true),
      body: ValueListenableBuilder<List<Pipe>>(
        valueListenable: _controller,
        builder: (final context, final grid, _) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.width * 0.4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                StatusBar(controller: _controller),
                const Spacer(),
                Expanded(
                  flex: 8,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _controller.size,
                        ),
                        itemCount: grid.length,
                        itemBuilder: (final context, final index) {
                          return PipeTile(
                            controller: _controller,
                            index: index,
                            onPressed: () => _onPipePressed(index),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => _controller.generateBoard(widget.size),
                  child: const Text('New Game'),
                ),
                const Spacer(),
              ],
            ),
          );
        },
      ),
    );
  }

  void _onPipePressed(int index) {
    _controller.handleTap(index);
    _audio.play(AudioSounds.press, volume: 0.7);
    _vibration.tap();
  }
}
