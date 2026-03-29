import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project.dart';

const String _storageKey = 'ai_story_writer_projects';

class StoryProvider extends ChangeNotifier {
  List<Project> _projects = [];
  Project? _currentProject;

  List<Project> get projects => _projects;
  Project? get currentProject => _currentProject;

  StoryProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      if (saved != null) {
        final List<dynamic> list = jsonDecode(saved);
        _projects = list.map((j) => Project.fromJson(j)).toList();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load saved data: $e');
    }
  }

  Future<void> _saveProjects() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonEncode(_projects.map((p) => p.toJson()).toList());
      await prefs.setString(_storageKey, json);
    } catch (e) {
      debugPrint('Failed to save projects: $e');
    }
  }

  Project createProject({
    String title = 'Untitled Story',
    String genre = 'Fantasy',
    List<Character>? characters,
    String style = 'Professional',
    String tone = 'Dramatic',
    String length = 'Short Story',
  }) {
    final project = Project(
      title: title,
      genre: genre,
      characters: characters ?? [],
      style: style,
      tone: tone,
      length: length,
    );
    _projects.insert(0, project);
    _currentProject = project;
    notifyListeners();
    _saveProjects();
    return project;
  }

  void updateProject(
    String id, {
    String? title,
    String? genre,
    String? status,
  }) {
    final index = _projects.indexWhere((p) => p.id == id);
    if (index == -1) return;
    final p = _projects[index];
    if (title != null) p.title = title;
    if (genre != null) p.genre = genre;
    if (status != null) p.status = status;
    p.updatedAt = DateTime.now().toIso8601String();

    if (_currentProject?.id == id) {
      _currentProject = p;
    }
    notifyListeners();
    _saveProjects();
  }

  void deleteProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    if (_currentProject?.id == id) _currentProject = null;
    notifyListeners();
    _saveProjects();
  }

  Chapter addChapter(
    String projectId, {
    required int number,
    String? title,
    String content = '',
  }) {
    final chapter = Chapter(number: number, title: title, content: content);
    final index = _projects.indexWhere((p) => p.id == projectId);
    if (index != -1) {
      _projects[index].chapters.add(chapter);
      _projects[index].recalculateWordCount();
      _projects[index].updatedAt = DateTime.now().toIso8601String();
      if (_currentProject?.id == projectId) {
        _currentProject = _projects[index];
      }
      notifyListeners();
      _saveProjects();
    }
    return chapter;
  }

  void updateChapter(String projectId, String chapterId, String content) {
    final pIndex = _projects.indexWhere((p) => p.id == projectId);
    if (pIndex == -1) return;
    final chIndex =
        _projects[pIndex].chapters.indexWhere((c) => c.id == chapterId);
    if (chIndex == -1) return;

    _projects[pIndex].chapters[chIndex].content = content;
    _projects[pIndex].recalculateWordCount();
    _projects[pIndex].updatedAt = DateTime.now().toIso8601String();

    if (_currentProject?.id == projectId) {
      _currentProject = _projects[pIndex];
    }
    notifyListeners();
    _saveProjects();
  }

  Project? openProject(String id) {
    final project = _projects.where((p) => p.id == id).firstOrNull;
    if (project != null) {
      _currentProject = project;
      notifyListeners();
    }
    return project;
  }

  void setCurrentProject(Project? project) {
    _currentProject = project;
    notifyListeners();
  }
}
