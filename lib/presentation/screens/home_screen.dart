import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pipes/domain/models/difficulty.dart';
import 'package:pipes/presentation/screens/game_screen.dart';
import 'package:pipes/presentation/widgets/audio_scope.dart';
import 'package:pipes/presentation/widgets/home/logo.dart';
import 'package:pipes/presentation/widgets/home/start_buttons.dart';
import 'package:pipes/utils/audio_sounds.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AudioScopeController _audio;
  bool _isMuted = false;
  double _volume = 0.3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audio = AudioScope.of(context)..playMusic(AudioSounds.background, volume: _volume);
    });
  }

  @override
  void dispose() {
    _audio.stopMusic();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(flex: 5),
            const Logo(),
            const Spacer(flex: 5),
            StartButtons(onPressed: start),
            const Spacer(),
            AudioSettings(
              isMuted: _isMuted,
              volume: _volume,
              onVolumeChanged: (value) {
                setState(() {
                  _volume = value;
                  _isMuted = value == 0;
                });
                _audio.setVolume(value);
              },
              onMuteToggle: () {
                setState(() {
                  _isMuted = !_isMuted;

                  if (!_isMuted) {
                    _audio.setVolume(_volume);
                  } else {
                    _audio.setVolume(0);
                  }
                });
              },
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  FutureOr<void> start(final Difficulty difficulty) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => GameScreen(size: difficulty.size)));
  }
}

class AudioSettings extends StatelessWidget {
  const AudioSettings({
    super.key,
    required this.isMuted,
    required this.volume,
    required this.onVolumeChanged,
    required this.onMuteToggle,
  });

  final bool isMuted;
  final double volume;
  final ValueChanged<double> onVolumeChanged;
  final VoidCallback onMuteToggle;

  @override
  Widget build(final BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(isMuted ? Icons.volume_off : Icons.volume_up),
                onPressed: onMuteToggle,
              ),
              const SizedBox(width: 12),
              Expanded(child: Slider(value: isMuted ? 0 : volume, onChanged: onVolumeChanged)),
            ],
          ),
          Text(
            '${(isMuted ? 0 : volume * 100).toInt()}%',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
