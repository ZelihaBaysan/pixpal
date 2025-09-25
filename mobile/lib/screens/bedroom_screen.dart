import 'package:flutter/material.dart';
import '../theme/pixpal_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/pet_provider.dart';
import '../models/character.dart';
import '../models/pet_state.dart';

class BedroomScreen extends ConsumerStatefulWidget {
  final Character character;

  const BedroomScreen({
    super.key,
    required this.character,
  });

  @override
  ConsumerState<BedroomScreen> createState() => _BedroomScreenState();
}

class _BedroomScreenState extends ConsumerState<BedroomScreen>
    with TickerProviderStateMixin {
  late AnimationController _petAnimationController;
  late AnimationController _sleepAnimationController;
  bool _isPetSleeping = false;
  bool _isPetWalking = false;

  @override
  void initState() {
    super.initState();
    _petAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _sleepAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _petAnimationController.dispose();
    _sleepAnimationController.dispose();
    super.dispose();
  }

  void _startSleeping() async {
    if (_isPetSleeping) return;

    setState(() {
      _isPetSleeping = true;
      _isPetWalking = true;
    });

    // Animate pet walking to bed
    await _petAnimationController.forward();
    setState(() {
      _isPetWalking = false;
    });

    // Start sleep animation
    _sleepAnimationController.repeat();

    // Put pet to sleep
    await ref.read(petProvider(widget.character.id).notifier).putToSleep();

    // Show sleep dialog
    _showSleepDialog();
  }

  void _wakeUp() {
    setState(() {
      _isPetSleeping = false;
    });
    _sleepAnimationController.stop();
    _petAnimationController.reset();

    // Navigate back to chat
    Navigator.pop(context);
  }

  void _showSleepDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("😴 Pet is Sleeping"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Your pet is now sleeping and restoring energy!"),
            const SizedBox(height: 16),
            Consumer(
              builder: (context, ref, child) {
                final petAsync = ref.watch(petProvider(widget.character.id));
                return petAsync.when(
                  data: (petState) => Column(
                    children: [
                      Text("Sleep: ${petState.bars.sleep}%"),
                      LinearProgressIndicator(
                        value: petState.bars.sleep / 100,
                        backgroundColor: PixPalTheme.textLight,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            PixPalTheme.warningColor),
                      ),
                    ],
                  ),
                  loading: () => const CircularProgressIndicator(),
                  error: (_, __) => const Text("Error loading sleep status"),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _wakeUp,
            child: const Text("Wake Up"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final petAsync = ref.watch(petProvider(widget.character.id));

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.character.name}'s Bedroom"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: petAsync.when(
        data: (petState) => _buildBedroom(petState),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildBedroom(PetState petState) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            PixPalTheme.warningColor.withOpacity(0.2),
            PixPalTheme.accentColor.withOpacity(0.2),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Room background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/backgrounds/bedroom.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Pet character
          Positioned(
            left: _isPetWalking
                ? Tween<double>(begin: 50, end: 150)
                    .animate(_petAnimationController)
                    .value
                : _isPetSleeping
                    ? 150
                    : 50,
            bottom: 100,
            child: _buildPetCharacter(petState),
          ),

          // Bed (interactive)
          Positioned(
            right: 50,
            bottom: 80,
            child: GestureDetector(
              onTap: _startSleeping,
              child: Container(
                width: 120,
                height: 80,
                decoration: BoxDecoration(
                  color: PixPalTheme.secondaryColor.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: PixPalTheme.secondaryColor, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bed,
                          size: 32, color: PixPalTheme.secondaryColor),
                      Text(
                        "Bed",
                        style: TextStyle(
                          color: PixPalTheme.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Sleep button
          if (!_isPetSleeping)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: petState.bars.sleep >= 90 ? null : _startSleeping,
                  icon: const Icon(Icons.bedtime),
                  label: Text(petState.bars.sleep >= 90
                      ? "Well Rested!"
                      : "Sleep (${petState.bars.sleep}%)"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PixPalTheme.warningColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),

          // Pet status overlay
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    "Sleep Status: ${petState.bars.sleep}%",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: petState.bars.sleep / 100,
                    backgroundColor: PixPalTheme.textLight,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        PixPalTheme.warningColor),
                  ),
                  if (petState.bars.sleep < 30)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        "⚠️ Pet is very tired!",
                        style: TextStyle(
                            color: PixPalTheme.errorColor,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPetCharacter(PetState petState) {
    return AnimatedBuilder(
      animation: _sleepAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _isPetSleeping ? 0.8 : 1.0,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: PixPalTheme.warningColor.withOpacity(0.6),
              border: Border.all(
                color: petState.isHappy
                    ? PixPalTheme.accentColor
                    : petState.isSad
                        ? PixPalTheme.errorColor
                        : PixPalTheme.textSecondary,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: _isPetSleeping
                  ? AnimatedBuilder(
                      animation: _sleepAnimationController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _sleepAnimationController.value * 0.1,
                          child: const Text(
                            "😴",
                            style: TextStyle(fontSize: 24),
                          ),
                        );
                      },
                    )
                  : Text(
                      petState.moodEmoji,
                      style: const TextStyle(fontSize: 24),
                    ),
            ),
          ),
        );
      },
    );
  }
}
