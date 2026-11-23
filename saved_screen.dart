import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FF),
      body: Stack(
        children: [
          const Positioned(
            top: -105,
            right: -100,
            child: _Glow(size: 270, color: Color(0x339B64F4)),
          ),
          const Positioned(
            bottom: 60,
            left: -155,
            child: _Glow(size: 280, color: Color(0x22526BFF)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 12, 26, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SavedHeader(
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 32),
                  const _SavedIntro(),
                  const SizedBox(height: 24),
                  Expanded(
                    child: user == null
                        ? const _SavedMessage(
                            icon: Icons.lock_outline_rounded,
                            message:
                                'Войдите в аккаунт, чтобы увидеть сохраненное',
                          )
                        : _SavedBooksList(userId: user.uid),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedBooksList extends StatelessWidget {
  const _SavedBooksList({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final savedBooks = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('savedBooks');

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: savedBooks.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _SavedMessage(
            icon: Icons.error_outline_rounded,
            message: 'Не удалось загрузить книги',
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF6D69EA)),
          );
        }

        final books = snapshot.data!.docs;

        if (books.isEmpty) {
          return const _SavedMessage(
            icon: Icons.bookmark_border_rounded,
            message: 'Пока нет сохраненных книг',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 12),
          itemCount: books.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final book = books[index].data();

            return _SavedBookCard(
              title: book['title'] as String? ?? 'Без названия',
              author: book['author'] as String? ?? 'Автор неизвестен',
            );
          },
        );
      },
    );
  }
}

class _SavedHeader extends StatelessWidget {
  const _SavedHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          tooltip: 'Назад',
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
              begin: Alignment.bottomRight,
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

class _SavedIntro extends StatelessWidget {
  const _SavedIntro();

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
                color: Color(0xFF6D69EA),
              ),
              SizedBox(width: 6),
              Text(
                'ВАША КОЛЛЕКЦИЯ',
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
          'Сохраненные\nкниги',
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
          'Все книги, которые вы хотите прочитать',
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

class _SavedBookCard extends StatelessWidget {
  const _SavedBookCard({required this.title, required this.author});

  final String title;
  final String author;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EAF5)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A252A50),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 58,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF526BFF), Color(0xFF9B64F4)],
                begin: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF252943),
                    fontSize: 15,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.blueGrey.shade400,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.bookmark_rounded,
            color: Color(0xFF7771E8),
            size: 21,
          ),
        ],
      ),
    );
  }
}

class _SavedMessage extends StatelessWidget {
  const _SavedMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFEDEEFF),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(icon, color: const Color(0xFF6D69EA), size: 30),
            ),
            const SizedBox(height: 17),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF525A7A),
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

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
