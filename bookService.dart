import 'dart:convert';
import 'package:catalogbook/book_model.dart';
import 'package:http/http.dart' as http;

class BookService {
  Future<List<BookModel>> searchBooks(String query) async {
    final url = Uri.https(
      'openlibrary.org',
      '/search.json',
      {'q': query, 'limit': '20'},
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Не удалось загрузить книги: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final books = data['docs'] as List<dynamic>? ?? [];

    return books.map((item) {
      final book = item as Map<String, dynamic>;
      final authors = book['author_name'] as List<dynamic>?;

      final coverId = book['cover_i'];

      return BookModel(
        title: book['title'] as String? ?? 'Unknown title',
        author: authors?.join(', ') ?? 'Unknown author',
        coverUrl: coverId != null
            ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
            : null,
        publishYear: book['first_publish_year'] as int?,
      );
    }).toList();
  }
}