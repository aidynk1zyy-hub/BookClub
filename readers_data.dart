import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReadersData {
  ReadersData._();

  static final instance = ReadersData._();

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;


  User get _user {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('you need to sign in to your account to do this.');
    }
    return user;
  }

  CollectionReference<Map<String, dynamic>> get _posts => 
      _firestore.collection('posts');

  Future<void> saveCurrentProfile({String? nameOverride}) async {
    final user = _user;
    final name = nameOverride?.trim().isNotEmpty == true
        ? nameOverride!.trim()
        : user.displayName?.trim().isNotEmpty == true
        ? user.displayName!.trim()
        : user.email?.split('@').first ?? 'Reader';
    final timestamp = FieldValue.serverTimestamp();
    final batch = _firestore.batch()
    ..set(_firestore.collection('users').doc(user.uid), {
      'uid': user.uid,
      'name': name,
      'email': user.email,
      'updatedAt': timestamp,
    }, SetOptions(merge: true));
    await batch.commit();
    }

    Stream<QuerySnapshot<Map<String, dynamic>>> watchPosts() => 
        _posts.orderBy('createdAt', descending: true).limit(50).snapshots();

    Stream<QuerySnapshot<Map<String, dynamic>>> watchReaders() => _firestore
        .collection('publicProfiles')
        .orderBy('name')
        .limit(60)
        .snapshots();


    Stream<QuerySnapshot<Map<String, dynamic>>> watchChats() => _firestore
        .collection('chats')
        .where('participants', arrayContains: _user.uid)
        .snapshots();


        
    Stream<QuerySnapshot<Map<String, dynamic>>> watchMessages(String chatId) => 
        _firestore
            .collection('chats')
            .doc(chatId)
            .collection('messages')
            .orderBy('createdAt')
            .snapshots();

    
    Stream<QuerySnapshot<Map<String, dynamic>>> watchStories() => _firestore
        .collection('stories')
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots();

    Stream<QuerySnapshot<Map<String, dynamic>>> watchNotifications() => _firestore
        .collection('users')
        .doc(_user.uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();

    
    Stream<QuerySnapshot<Map<String, dynamic>>> watchComments(String postId) => 
        _posts
            .doc(postId)
            .collection('comments')
            .orderBy('createdAt')
            .snapshots();


    
    Stream<DocumentSnapshot<Map<String, dynamic>>> watchLikes(String postId) => 
        _posts.doc(postId).collection('likes').doc(_user.uid).snapshots();

    
    Stream<DocumentSnapshot<Map<String, dynamic>>> watchSavedPost(
      String postId,
    ) => _firestore
        .collection('users')
        .doc(_user.uid)
        .collection('savedPosts')
        .doc(postId)
        .snapshots();



  Future<void> toggleLike(String postId, bool currentlyLiked) async {
    final userId = _user.uid;
    final reference = _posts.doc(postId).collection('likes').doc(userId);
    if (currentlyLiked) {
      await reference.delete();
    } else {
      await reference.set({
        'uid': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }


  Future<void> addComment(String postId, String text) async {
    final body = text.trim();
    if (body.isEmpty) throw ArgumentError('Write a comment');
    final user = _user;
    await _posts.doc(postId).collection('comments').add({
      'authorId': user.uid,
      'authorName': user.displayName ?? user.email ?? 'Reader',
      'body': body,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> createStory(String text) async {
    final body = text.trim();
    if (body.isEmpty) throw ArgumentError('Write a story.');
    final user = _user;
    await _firestore.collection('stories').add({
      'authorId': user.uid,
      'authorName': user.displayName ?? user.email ?? 'Reader',
      'body': body,
      'createdAt': FieldValue.serverTimestamp(),
      });
  }



  Future<String> createOrFindChat(String otherUserId, String otherName) async {
    final user = _user;
    if (otherUserId == user.uid) {
      throw ArgumentError('You can not start a conversation with yourself');
    }
    final chats = _firestore
        .collection('chats')
        .where('readers', arrayContains: user.uid);
    final existing = await chats.get();
    for (final chat in existing.docs) {
      final readers = List<String>.from(
        chat.data()['readers'] as List,
      );
      if (readers.contains(otherUserId)) return chat.id;
    }

    final reference = _firestore.collection('chats').doc();
    await reference.set({
      'readers': [user.uid, otherUserId],
      'readersNames': {
        user.uid: user.displayName ?? user.email ?? 'Reader',
        otherUserId: otherName,
      },
      'lastMessage': '',
      'updateAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  Future<void> sendMessage(String chatId, String text) async {
    final body = text.trim();
    if (body.isEmpty) throw ArgumentError('Write a message');
    final user = _user;
    final chat = _firestore.collection('chats').doc(chatId);
    final message = chat.collection('message').doc();
    final timestamp = FieldValue.serverTimestamp();
    final batch = _firestore.batch()
      ..set(message, {
        'authorId': user.uid,
        'authorName': user.displayName ?? user.email ?? 'Reader',
        'body': body,
        'createdAt': timestamp,
      })
      ..update(chat, {'lastMessage': body, 'updateAt': timestamp});
      await batch.commit();
  }
}