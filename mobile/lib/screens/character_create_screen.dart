import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/character_provider.dart';
import '../theme/pixpal_theme.dart';

class CharacterCreateScreen extends ConsumerStatefulWidget {
  const CharacterCreateScreen({super.key});

  @override
  ConsumerState<CharacterCreateScreen> createState() => _CharacterCreateScreenState();
}

class _CharacterCreateScreenState extends ConsumerState<CharacterCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _personalityController = TextEditingController();
  final _appearanceController = TextEditingController();
  
  Map<String, dynamic> stats = {
    'hunger': 60,
    'sleep': 60,
    'cleanliness': 60,
  };
  double valence = 0.0;
  double arousal = 0.4;


  @override
  void dispose() {
    _nameController.dispose();
    _personalityController.dispose();
    _appearanceController.dispose();
    super.dispose();
  }

  Future<void> _createCharacter() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final payload = {
        'name': _nameController.text.trim(),
        'personality_description': _personalityController.text.trim(),
        'appearance_description': _appearanceController.text.trim(),
        'stats': stats,
        'money': 100,
        'mood': {'valence': valence, 'arousal': arousal},
      };

      final created = await ref.read(characterProvider.notifier).createCharacter(
            payload: payload,
          );

      if (created != null) {
        // Kick off avatar/sprite generation in background
        // and inform the user
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Karakter oluşturuldu! Avatar ve sprite oluşturuluyor...'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        // Fire-and-forget asset generation
        // (state will update when jobs complete)
        // ignore: unawaited_futures
        ref.read(characterProvider.notifier).generateCharacterAssets(created);

        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Karakter oluşturulamadı: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Karakter Oluştur'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Character Name
              const Text(
                'Karakter Adı',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Karakterinizin adını girin',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Lütfen karakter adı girin';
                  }
                  if (value.trim().length < 2) {
                    return 'Ad en az 2 karakter olmalı';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Personality Description
              const Text(
                'Kişilik',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Karakterinizin kişiliğini yazın:',
                style: TextStyle(color: PixPalTheme.textSecondary),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _personalityController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Örn: Sıcakkanlı, neşeli, yardımsever, oyunbaz...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.psychology),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Lütfen karakter kişiliğini yazın';
                  }
                  if (value.trim().length < 10) {
                    return 'Kişilik açıklaması en az 10 karakter olmalı';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Appearance Description
              const Text(
                'Dış Görünüş',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Karakterinizin dış görünüşünü yazın:',
                style: TextStyle(color: PixPalTheme.textSecondary),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _appearanceController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Örn: Kısa kahverengi saç, mavi gözler, gülümseyen yüz...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.face),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Lütfen dış görünüşü yazın';
                  }
                  if (value.trim().length < 10) {
                    return 'Dış görünüş açıklaması en az 10 karakter olmalı';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Create Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _createCharacter,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Karakter Oluştur',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
