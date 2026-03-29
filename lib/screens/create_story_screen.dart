import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../models/project.dart';
import '../providers/story_provider.dart';
import '../services/gemini_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/animated_icons.dart';
import '../widgets/fade_in_wrapper.dart';

const _styles = [
  'Professional',
  'Poetic',
  'Cinematic',
  'Dark',
  'Humorous',
  'Minimalist',
  'Descriptive',
  'Literary'
];
const _tones = [
  'Dramatic',
  'Suspenseful',
  'Emotional',
  'Inspirational',
  'Whimsical',
  'Gritty',
  'Romantic',
  'Mysterious'
];
const _lengths = ['Short Story', 'Chapter', 'Full Book Outline'];

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  static const String _draftKey = 'ai_story_writer_draft';

  int _step = 0;
  String _genre = '';
  final List<Character> _characters = [Character()];
  String _style = 'Professional';
  String _tone = 'Dramatic';
  String _length = 'Short Story';
  String _customPrompt = '';
  bool _generating = false;
  double _progress = 0;

  final _steps = ['Genre', 'Characters', 'Style & Tone', 'Generate'];

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final draftStr = prefs.getString(_draftKey);
      if (draftStr != null) {
        final data = jsonDecode(draftStr);
        if (mounted) {
          setState(() {
            _step = data['step'] ?? 0;
            _genre = data['genre'] ?? '';
            _style = data['style'] ?? 'Professional';
            _tone = data['tone'] ?? 'Dramatic';
            _length = data['length'] ?? 'Short Story';
            _customPrompt = data['customPrompt'] ?? '';

            if (data['characters'] != null) {
              final chars = (data['characters'] as List)
                  .map((c) => Character(
                        name: c['name'] ?? '',
                        personality: c['personality'] ?? '',
                        background: c['background'] ?? '',
                        strengths: c['strengths'] ?? '',
                        flaws: c['flaws'] ?? '',
                      ))
                  .toList();
              if (chars.isNotEmpty) {
                _characters.clear();
                _characters.addAll(chars);
              }
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Failed to load draft: $e');
    }
  }

  Future<void> _saveDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'step': _step,
        'genre': _genre,
        'style': _style,
        'tone': _tone,
        'length': _length,
        'customPrompt': _customPrompt,
        'characters': _characters
            .map((c) => {
                  'name': c.name,
                  'personality': c.personality,
                  'background': c.background,
                  'strengths': c.strengths,
                  'flaws': c.flaws,
                })
            .toList(),
      };
      await prefs.setString(_draftKey, jsonEncode(data));
    } catch (e) {
      debugPrint('Failed to save draft: $e');
    }
  }

  Future<void> _clearDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_draftKey);
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is String && args.isNotEmpty && _genre.isEmpty) {
      setState(() {
        _genre = args;
        _saveDraft();
      });
    } else if (args is Map<String, dynamic>) {
      // Handle jumpstart from landing page
      final prompt = args['prompt'] as String?;
      final autoStart = args['autoStart'] as bool? ?? false;

      if (prompt != null && prompt.isNotEmpty) {
        setState(() {
          _customPrompt = prompt;
          _step = 3; // Jump to generation step

          // Set some intelligent defaults for a quick prompt if none selected
          if (_genre.isEmpty) {
            _genre = 'Science Fiction'; // arbitrary default to pass validation
          }

          _saveDraft();
        });

        // Clear args so it doesn't trigger again on rebuild
        ModalRoute.of(context)?.settings.arguments == null;

        if (autoStart && !_generating) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _handleGenerate();
          });
        }
      }
    }
  }

  void _addCharacter() {
    setState(() => _characters.add(Character()));
    _saveDraft();
  }

  void _removeCharacter(int idx) {
    if (_characters.length > 1) {
      setState(() => _characters.removeAt(idx));
      _saveDraft();
    }
  }

  bool get _canProceed {
    if (_step == 0) return _genre.isNotEmpty;
    return true;
  }

  Future<void> _handleGenerate() async {
    final provider = context.read<StoryProvider>();
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _generating = true;
      _progress = 10;
    });

    try {
      setState(() => _progress = 30);

      final charMaps = _characters
          .where((c) => c.name.isNotEmpty)
          .map((c) => {
                'name': c.name,
                'personality': c.personality,
                'background': c.background,
              })
          .toList();

      final result = await GeminiService.generateStory(
        genre: _genre,
        characters: charMaps,
        style: _style,
        tone: _tone,
        length: _length,
        customPrompt: _customPrompt,
      );

      setState(() => _progress = 80);

      final project = provider.createProject(
        title: result.title,
        genre: _genre,
        characters: _characters.where((c) => c.name.isNotEmpty).toList(),
        style: _style,
        tone: _tone,
        length: _length,
      );

      provider.addChapter(project.id,
          number: 1, title: 'Chapter 1', content: result.content);

      setState(() => _progress = 100);

      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Story created with AI! ✨'),
            backgroundColor: AppColors.success,
          ),
        );
        _clearDraft(); // Story created, clear the draft
        Navigator.pushReplacementNamed(context, '/editor',
            arguments: project.id);
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
                'AI generation failed: ${e.toString().replaceFirst('Exception: ', '')}'),
            backgroundColor: AppColors.error,
          ),
        );
        setState(() {
          _generating = false;
          _progress = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/create'),
      appBar: AppBar(title: const Text('Create Story')),
      body: Column(
        children: [
          // Stepper indicator
          _buildStepIndicator(),
          // Content with animated step transitions
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween(
                  begin: const Offset(0.05, 0),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: KeyedSubtree(
                key: ValueKey(_step),
                child: _buildStepContent(),
              ),
            ),
          ),
          // Navigation
          if (!_generating) _buildNavigation(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: List.generate(_steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            // Connector line
            return Expanded(
              child: Container(
                height: 2,
                color: i ~/ 2 < _step
                    ? AppColors.accentPrimary
                    : AppColors.borderColor,
              ),
            );
          }
          final stepIdx = i ~/ 2;
          final isActive = stepIdx == _step;
          final isCompleted = stepIdx < _step;
          return GestureDetector(
            onTap: isCompleted
                ? () {
                    setState(() => _step = stepIdx);
                    _saveDraft();
                  }
                : null,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.accentPrimary
                        : isActive
                            ? AppColors.accentPrimary.withValues(alpha: 0.2)
                            : AppColors.bgTertiary,
                    shape: BoxShape.circle,
                    border: isActive
                        ? Border.all(color: AppColors.accentPrimary, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check,
                            size: 16, color: AppColors.bgPrimary)
                        : Text(
                            '${stepIdx + 1}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isActive
                                  ? AppColors.accentPrimary
                                  : AppColors.textMuted,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _steps[stepIdx],
                  style: TextStyle(
                    fontSize: 10,
                    color: isActive
                        ? AppColors.accentPrimary
                        : AppColors.textMuted,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _buildGenreStep();
      case 1:
        return _buildCharactersStep();
      case 2:
        return _buildStyleStep();
      case 3:
        return _buildGenerateStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildGenreStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              BounceIcon(icon: Icons.color_lens_outlined),
              SizedBox(width: 8),
              Text('Select Your Genre',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Choose the genre that best fits your story idea',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: genres.map((g) {
              final selected = _genre == g.name;
              return ScaleTap(
                onTap: () {
                  setState(() => _genre = g.name);
                  _saveDraft();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: selected
                        ? g.color.withValues(alpha: 0.2)
                        : g.color.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          selected ? g.color : g.color.withValues(alpha: 0.15),
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(g.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Text(
                        g.name,
                        style: TextStyle(
                          color: selected ? g.color : AppColors.textSecondary,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCharactersStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              BounceIcon(icon: Icons.group),
              SizedBox(width: 8),
              Text('Define Characters',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
              'Add characters for your story. Leave blank for AI originals.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
          const SizedBox(height: 16),
          ..._characters.asMap().entries.map((entry) {
            final idx = entry.key;
            final char = entry.value;
            return _characterCard(idx, char);
          }),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _addCharacter,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Character'),
          ),
        ],
      ),
    );
  }

  Widget _characterCard(int idx, Character char) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgGlass,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Character ${idx + 1}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              if (_characters.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.error, size: 20),
                  onPressed: () => _removeCharacter(idx),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(hintText: 'Name'),
            onChanged: (v) {
              setState(() => _characters[idx].name = v);
              _saveDraft();
            },
            controller: TextEditingController(text: char.name)
              ..selection = TextSelection.collapsed(offset: char.name.length),
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
                hintText: 'Personality (e.g., brave, witty)'),
            onChanged: (v) {
              setState(() => _characters[idx].personality = v);
              _saveDraft();
            },
            controller: TextEditingController(text: char.personality)
              ..selection =
                  TextSelection.collapsed(offset: char.personality.length),
          ),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(hintText: 'Background'),
            onChanged: (v) {
              setState(() => _characters[idx].background = v);
              _saveDraft();
            },
            controller: TextEditingController(text: char.background)
              ..selection =
                  TextSelection.collapsed(offset: char.background.length),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Strengths'),
                  onChanged: (v) {
                    setState(() => _characters[idx].strengths = v);
                    _saveDraft();
                  },
                  controller: TextEditingController(text: char.strengths)
                    ..selection =
                        TextSelection.collapsed(offset: char.strengths.length),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Flaws'),
                  onChanged: (v) {
                    setState(() => _characters[idx].flaws = v);
                    _saveDraft();
                  },
                  controller: TextEditingController(text: char.flaws)
                    ..selection =
                        TextSelection.collapsed(offset: char.flaws.length),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStyleStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              BounceIcon(icon: Icons.edit),
              SizedBox(width: 8),
              Text('Writing Style & Tone',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Customize how your story is written',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
          const SizedBox(height: 24),
          _sectionTitle('Writing Style'),
          const SizedBox(height: 10),
          _pillGrid(_styles, _style, (v) {
            setState(() => _style = v);
            _saveDraft();
          }),
          const SizedBox(height: 20),
          _sectionTitle('Tone'),
          const SizedBox(height: 10),
          _pillGrid(_tones, _tone, (v) {
            setState(() => _tone = v);
            _saveDraft();
          }),
          const SizedBox(height: 20),
          _sectionTitle('Story Length'),
          const SizedBox(height: 10),
          _pillGrid(_lengths, _length, (v) {
            setState(() => _length = v);
            _saveDraft();
          }),
          const SizedBox(height: 20),
          Row(
            children: [
              _sectionTitle('Additional Instructions'),
              const SizedBox(width: 6),
              Text('(Optional)',
                  style: TextStyle(
                      color: AppColors.textMuted.withValues(alpha: 0.6),
                      fontSize: 12)),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: TextEditingController(text: _customPrompt)
              ..selection =
                  TextSelection.collapsed(offset: _customPrompt.length),
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Add any specific plot ideas, settings, themes...',
            ),
            onChanged: (v) {
              _customPrompt = v;
              _saveDraft();
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(text,
        style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: AppColors.textPrimary));
  }

  Widget _pillGrid(
      List<String> options, String selected, ValueChanged<String> onSelect) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final isSelected = selected == opt;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelect(opt),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.accentPrimary.withValues(alpha: 0.15)
                    : AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.accentPrimary
                      : AppColors.borderColor,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Text(
                opt,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.accentPrimary
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGenerateStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SpinIcon(icon: Icons.auto_awesome),
              SizedBox(width: 8),
              Text('Generate Your Story',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Review your settings and generate',
              style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
          const SizedBox(height: 20),
          // Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.bgGlass,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderColor),
            ),
            child: Column(
              children: [
                _summaryRow('Genre', _genre),
                _summaryRow(
                    'Characters',
                    _characters
                            .where((c) => c.name.isNotEmpty)
                            .map((c) => c.name)
                            .join(', ')
                            .isEmpty
                        ? 'AI Generated'
                        : _characters
                            .where((c) => c.name.isNotEmpty)
                            .map((c) => c.name)
                            .join(', ')),
                _summaryRow('Style', _style),
                _summaryRow('Tone', _tone),
                _summaryRow('Length', _length),
                if (_customPrompt.isNotEmpty)
                  _summaryRow('Instructions', _customPrompt),
              ],
            ),
          ),
          const SizedBox(height: 28),
          if (_generating) ...[
            const SizedBox(height: 20),
            const PulseIcon(icon: Icons.auto_awesome, size: 40),
            const SizedBox(height: 16),
            const Text('Crafting Your Story...',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            const Text(
                'The AI is weaving characters, plots, and prose together',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: _progress / 100,
                backgroundColor: AppColors.bgTertiary,
                valueColor:
                    const AlwaysStoppedAnimation(AppColors.accentPrimary),
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 8),
            Text('${_progress.round()}%',
                style: const TextStyle(
                    color: AppColors.accentPrimary,
                    fontWeight: FontWeight.w600)),
          ] else
            SizedBox(
              width: double.infinity,
              child: ScaleTap(
                onTap: _handleGenerate,
                child: ElevatedButton.icon(
                  onPressed: _handleGenerate,
                  icon: const Icon(Icons.bolt, size: 20),
                  label: const Text('Generate Story'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                    fontSize: 13)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                    fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(top: BorderSide(color: AppColors.borderColor)),
      ),
      child: Row(
        children: [
          if (_step > 0)
            ScaleTap(
              onTap: () {
                setState(() => _step--);
                _saveDraft();
              },
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() => _step--);
                  _saveDraft();
                },
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Back'),
              ),
            ),
          const Spacer(),
          if (_step < 3)
            ScaleTap(
              onTap: _canProceed
                  ? () {
                      setState(() => _step++);
                      _saveDraft();
                    }
                  : null,
              child: ElevatedButton.icon(
                onPressed: _canProceed
                    ? () {
                        setState(() => _step++);
                        _saveDraft();
                      }
                    : null,
                icon: const Text('Next'),
                label: const Icon(Icons.arrow_forward, size: 18),
              ),
            ),
        ],
      ),
    );
  }
}
