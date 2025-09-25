import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/pixpal_theme.dart';
import '../providers/pet_provider.dart';
import '../models/character.dart';
import '../models/pet_state.dart';

class KitchenScreen extends ConsumerStatefulWidget {
  final Character character;

  const KitchenScreen({
    super.key,
    required this.character,
  });

  @override
  ConsumerState<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends ConsumerState<KitchenScreen>
    with TickerProviderStateMixin {
  late AnimationController _petAnimationController;
  late AnimationController _eatingAnimationController;
  bool _isPetEating = false;
  bool _isPetWalking = false;

  @override
  void initState() {
    super.initState();
    _petAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _eatingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _petAnimationController.dispose();
    _eatingAnimationController.dispose();
    super.dispose();
  }

  void _feedPet(String foodType, int foodValue, int cost) async {
    final petAsync = ref.read(petProvider(widget.character.id));
    if (!petAsync.hasValue) return;
    
    final petState = petAsync.value!;
    
    if (petState.bars.money < cost) {
      _showNotEnoughMoneyDialog();
      return;
    }

    if (_isPetEating) return;

    setState(() {
      _isPetEating = true;
      _isPetWalking = true;
    });

    // Animate pet walking to fridge
    await _petAnimationController.forward();
    setState(() {
      _isPetWalking = false;
    });

    // Start eating animation
    _eatingAnimationController.forward();

    // Feed pet
    await ref.read(petProvider(widget.character.id).notifier).feedPet(foodValue);

    // Show eating dialog
    _showEatingDialog(foodType);

    // Reset animations
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isPetEating = false;
        });
        _eatingAnimationController.reset();
        _petAnimationController.reset();
      }
    });
  }

  void _showNotEnoughMoneyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("💰 Not Enough Money"),
        content: const Text("You need more coins to buy this food. Play games to earn money!"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigate to games
            },
            child: const Text("Play Games"),
          ),
        ],
      ),
    );
  }

  void _showEatingDialog(String foodType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("🍽️ Eating $foodType"),
        content: const Text("Your pet is eating and getting happier!"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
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
        title: Text("${widget.character.name}'s Kitchen"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: petAsync.when(
        data: (petState) => _buildKitchen(petState),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildKitchen(PetState petState) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            PixPalTheme.secondaryColor.withOpacity(0.3),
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
                  image: AssetImage('assets/backgrounds/kitchen.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Pet character
          Positioned(
            left: _isPetWalking 
                ? Tween<double>(begin: 50, end: 150).animate(_petAnimationController).value
                : _isPetEating ? 150 : 50,
            bottom: 100,
            child: _buildPetCharacter(petState),
          ),

          // Fridge (interactive)
          Positioned(
            right: 50,
            bottom: 80,
            child: GestureDetector(
              onTap: () => _showFoodMenu(),
              child: Container(
                width: 100,
                height: 120,
                decoration: BoxDecoration(
                  color: PixPalTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: PixPalTheme.textLight, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.kitchen, size: 32, color: PixPalTheme.textSecondary),
                      const Text(
                        "Fridge",
                        style: TextStyle(
                          color: PixPalTheme.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Food menu button
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () => _showFoodMenu(),
                icon: const Icon(Icons.restaurant),
                label: Text("Feed Pet (${petState.bars.hunger}%)"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: PixPalTheme.secondaryColor,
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
                    "Hunger: ${petState.bars.hunger}% | Money: ${petState.bars.money} coins",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: petState.bars.hunger / 100,
                    backgroundColor: PixPalTheme.textLight,
                    valueColor: AlwaysStoppedAnimation<Color>(PixPalTheme.secondaryColor),
                  ),
                  if (petState.bars.hunger < 30)
                    Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        "⚠️ Pet is hungry!",
                        style: TextStyle(color: PixPalTheme.errorColor, fontWeight: FontWeight.bold),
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
      animation: _eatingAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _isPetEating ? 1.1 : 1.0,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: PixPalTheme.secondaryColor.withOpacity(0.6),
              border: Border.all(
                color: petState.isHappy ? PixPalTheme.accentColor : 
                       petState.isSad ? PixPalTheme.errorColor : PixPalTheme.textSecondary,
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
              child: _isPetEating
                  ? AnimatedBuilder(
                      animation: _eatingAnimationController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _eatingAnimationController.value * 0.1,
                          child: const Text(
                            "🍽️",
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

  void _showFoodMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Choose Food",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _FoodItem(
              icon: "🍎",
              name: "Apple",
              hungerRestore: 15,
              cost: 5,
              onTap: () {
                Navigator.pop(context);
                _feedPet("Apple", 15, 5);
              },
            ),
            _FoodItem(
              icon: "🍕",
              name: "Pizza",
              hungerRestore: 40,
              cost: 15,
              onTap: () {
                Navigator.pop(context);
                _feedPet("Pizza", 40, 15);
              },
            ),
            _FoodItem(
              icon: "🍔",
              name: "Burger",
              hungerRestore: 35,
              cost: 12,
              onTap: () {
                Navigator.pop(context);
                _feedPet("Burger", 35, 12);
              },
            ),
            _FoodItem(
              icon: "🥗",
              name: "Salad",
              hungerRestore: 25,
              cost: 8,
              onTap: () {
                Navigator.pop(context);
                _feedPet("Salad", 25, 8);
              },
            ),
            _FoodItem(
              icon: "🍰",
              name: "Cake",
              hungerRestore: 30,
              cost: 20,
              onTap: () {
                Navigator.pop(context);
                _feedPet("Cake", 30, 20);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FoodItem extends StatelessWidget {
  final String icon;
  final String name;
  final int hungerRestore;
  final int cost;
  final VoidCallback onTap;

  const _FoodItem({
    required this.icon,
    required this.name,
    required this.hungerRestore,
    required this.cost,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(icon, style: const TextStyle(fontSize: 24)),
      title: Text(name),
      subtitle: Text("Restores $hungerRestore% hunger"),
      trailing: Text(
        "$cost coins",
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
