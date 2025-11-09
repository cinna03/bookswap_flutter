import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/swap_model.dart';
import '../models/book_model.dart';
import 'auth_service.dart';
import 'book_service.dart';

class SwapService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  AuthService? _authService;
  BookService? _bookService;

  List<SwapModel> _myOffers = [];
  List<SwapModel> get myOffers => _myOffers;

  List<SwapModel> _receivedOffers = [];
  List<SwapModel> get receivedOffers => _receivedOffers;

  void setAuth(AuthService authService) {
    _authService = authService;
    _setupListeners();
  }

  void setBookService(BookService bookService) {
    _bookService = bookService;
  }

  void _setupListeners() {
    if (_authService?.currentUser == null) return;

    final userId = _authService!.currentUser!.uid;

    // Listen to offers I made
    _firestore
        .collection('swaps')
        .where('requesterId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _myOffers = snapshot.docs
          .map((doc) => SwapModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      notifyListeners();
    });

    // Listen to offers I received
    _firestore
        .collection('swaps')
        .where('ownerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _receivedOffers = snapshot.docs
          .map((doc) => SwapModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
      notifyListeners();
    });
  }

  Future<String?> createSwapOffer(String bookId) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      // Get book details
      final bookDoc = await _firestore.collection('books').doc(bookId).get();
      if (!bookDoc.exists) {
        return 'Book not found';
      }

      final bookData = bookDoc.data()!;
      final ownerId = bookData['ownerId'] as String;

      if (ownerId == _authService!.currentUser!.uid) {
        return 'You cannot swap your own book';
      }

      // Check if book is available
      if (bookData['swapStatus'] != SwapStatus.available.name) {
        return 'This book is not available for swap';
      }

      // Check if swap already exists
      final existingSwap = await _firestore
          .collection('swaps')
          .where('bookId', isEqualTo: bookId)
          .where('requesterId', isEqualTo: _authService!.currentUser!.uid)
          .where('status', isEqualTo: SwapStatus.pending.name)
          .get();

      if (existingSwap.docs.isNotEmpty) {
        return 'You have already requested a swap for this book';
      }

      // Create swap offer
      final swap = SwapModel(
        id: '',
        bookId: bookId,
        requesterId: _authService!.currentUser!.uid,
        requesterEmail: _authService!.currentUser!.email,
        ownerId: ownerId,
        ownerEmail: bookData['ownerEmail'] as String,
        status: SwapStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('swaps').add(swap.toMap());

      // Update book status to pending
      await _bookService?.updateBookSwapStatus(bookId, SwapStatus.pending);

      return null; // Success
    } catch (e) {
      return 'Error creating swap offer: $e';
    }
  }

  Future<String?> acceptSwap(String swapId) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      final swapDoc = await _firestore.collection('swaps').doc(swapId).get();
      if (!swapDoc.exists) {
        return 'Swap not found';
      }

      final swapData = swapDoc.data()!;
      if (swapData['ownerId'] != _authService!.currentUser!.uid) {
        return 'You can only accept swaps for your own books';
      }

      if (swapData['status'] != SwapStatus.pending.name) {
        return 'This swap is no longer pending';
      }

      // Update swap status
      await _firestore.collection('swaps').doc(swapId).update({
        'status': SwapStatus.accepted.name,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Update book status
      await _bookService?.updateBookSwapStatus(
        swapData['bookId'] as String,
        SwapStatus.accepted,
      );

      return null; // Success
    } catch (e) {
      return 'Error accepting swap: $e';
    }
  }

  Future<String?> rejectSwap(String swapId) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      final swapDoc = await _firestore.collection('swaps').doc(swapId).get();
      if (!swapDoc.exists) {
        return 'Swap not found';
      }

      final swapData = swapDoc.data()!;
      if (swapData['ownerId'] != _authService!.currentUser!.uid) {
        return 'You can only reject swaps for your own books';
      }

      // Update swap status
      await _firestore.collection('swaps').doc(swapId).update({
        'status': SwapStatus.cancelled.name,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Update book status back to available
      await _bookService?.updateBookSwapStatus(
        swapData['bookId'] as String,
        SwapStatus.available,
      );

      return null; // Success
    } catch (e) {
      return 'Error rejecting swap: $e';
    }
  }

  Future<String?> cancelSwap(String swapId) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      final swapDoc = await _firestore.collection('swaps').doc(swapId).get();
      if (!swapDoc.exists) {
        return 'Swap not found';
      }

      final swapData = swapDoc.data()!;
      if (swapData['requesterId'] != _authService!.currentUser!.uid) {
        return 'You can only cancel your own swap requests';
      }

      // Update swap status
      await _firestore.collection('swaps').doc(swapId).update({
        'status': SwapStatus.cancelled.name,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Update book status back to available
      await _bookService?.updateBookSwapStatus(
        swapData['bookId'] as String,
        SwapStatus.available,
      );

      return null; // Success
    } catch (e) {
      return 'Error cancelling swap: $e';
    }
  }
}

