import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/character_provider.dart';
import '../models/character.dart';
import '../theme/pixpal_theme.dart';

class CharacterCreateScreen extends ConsumerStatefulWidget {
  const CharacterCreateScreen({super.key});

  @override
  ConsumerState<CharacterCreateScreen> createState() => _CharacterCreateScreenState();
}

class _CharacterCreateScreenState extends ConsumerState<CharacterCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedPersona = 'friendly';
  String _selectedStyle = 'anime';

  final List<String> _personas = [
    'friendly',
    'playful',
    'caring',
    'energetic',
  ];

  final List<String> _styles = [
    'anime',
    'realistic',
    'cartoon',
    'pixel_art',
  ];

  final Map<String, String> _personaDescriptions = {
    'friendly': 'A warm, caring companion who loves to chat and support you',
    'playful': 'An energetic, fun-loving friend who loves games and adventures',
    'caring': 'A gentle, nurturing companion who always puts your wellbeing first',
    'energetic': 'A high-energy, enthusiastic friend who\'s always ready for action',
  };

  final Map<String, String> _styleDescriptions = {
    'anime': 'Japanese animation style with big eyes and expressive features',
    'realistic': 'Photorealistic style that looks like a real person',
    'cartoon': 'Western cartoon style with bold colors and simple shapes',
    'pixel_art': 'Retro pixel art style with blocky, pixelated graphics',
  };

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createCharacter() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final created = await ref.read(characterProvider.notifier).createCharacter(
            name: _nameController.text.trim(),
            persona: _selectedPersona,
            style: _selectedStyle,
          );

      if (created != null) {
        // Kick off avatar/sprite generation in background
        // and inform the user
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Character created! Generating avatar and sprite...'),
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
            content: Text('Failed to create character: $e'),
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
        title: const Text('Create Character'),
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
                'Character Name',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  hintText: 'Enter your character\'s name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a character name';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Persona Selection
              const Text(
                'Personality',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose your character\'s personality:',
                style: TextStyle(color: PixPalTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              ..._personas.map((persona) => _buildPersonaOption(persona)),
              const SizedBox(height: 24),

              // Style Selection
              const Text(
                'Art Style',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose the visual style for your character:',
                style: TextStyle(color: PixPalTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              ..._styles.map((style) => _buildStyleOption(style)),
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
                    'Create Character',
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

  Widget _buildPersonaOption(String persona) {
    final isSelected = _selectedPersona == persona;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Card(
        color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
        child: ListTile(
          title: Text(
            persona.toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Theme.of(context).primaryColor : null,
            ),
          ),
          subtitle: Text(_personaDescriptions[persona]!),
          leading: Radio<String>(
            value: persona,
            groupValue: _selectedPersona,
            onChanged: (value) {
              setState(() {
                _selectedPersona = value!;
              });
            },
          ),
          onTap: () {
            setState(() {
              _selectedPersona = persona;
            });
          },
        ),
      ),
    );
  }

  Widget _buildStyleOption(String style) {
    final isSelected = _selectedStyle == style;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Card(
        color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
        child: ListTile(
          title: Text(
            style.toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? Theme.of(context).primaryColor : null,
            ),
          ),
          subtitle: Text(_styleDescriptions[style]!),
          leading: Radio<String>(
            value: style,
            groupValue: _selectedStyle,
            onChanged: (value) {
              setState(() {
                _selectedStyle = value!;
              });
            },
          ),
          onTap: () {
            setState(() {
              _selectedStyle = style;
            });
          },
        ),
      ),
    );
  }
}
