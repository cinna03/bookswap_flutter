import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/book_model.dart';
import 'auth_service.dart';

class BookService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  AuthService? _authService;

  List<BookModel> _allBooks = [];
  List<BookModel> get allBooks => _allBooks;

  List<BookModel> _myBooks = [];
  List<BookModel> get myBooks => _myBooks;

  void setAuth(AuthService authService) {
    _authService = authService;
    _setupListeners();
  }

  void _setupListeners() {
    // Listen to all books
    _firestore
        .collection('books')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _allBooks = snapshot.docs
          .map((doc) => BookModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      notifyListeners();
    });

    // Listen to user's books
    if (_authService?.currentUser != null) {
      _firestore
          .collection('books')
          .where('ownerId', isEqualTo: _authService!.currentUser!.uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((snapshot) {
        _myBooks = snapshot.docs
            .map((doc) => BookModel.fromMap({...doc.data(), 'id': doc.id}))
            .toList();
        notifyListeners();
      });
    }
  }

  Future<String?> createBook({
    required String title,
    required String author,
    required BookCondition condition,
    File? coverImage,
  }) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      String? imageUrl;
      if (coverImage != null) {
        imageUrl = await _uploadImage(coverImage);
      }

      final book = BookModel(
        id: '', // Will be set by Firestore
        title: title,
        author: author,
        condition: condition,
        coverImageUrl: imageUrl,
        ownerId: _authService!.currentUser!.uid,
        ownerEmail: _authService!.currentUser!.email,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('books').add(book.toMap());
      return null; // Success
    } catch (e) {
      return 'Error creating book: $e';
    }
  }

  Future<String?> updateBook({
    required String bookId,
    required String title,
    required String author,
    required BookCondition condition,
    File? coverImage,
  }) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      final bookDoc = await _firestore.collection('books').doc(bookId).get();
      if (!bookDoc.exists) {
        return 'Book not found';
      }

      final bookData = bookDoc.data()!;
      if (bookData['ownerId'] != _authService!.currentUser!.uid) {
        return 'You can only edit your own books';
      }

      String? imageUrl = bookData['coverImageUrl'];
      if (coverImage != null) {
        // Delete old image if exists
        if (imageUrl != null) {
          try {
            await _storage.refFromURL(imageUrl).delete();
          } catch (e) {
            debugPrint('Error deleting old image: $e');
          }
        }
        imageUrl = await _uploadImage(coverImage);
      }

      await _firestore.collection('books').doc(bookId).update({
        'title': title,
        'author': author,
        'condition': condition.name,
        'coverImageUrl': imageUrl,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      return null; // Success
    } catch (e) {
      return 'Error updating book: $e';
    }
  }

  Future<String?> deleteBook(String bookId) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      final bookDoc = await _firestore.collection('books').doc(bookId).get();
      if (!bookDoc.exists) {
        return 'Book not found';
      }

      final bookData = bookDoc.data()!;
      if (bookData['ownerId'] != _authService!.currentUser!.uid) {
        return 'You can only delete your own books';
      }

      // Delete cover image if exists
      if (bookData['coverImageUrl'] != null) {
        try {
          await _storage.refFromURL(bookData['coverImageUrl']).delete();
        } catch (e) {
          debugPrint('Error deleting image: $e');
        }
      }

      await _firestore.collection('books').doc(bookId).delete();
      return null; // Success
    } catch (e) {
      return 'Error deleting book: $e';
    }
  }

  Future<String> _uploadImage(File image) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final ref = _storage.ref().child('book_covers/$fileName');
    await ref.putFile(image);
    return await ref.getDownloadURL();
  }

  Future<void> updateBookSwapStatus(String bookId, SwapStatus status) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        'swapStatus': status.name,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error updating book swap status: $e');
    }
  }
}

