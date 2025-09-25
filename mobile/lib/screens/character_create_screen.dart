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
  String? _selectedPersona;
  String? _selectedStyle;
  Map<String, dynamic> appearance = {
    'hair': 'short',
    'eyes': 'brown',
    'skinTone': 'light',
    'clothing': 'casual hoodie',
    'accessories': <String>[],
  };

  // Simple personality and stats inputs used in payload
  Map<String, dynamic> personality = {
    'friendly': 0.6,
    'playful': 0.5,
    'caring': 0.5,
    'energetic': 0.5,
  };
  Map<String, dynamic> stats = {
    'hp': 100,
    'energy': 100,
  };
  double valence = 0.0;
  double arousal = 0.4;

  final Map<String, String> _personaDescriptions = const {
    'friendly': 'Sıcakkanlı ve pozitif',
    'playful': 'Neşeli ve oyunbaz',
    'caring': 'Duyarlı ve yardımsever',
    'energetic': 'Dinamik ve hareketli',
  };
  final Map<String, String> _styleDescriptions = const {
    'casual': 'Günlük ve rahat',
    'sporty': 'Spor ve aktif',
    'elegant': 'Şık ve zarif',
    'street': 'Sokak modası',
  };

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _createCharacter() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final payload = {
        'name': _nameController.text.trim(),
        'appearance': appearance,
        'personality': {
          ...personality,
          if (_selectedPersona != null) 'primary': _selectedPersona,
        },
        'style': _selectedStyle,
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
              _buildPersonalitySliders(),
              const SizedBox(height: 24),

              _buildAppearanceEditor(),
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
          subtitle: Text(_personaDescriptions[persona] ?? ''),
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
          subtitle: Text(_styleDescriptions[style] ?? ''),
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

  Widget _buildPersonalitySliders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPersonaOption('friendly'),
        _buildPersonaOption('playful'),
        _buildPersonaOption('caring'),
        _buildPersonaOption('energetic'),
        const SizedBox(height: 16),
        _buildStyleOption('casual'),
        _buildStyleOption('sporty'),
        _buildStyleOption('elegant'),
        _buildStyleOption('street'),
      ],
    );
  }

  Widget _buildAppearanceEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Appearance'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: const Text('Glasses'),
              selected: (appearance['accessories'] as List).contains('glasses'),
              onSelected: (value) {
                setState(() {
                  final list = List<String>.from(appearance['accessories'] as List);
                  if (value) {
                    list.add('glasses');
                  } else {
                    list.remove('glasses');
                  }
                  appearance['accessories'] = list;
                });
              },
            ),
          ],
        ),
      ],
    );
  }
}
