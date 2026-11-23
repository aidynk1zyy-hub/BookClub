import 'dart:convert';

import 'package:catalogbook/book_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SavedBooksService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  SavedBooksService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _savedBooksCollection() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Войдите в аккаунт, чтобы сохранять книги');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('savedBooks');
  }

  Future<void> saveBook(BookModel book) async {
    // Повторное сохранение книги обновит её запись, а не создаст дубликат.
    final documentId = base64Url
        .encode(utf8.encode('${book.title}|${book.author}'))
        .replaceAll('=', '');

    await _savedBooksCollection().doc(documentId).set({
      'title': book.title,
      'author': book.author,
      'coverUrl': book.coverUrl,
      'publishYear': book.publishYear,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeBook(BookModel book) async {
    final documentId = base64Url
        .encode(utf8.encode('${book.title}|${book.author}'))
        .replaceAll('=', '');

    await _savedBooksCollection().doc(documentId).delete();
  }

  Future<bool> isBookSaved(BookModel book) async {
    final documentId = base64Url
        .encode(utf8.encode('${book.title}|${book.author}'))
        .replaceAll('=', '');

    final document = await _savedBooksCollection().doc(documentId).get();
    return document.exists;
  }
}