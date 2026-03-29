import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/story_provider.dart';
import '../services/export_service.dart' as export_svc;
import '../services/gemini_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/animated_icons.dart';
import '../widgets/fade_in_wrapper.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  int _activeChapter = 0;
  final _textController = TextEditingController();
  bool _processing = false;
  String _processingAction = '';
  String _continueDirection = '';
  Timer? _saveTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && args.isNotEmpty) {
      final provider = context.read<StoryProvider>();
      provider.openProject(args);
    }
    _loadChapterContent();
  }

  void _loadChapterContent() {
    final project = context.read<StoryProvider>().currentProject;
    if (project != null &&
        project.chapters.isNotEmpty &&
        _activeChapter < project.chapters.length) {
      final content = project.chapters[_activeChapter].content;
      if (_textController.text != content) {
        _textController.text = content;
      }
    }
  }

  void _onContentChanged(String content) {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 1), () {
      final provider = context.read<StoryProvider>();
      final project = provider.currentProject;
      if (project != null &&
          project.chapters.isNotEmpty &&
          _activeChapter < project.chapters.length) {
        provider.updateChapter(
            project.id, project.chapters[_activeChapter].id, content);
      }
    });
  }

  Future<void> _handleContinue() async {
    final provider = context.read<StoryProvider>();
    final project = provider.currentProject;
    if (project == null) return;

    setState(() {
      _processing = true;
      _processingAction = 'continue';
    });

    try {
      final newContent = await GeminiService.continueStory(
        existingContent: _textController.text,
        genre: project.genre,
        style: project.style,
        tone: project.tone,
        direction: _continueDirection,
      );

      // Add as new chapter
      final nextNum = project.chapters.length + 1;
      provider.addChapter(project.id,
          number: nextNum, title: 'Chapter $nextNum', content: newContent);

      setState(() {
        _activeChapter = project.chapters.length - 1;
        _processing = false;
        _processingAction = '';
      });
      _loadChapterContent();

      if (mounted) {
        _showSuccess('New chapter generated! ✨');
      }
    } catch (e) {
      setState(() {
        _processing = false;
        _processingAction = '';
      });
      if (mounted) {
        _showError('AI error: ${e.toString().replaceFirst('Exception: ', '')}');
      }
    }
  }

  Future<void> _handleAiAction(String action) async {
    final text = _textController.text;
    final selection = _textController.selection;
    
    bool hasSelection = selection.isValid && !selection.isCollapsed;
    String targetText = hasSelection ? selection.textInside(text).trim() : text.trim();

    if (targetText.isEmpty) {
      _showError('Write or select some content first before using AI tools.');
      return;
    }

    setState(() {
      _processing = true;
      _processingAction = action;
    });

    try {
      final enhanced = await GeminiService.enhanceText(
        text: targetText,
        action: action,
      );

      String newContent;
      if (hasSelection) {
        newContent = selection.textBefore(text) + enhanced + selection.textAfter(text);
      } else {
        newContent = enhanced;
      }

      _textController.value = TextEditingValue(
        text: newContent,
        selection: hasSelection 
            ? TextSelection.collapsed(offset: selection.start + enhanced.length)
            : TextSelection.collapsed(offset: newContent.length),
      );
      
      _onContentChanged(newContent);

      setState(() {
        _processing = false;
        _processingAction = '';
      });

      if (mounted) {
        Navigator.pop(context); // Close the AI drawer
        _showSuccess(hasSelection ? 'Selection ${action}d successfully! ✨' : 'Text ${action}d successfully! ✨');
      }
    } catch (e) {
      setState(() {
        _processing = false;
        _processingAction = '';
      });
      if (mounted) {
        _showError('AI error: ${e.toString().replaceFirst('Exception: ', '')}');
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.success),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _saveTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, provider, _) {
        final project = provider.currentProject;
        if (project == null) {
          return _buildEmptyState(context);
        }
        return _buildEditor(context, project, provider);
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/editor'),
      appBar: AppBar(title: const Text('Story Editor')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: FadeSlideIn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.description_outlined,
                    size: 64, color: AppColors.textMuted),
                const SizedBox(height: 16),
                const Text('No Story Selected',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                const Text(
                    'Create a new story or open one from your dashboard.',
                    style: TextStyle(color: AppColors.textMuted),
                    textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ScaleTap(
                  onTap: () => Navigator.pushNamed(context, '/create'),
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/create'),
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Create Story'),
                  ),
                ),
                const SizedBox(height: 10),
                ScaleTap(
                  onTap: () => Navigator.pushNamed(context, '/dashboard'),
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/dashboard'),
                    icon: const Icon(Icons.book_outlined, size: 18),
                    label: const Text('My Stories'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEditor(
      BuildContext context, dynamic project, StoryProvider provider) {
    final wordCount = _textController.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    final readTime = (wordCount / 200).ceil().clamp(1, 9999);

    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/editor'),
      endDrawer: _buildAiToolsDrawer(provider),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(project.title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            Text('${project.genre} · $wordCount words · ~$readTime min',
                style:
                    const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.download),
            tooltip: 'Export',
            onSelected: (format) async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                if (format == 'txt') {
                  await export_svc.exportTXT(project);
                }
                if (format == 'pdf') {
                  await export_svc.exportPDF(project);
                }
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Exported as ${format.toUpperCase()}!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  messenger.showSnackBar(
                    const SnackBar(
                        content: Text('Export failed'),
                        backgroundColor: AppColors.error),
                  );
                }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'txt', child: Text('📄 TXT')),
              const PopupMenuItem(value: 'pdf', child: Text('📕 PDF')),
            ],
          ),
          Builder(
            builder: (ctx) => IconButton(
              icon: const SpinIcon(icon: Icons.auto_awesome, size: 24),
              tooltip: 'AI Tools',
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Chapter tabs
          _buildChapterBar(project, provider),
          // Editor
          Expanded(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _textController,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    onChanged: _onContentChanged,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      height: 1.8,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Start writing your story here...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      fillColor: Colors.transparent,
                      filled: true,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: _processing ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: IgnorePointer(
                    ignoring: !_processing,
                    child: Container(
                      color: AppColors.bgPrimary.withValues(alpha: 0.8),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PulseIcon(
                                icon: Icons.auto_awesome,
                                size: 40,
                                color: AppColors.accentPrimary),
                            const SizedBox(height: 16),
                            Text(
                              _processingAction == 'continue'
                                  ? 'AI is writing your next chapter...'
                                  : 'AI is enhancing your text...',
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'This may take a moment',
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChapterBar(dynamic project, StoryProvider provider) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(bottom: BorderSide(color: AppColors.borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: project.chapters.length,
              itemBuilder: (ctx, i) {
                final isActive = i == _activeChapter;
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        setState(() => _activeChapter = i);
                        _loadChapterContent();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: isActive
                                  ? AppColors.accentPrimary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Text(
                          project.chapters[i].title,
                          style: TextStyle(
                            color: isActive
                                ? AppColors.accentPrimary
                                : AppColors.textMuted,
                            fontWeight:
                                isActive ? FontWeight.w600 : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Continue section
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: TextField(
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Direction for next chapter...',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: AppColors.borderColor),
                        ),
                      ),
                      onChanged: (v) => _continueDirection = v,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 36,
                  child: ScaleTap(
                    onTap: _processing ? null : _handleContinue,
                    child: ElevatedButton.icon(
                      onPressed: _processing ? null : _handleContinue,
                      icon: Icon(
                        _processing && _processingAction == 'continue'
                            ? Icons.hourglass_top
                            : Icons.add,
                        size: 16,
                      ),
                      label: Text(
                        _processing && _processingAction == 'continue'
                            ? 'Writing...'
                            : 'Continue',
                        style: const TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiToolsDrawer(StoryProvider provider) {
    final tools = [
      _AiTool('improve', Icons.auto_fix_high, 'Improve Writing',
          'Enhance prose quality, flow, and phrasing'),
      _AiTool('expand', Icons.open_in_full, 'Expand Text',
          'Add vivid descriptions and deeper details'),
      _AiTool('shorten', Icons.compress, 'Condense',
          'Tighten prose and remove redundancy'),
      _AiTool('dialogue', Icons.chat_bubble_outline, 'Enhance Dialogue',
          'Make conversations more natural'),
      _AiTool('describe', Icons.landscape, 'Add Descriptions',
          'Enrich settings and scene details'),
    ];

    return Drawer(
      backgroundColor: AppColors.bgSecondary,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  PulseIcon(
                      icon: Icons.auto_awesome,
                      size: 20,
                      color: AppColors.accentPrimary),
                  SizedBox(width: 8),
                  Text('AI Writing Tools',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Select a tool to enhance your current chapter',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 20),
              ...tools.map((tool) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ScaleTap(
                      onTap:
                          _processing ? null : () => _handleAiAction(tool.id),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _processingAction == tool.id
                              ? AppColors.accentPrimary.withValues(alpha: 0.1)
                              : AppColors.bgGlass,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _processingAction == tool.id
                                ? AppColors.accentPrimary.withValues(alpha: 0.3)
                                : AppColors.borderColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.accentPrimary
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(tool.icon,
                                  color: AppColors.accentPrimary, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tool.label,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                          fontSize: 14)),
                                  Text(tool.description,
                                      style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 11)),
                                ],
                              ),
                            ),
                            if (_processing && _processingAction == tool.id)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.accentPrimary),
                              )
                            else
                              const Icon(Icons.arrow_forward_ios,
                                  size: 14, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                  )),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: AppColors.glassDecoration(borderRadius: 10),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 16, color: AppColors.textMuted),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AI tools work on the current chapter text. Write some content first.',
                        style:
                            TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiTool {
  final String id;
  final IconData icon;
  final String label;
  final String description;
  const _AiTool(this.id, this.icon, this.label, this.description);
}
