import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReadingScreen extends StatefulWidget {
  final String bookId;
  final String bookTitle;
  final List<String> pages;

  const ReadingScreen({
    super.key,
    required this.bookId,
    required this.bookTitle,
    required this.pages,
  });

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int _currentPage = 0;
  bool _isLoading = true;

  // Получаем текущего пользователя
  User? get user => _auth.currentUser;

  // Загружаем прогресс чтения
  Future<void> loadProgress() async {
    final currentUser = user;

    if (currentUser == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final doc = await _firestore
        .collection('users')
        .doc(currentUser.uid)
        .collection('readingProgress')
        .doc(widget.bookId)
        .get();

    if (doc.exists) {
      final savedPage = doc.data()?['currentPage'] ?? 0;

      if (mounted) {
        setState(() {
          _currentPage = savedPage.clamp(
            0,
            widget.pages.isEmpty ? 0 : widget.pages.length - 1,
          );
        });
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Сохраняем прогресс
  Future<void> saveProgress() async {
    final currentUser = user;

    if (currentUser == null) return;

    await _firestore
        .collection('users')
        .doc(currentUser.uid)
        .collection('readingProgress')
        .doc(widget.bookId)
        .set({
      'bookId': widget.bookId,
      'bookTitle': widget.bookTitle,
      'currentPage': _currentPage,
      'totalPages': widget.pages.length,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Переход на следующую страницу
  Future<void> nextPage() async {
    if (_currentPage < widget.pages.length - 1) {
      setState(() {
        _currentPage++;
      });

      await saveProgress();
    }
  }

  // Переход на предыдущую страницу
  Future<void> previousPage() async {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });

      await saveProgress();
    }
  }

  // Получаем текущий текст страницы
  String get currentText {
    if (widget.pages.isEmpty) return '';

    return widget.pages[_currentPage];
  }

  // Проверяем, последняя ли это страница
  bool get isLastPage {
    return _currentPage == widget.pages.length - 1;
  }

  // Проверяем, первая ли это страница
  bool get isFirstPage {
    return _currentPage == 0;
  }

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: Center(
        child: Text(
          widget.pages.isEmpty
              ? 'No book content'
              : 'Page ${_currentPage + 1} of ${widget.pages.length}',
        ),
      ),
    );
  }
}