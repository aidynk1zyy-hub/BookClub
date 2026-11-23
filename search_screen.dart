import 'package:flutter/material.dart';
import 'package:catalogbook/book_model.dart';
import 'package:catalogbook/bookService.dart';
import 'package:catalogbook/savedbook_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final BookService _bookService = BookService();
  final TextEditingController _searchController = TextEditingController();

  List<BookModel> _books = [];

  bool _isLoading = false;
  String? _error;

  Future<void> _searchBooks(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await _bookService.searchBooks(query.trim());

      setState(() {
        _books = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Не удалось загрузить книги';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FF),
      body: Stack(
        children: [
          const Positioned(
            top: -105,
            right: -100,
            child: _SearchGlow(size: 270, color: Color(0x339B64F4)),
          ),
          const Positioned(
            bottom: 40,
            left: -155,
            child: _SearchGlow(size: 280, color: Color(0x22526BFF)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 12, 26, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SearchHeader(onBack: () => Navigator.of(context).maybePop()),
                  const SizedBox(height: 30),
                  const _SearchIntro(),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _searchBooks,
                    decoration: InputDecoration(
                      hintText: 'Book title, author or genre',
                      hintStyle: const TextStyle(
                        color: Color(0xFFAAADC1),
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF858BA7),
                      ),
                      suffixIcon: Container(
                        margin: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF526BFF), Color(0xFF8B64EF)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          tooltip: 'Search',
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: () {
                            _searchBooks(_searchController.text);
                          },
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.9),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 17,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFE7E9F4)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFE7E9F4)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFF526BFF),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Explore genres',
                    style: TextStyle(
                      color: Color(0xFF363B5A),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _categoryChip('Fantasy'),
                      _categoryChip('Romance'),
                      _categoryChip('Psychology'),
                      _categoryChip('Science'),
                      _categoryChip('Mystery'),
                      _categoryChip('History'),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Search results',
                    style: TextStyle(
                      color: Color(0xFF171A36),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(child: _buildResults()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(String category) {
    return ActionChip(
      label: Text(
        category,
        style: const TextStyle(
          color: Color(0xFF6666C9),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: const Color(0xFFEDEEFF),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      onPressed: () {
        _searchController.text = category;
        _searchBooks(category);
      },
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Color(0xFF526BFF),
          ),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Text(
          _error!,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFE46D82),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    if (_books.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_rounded, size: 44, color: Color(0xFFAAAED0)),
            SizedBox(height: 10),
            Text(
              'Search for a book to discover something new',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF9297B0),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 8),
      itemCount: _books.length,

      itemBuilder: (context, index) {
        final book = _books[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE7E9F4)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: book.coverUrl != null
                  ? Image.network(
                      book.coverUrl!,
                      width: 55,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          width: 55,
                          height: 72,
                          child: Icon(
                            Icons.book_rounded,
                            color: Color(0xFF858BA7),
                          ),
                        );
                      },
                    )
                  : const SizedBox(
                      width: 55,
                      height: 72,
                      child: Icon(Icons.book_rounded, color: Color(0xFF858BA7)),
                    ),
            ),
            title: Text(
              book.title,
              style: const TextStyle(
                color: Color(0xFF171A36),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                book.author,
                style: const TextStyle(
                  color: Color(0xFF9297B0),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            trailing: IconButton(
          tooltip: 'Сохранить книгу',
          icon: const Icon(Icons.bookmark_border_rounded, color: Color(0xFF7067E8)),
          onPressed: () async {
            try {
              await SavedBooksService().saveBook(book);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Книга сохранена')),
              );
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
              );
            }
          },
        ),
            onTap: () {
              // Later: open Book Details Screen
            },
          ),
        );
      },
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          tooltip: 'Back',
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.8),
            foregroundColor: const Color(0xFF525A7A),
            side: const BorderSide(color: Color(0xFFE9EAF5)),
          ),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const Spacer(),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF526BFF), Color(0xFF9B64F4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.people_alt_rounded,
            color: Colors.white,
            size: 21,
          ),
        ),
        const SizedBox(width: 9),
        const Text(
          'Catalog books',
          style: TextStyle(
            color: Color(0xFF171A36),
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
      ],
    );
  }
}

class _SearchIntro extends StatelessWidget {
  const _SearchIntro();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEDEEFF),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 14,
                color: Color(0xFF6666C9),
              ),
              SizedBox(width: 6),
              Text(
                'Find your next book',
                style: TextStyle(
                  color: Color(0xFF6666C9),
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        const Text(
          'Search Books',
          style: TextStyle(
            color: Color(0xFF171A36),
            fontSize: 34,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.3,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Find a book by title, author or genre',
          style: TextStyle(
            color: Colors.blueGrey.shade500,
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SearchGlow extends StatelessWidget {
  const _SearchGlow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

