import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/haptic_util.dart';
import '../../../services/audio_service.dart';
import '../../../services/tts_service.dart';
import '../../../services/progress_service.dart';

class MazeGame extends StatefulWidget {
  const MazeGame({Key? key}) : super(key: key);

  @override
  State<MazeGame> createState() => _MazeGameState();
}

class _MazeGameState extends State<MazeGame> {
  late ConfettiController _confetti;

  int _playerRow = 0;
  int _playerCol = 0;
  final int _targetRow = 4;
  final int _targetCol = 4;
  int _score = 0;
  bool _isSuccess = false;

  // 5x5 Maze: 0 = Path, 1 = Wall
  final List<List<int>> _grid = [
    [0, 0, 1, 0, 0],
    [1, 0, 0, 0, 1],
    [0, 0, 1, 0, 0],
    [0, 1, 0, 0, 1],
    [0, 0, 0, 1, 0],
  ];

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    TtsService.to.speak("Help the puppy find its bone in the maze!");
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _move(int dRow, int dCol) {
    if (_isSuccess) return;

    final newRow = _playerRow + dRow;
    final newCol = _playerCol + dCol;

    if (newRow >= 0 && newRow < 5 && newCol >= 0 && newCol < 5) {
      if (_grid[newRow][newCol] == 0) {
        HapticUtil.selection();
        AudioService.to.playButtonTap();

        setState(() {
          _playerRow = newRow;
          _playerCol = newCol;
        });

        if (_playerRow == _targetRow && _playerCol == _targetCol) {
          // Reached the bone!
          _score += 50;
          _isSuccess = true;
          HapticUtil.heavy();
          AudioService.to.playBadgeUnlock();
          _confetti.play();
          ProgressService.to.addStar();
          ProgressService.to.addXP(25);
          TtsService.to.speak("Yum! The puppy reached its bone!");
          _showWinDialog();
        }
      } else {
        HapticUtil.light();
      }
    }
  }

  void _showWinDialog() {
    ProgressService.to.recordGameScore('maze_game', _score);

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.bgMid,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("🐶🦴", style: TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                "Maze Runner! 🌟",
                style: AppTextStyles.displaySmall.copyWith(color: AppColors.gold, fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text("Score: $_score Points", style: const TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  setState(() {
                    _playerRow = 0;
                    _playerCol = 0;
                    _isSuccess = false;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text("Play Again 🔄", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Puppy Maze 🐶",
          style: AppTextStyles.displaySmall.copyWith(color: AppColors.purplePrimary, fontSize: 20),
        ),
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    "Guide the puppy to the golden bone:",
                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),

                  // 5x5 Maze Grid
                  Container(
                    width: 300,
                    height: 300,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.bgMid,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.lavender.withOpacity(0.4), width: 2),
                    ),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        crossAxisSpacing: 4,
                        mainAxisSpacing: 4,
                      ),
                      itemCount: 25,
                      itemBuilder: (context, index) {
                        final r = index ~/ 5;
                        final c = index % 5;
                        final isWall = _grid[r][c] == 1;
                        final isPlayer = _playerRow == r && _playerCol == c;
                        final isTarget = _targetRow == r && _targetCol == c;

                        return Container(
                          decoration: BoxDecoration(
                            color: isWall
                                ? AppColors.bgDark
                                : (isPlayer
                                    ? AppColors.buttonGreen.withOpacity(0.3)
                                    : (isTarget ? AppColors.gold.withOpacity(0.3) : Colors.white10)),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isWall ? Colors.transparent : Colors.white12,
                            ),
                          ),
                          child: Center(
                            child: isPlayer
                                ? const Text("🐶", style: TextStyle(fontSize: 26))
                                : (isTarget
                                    ? const Text("🦴", style: TextStyle(fontSize: 26))
                                    : (isWall ? const Text("🧱", style: TextStyle(fontSize: 18)) : null)),
                          ),
                        );
                      },
                    ),
                  ),
                  const Spacer(),

                  // Directional Arrow Pad
                  Column(
                    children: [
                      _buildArrowButton(Icons.arrow_upward_rounded, () => _move(-1, 0)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildArrowButton(Icons.arrow_back_rounded, () => _move(0, -1)),
                          const SizedBox(width: 48),
                          _buildArrowButton(Icons.arrow_forward_rounded, () => _move(0, 1)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildArrowButton(Icons.arrow_downward_rounded, () => _move(1, 0)),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            colors: const [AppColors.gold, AppColors.coral, AppColors.buttonGreen],
          ),
        ],
      ),
    );
  }

  Widget _buildArrowButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: AppColors.purplePrimary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.purplePrimary.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }
}
