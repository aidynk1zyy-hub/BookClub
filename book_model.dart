class BookModel {
  final String title;
  final String author;
  final String? coverUrl;
  final String? description;
  final int? publishYear;

  BookModel({
    required this.title,
    required this.author,
    this.coverUrl,
    this.description,
    this.publishYear,
  });
}