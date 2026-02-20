import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pipes/domain/board_controller.dart';
import 'package:pipes/domain/models/pipe.dart';

class StatusBar extends StatefulWidget {
  const StatusBar({required this.controller, super.key});

  final BoardController controller;

  @override
  State<StatusBar> createState() => _StatusBarState();
}

class _StatusBarState extends State<StatusBar> {
  @override
  Widget build(final BuildContext context) {
    return SizedBox(
      height: kToolbarHeight * 2,
      child: ValueListenableBuilder<List<Pipe>>(
        valueListenable: widget.controller,
        builder: (final context, final grid, _) {
          final bool isVictory = widget.controller.isVictory;
          final int score = widget.controller.score;

          if (isVictory) {
            return _Victory(score: score);
          } else {
            return _Score(score: score);
          }
        },
      ),
    );
  }
}

class _Victory extends StatefulWidget {
  const _Victory({required this.score});

  final int score;

  @override
  State<_Victory> createState() => _VictoryState();
}

class _VictoryState extends State<_Victory> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  late final AnimationController _particlesController;

  final List<_StarParticle> _particles = List.generate(
    20,
    (i) => _StarParticle(
      delay: i * 0.025,
      angle: (i / 20) * 2 * math.pi,
      speed: 0.5 + (i % 5) * 0.2,
      color: Colors.primaries[i % Colors.primaries.length],
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this)
      ..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _particlesController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _particlesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          ..._particles.map(
            (particle) => _StarParticleWidget(particle: particle, controller: _particlesController),
          ),
          ScaleTransition(
            scale: _animation,
            child: Text(
              'Victory! Score: ${widget.score}',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarParticle {
  _StarParticle({
    required this.delay,
    required this.angle,
    required this.speed,
    required this.color,
  });

  final double delay;
  final double angle;
  final double speed;
  final Color color;
}

class _StarParticleWidget extends StatelessWidget {
  const _StarParticleWidget({required this.particle, required this.controller});

  final _StarParticle particle;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final cycleValue = controller.value % 1.0;

        if (cycleValue < particle.delay) {
          return const SizedBox.shrink();
        }

        final progress = (cycleValue - particle.delay) * 3;
        final distance = progress * particle.speed * 80;

        final x = distance * math.cos(particle.angle);
        final y = distance * math.sin(particle.angle);
        final opacity = 1.0 - progress * 0.4;

        if (opacity <= 0) {
          return const SizedBox.shrink();
        }

        return Transform.translate(
          offset: Offset(x, y),
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: controller.value * 2 * math.pi,
              child: Icon(
                Icons.star,
                color: particle.color.withOpacity(opacity),
                size: 16 + particle.speed * 8,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Score: ', style: Theme.of(context).textTheme.headlineLarge),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              // Свайп-эффект: вход справа → выход налево
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.5), // Новый вопрос входит справа снизу
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(
                  opacity: animation,
                  child: Text('$score', style: Theme.of(context).textTheme.headlineLarge),
                ),
              );
            },
            child: Text(
              key: ValueKey(score),
              '$score',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
        ],
      ),
    );
  }
}
