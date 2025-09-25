import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/character_provider.dart';
import '../models/character.dart';
import '../widgets/pixpal_logo.dart';
import 'character_create_screen.dart';
import 'chat_room_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = const <Widget>[]; // Placeholder sections
  @override
  Widget build(BuildContext context) {
    final characters = ref.watch(characterProvider).characters;
    final selected = characters.isNotEmpty ? characters.first : null;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            PixPalLogoSmall(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🐾 PixPal - Your AI Virtual Friend! 🐾'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            const Text('PixPal'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const CharacterCreateScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Karakter Oluştur'),
      ),
      body: selected == null
          ? const _EmptyCharacterState()
          : ChatRoomScreen(character: selected),
    );
  }
}

class _EmptyCharacterState extends StatelessWidget {
  const _EmptyCharacterState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.pets, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Henüz bir karakter oluşturmadın.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'Yeni karakterini oluştur ve onunla hemen sohbete başla!',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}



