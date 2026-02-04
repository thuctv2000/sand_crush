import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/theme_constants.dart';

/// Particle data for falling sand effect
class _SandParticle {
  double x;
  double y;
  double velocityY;
  double size;
  Color color;

  _SandParticle({
    required this.x,
    required this.y,
    required this.velocityY,
    required this.size,
    required this.color,
  });
}

/// Loading screen with falling block animation
class LoadingScreen extends StatefulWidget {
  final VoidCallback onLoadingComplete;

  const LoadingScreen({super.key, required this.onLoadingComplete});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late AnimationController _blockController;
  late AnimationController _particleController;
  late Animation<double> _blockFallAnimation;
  late Animation<double> _blockBounceAnimation;

  final List<_SandParticle> _particles = [];
  final Random _random = Random();

  bool _showParticles = false;
  bool _showText = false;

  // Yellow block color
  static const Color _blockColor = Color(0xFFFFD700);
  static const Color _blockDarkColor = Color(0xFFB8960B);

  @override
  void initState() {
    super.initState();

    // Block fall animation
    _blockController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _blockFallAnimation = Tween<double>(begin: -100, end: 200).animate(
      CurvedAnimation(parent: _blockController, curve: Curves.bounceOut),
    );

    _blockBounceAnimation = Tween<double>(begin: 1.0, end: 1.0).animate(
      CurvedAnimation(parent: _blockController, curve: Curves.bounceOut),
    );

    // Particle animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _particleController.addListener(() {
      if (_showParticles) {
        _updateParticles();
      }
    });

    _blockController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _startParticles();
      }
    });

    // Start animation
    _blockController.forward();
  }

  void _startParticles() {
    setState(() {
      _showParticles = true;
      _generateParticles();
    });

    _particleController.repeat();

    // Show text after particles start
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _showText = true;
        });
      }
    });

    // Navigate to game after loading
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        widget.onLoadingComplete();
      }
    });
  }

  void _generateParticles() {
    _particles.clear();
    final screenWidth = MediaQuery.of(context).size.width;
    final centerX = screenWidth / 2;

    // Create particles around the block position
    for (int i = 0; i < 50; i++) {
      final offsetX = (_random.nextDouble() - 0.5) * 80;
      final offsetY = _random.nextDouble() * 40;

      _particles.add(_SandParticle(
        x: centerX + offsetX,
        y: 200 + 40 + offsetY,
        velocityY: 1 + _random.nextDouble() * 3,
        size: 3 + _random.nextDouble() * 4,
        color: _random.nextBool() ? _blockColor : _blockDarkColor,
      ));
    }
  }

  void _updateParticles() {
    setState(() {
      for (var particle in _particles) {
        particle.y += particle.velocityY;
        particle.velocityY += 0.2; // Gravity

        // Reset particle when it goes off screen
        if (particle.y > MediaQuery.of(context).size.height) {
          final screenWidth = MediaQuery.of(context).size.width;
          final centerX = screenWidth / 2;
          particle.x = centerX + (_random.nextDouble() - 0.5) * 80;
          particle.y = 200 + 40 + _random.nextDouble() * 20;
          particle.velocityY = 1 + _random.nextDouble() * 3;
        }
      }
    });
  }

  @override
  void dispose() {
    _blockController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ThemeConstants.woodLight,
              ThemeConstants.woodMedium,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Falling particles
            if (_showParticles)
              ...List.generate(_particles.length, (index) {
                final particle = _particles[index];
                return Positioned(
                  left: particle.x - particle.size / 2,
                  top: particle.y,
                  child: Container(
                    width: particle.size,
                    height: particle.size,
                    decoration: BoxDecoration(
                      color: particle.color,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                );
              }),

            // Center content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Falling block
                  AnimatedBuilder(
                    animation: _blockController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _blockFallAnimation.value),
                        child: Transform.scale(
                          scale: _blockBounceAnimation.value,
                          child: _buildTetrisBlock(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 60),

                  // Loading text
                  AnimatedOpacity(
                    opacity: _showText ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: Column(
                      children: [
                        const Text(
                          'SAND CRUSH',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Colors.black38,
                                offset: Offset(2, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Loading indicator
                        SizedBox(
                          width: 150,
                          child: LinearProgressIndicator(
                            backgroundColor: ThemeConstants.woodDark,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              _blockColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Loading...',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build a T-shaped tetris block
  Widget _buildTetrisBlock() {
    const cellSize = 20.0;
    const gap = 2.0;

    return SizedBox(
      width: cellSize * 3 + gap * 2,
      height: cellSize * 2 + gap,
      child: Stack(
        children: [
          // Top row - 3 cells
          for (int i = 0; i < 3; i++)
            Positioned(
              left: i * (cellSize + gap),
              top: 0,
              child: _buildCell(cellSize, i == 1),
            ),
          // Bottom center cell
          Positioned(
            left: cellSize + gap,
            top: cellSize + gap,
            child: _buildCell(cellSize, false),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(double size, bool isDark) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? _blockDarkColor : _blockColor,
        borderRadius: BorderRadius.circular(2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            offset: Offset(1, 1),
            blurRadius: 2,
          ),
        ],
      ),
    );
  }
}
