import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/fish_game_controller.dart';
import '../../../themes/theme.dart';

class FishGameView extends StatefulWidget {
  const FishGameView({super.key});

  @override
  _FishGameViewState createState() => _FishGameViewState();
}

class _FishGameViewState extends State<FishGameView>
    with TickerProviderStateMixin {
  final FishGameController controller = Get.find<FishGameController>();
  late AnimationController _animationController;
  late Animation<double> _fishMovement;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _fishMovement = Tween<double>(begin: 100, end: 300).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Fish Game Practice',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppTheme.textPrimary,
          ),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
        backgroundColor: AppTheme.color_appbar,
      ),
      body: Obx(() {
        if (controller.isGameOver.value) {
          return Stack(
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                    ),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'TRÒ CHƠI KẾT THÚC',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 244, 244, 244),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => controller.resetGame(),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text(
                        'Chơi lại',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0EA5E9), Color(0xFF075985), Color(0xFF0C4A6E)],
            ),
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                  height: (MediaQuery.of(context).size.height - 100) * controller.waterLevel.value,
                  width: double.infinity,
                  color: Colors.blue.withOpacity(0.5),
                ),
              ),

              Positioned(
                left: _fishMovement.value,
                top: MediaQuery.of(context).size.height * (1.0 - controller.waterLevel.value),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: controller.waterLevel.value > 0.1 ? 1.0 : 0.4,
                  child: Image.asset(
                    'assets/game/fish.png',
                    width: 120,
                    height: 120,
                    errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.tsunami, size: 80, color: Colors.orange),
                  ),
                ),
              ),

              Column(
                children: [
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        LinearProgressIndicator(
                          value: controller.waterLevel.value,
                          minHeight: 12,
                          backgroundColor: Colors.blue.shade100,
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    color: Colors.white.withOpacity(0.9),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                      child: Column(
                        children: [
                          Text(
                            'Chọn nghĩa đúng của từ:',
                            style: TextStyle(fontSize: 14, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            controller.currentWord,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0369A1),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildChoiceCard(controller.correctMeaning, () => controller.checkAnswer(true), const Color(0xFF10B981)),
                        const SizedBox(width: 16),
                        _buildChoiceCard(controller.randomFakeMeaning, () => controller.checkAnswer(false), const Color(0xFFF43F5E)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildChoiceCard(String text, VoidCallback onTap, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 100,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withOpacity(0.3), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}