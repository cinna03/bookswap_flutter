import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/book.dart';
import '../models/swap_offer.dart';
import 'add_book_screen.dart';
import '../constants/theme_colors.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();

  Future<void> _deleteBook(String bookId) async {
    await _firestoreService.deleteBook(bookId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Book deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _authService.currentUser?.uid;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Listings'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddBookScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Book>>(
        stream: _firestoreService.getUserBooks(currentUserId ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No books posted yet',
                style: TextStyle(
                  color: BookSwapColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }
          
          final books = snapshot.data!;
          return StreamBuilder<List<SwapOffer>>(
            stream: _firestoreService.getReceivedOffers(currentUserId ?? ''),
            builder: (context, offerSnapshot) {
              final pendingOffers = offerSnapshot.hasData 
                  ? offerSnapshot.data!.where((offer) => offer.status == 'pending').toList()
                  : <SwapOffer>[];
              
              final pendingBookIds = pendingOffers.map((offer) => offer.bookId).toSet();
              final availableBooks = books.where((book) => !pendingBookIds.contains(book.id)).toList();
              final pendingBooks = books.where((book) => pendingBookIds.contains(book.id)).toList();
              
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (availableBooks.isNotEmpty) ...[
                    const Text(
                      'Available Books',
                      style: TextStyle(
                        color: BookSwapColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...availableBooks.map((book) => _buildBookCard(book, false)),
                    const SizedBox(height: 16),
                  ],
                  if (pendingBooks.isNotEmpty) ...[
                    const Text(
                      'Pending Swap Offers',
                      style: TextStyle(
                        color: BookSwapColors.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...pendingBooks.map((book) => _buildBookCard(book, true)),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBookCard(Book book, bool isPending) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isPending)
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: BookSwapColors.secondaryLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.pending, color: BookSwapColors.primary, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Pending swap offer',
                      style: TextStyle(
                        color: BookSwapColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 88,
                  decoration: BoxDecoration(
                    color: BookSwapColors.secondaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: book.imageBase64.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: book.imageBase64.startsWith('http')
                              ? Image.network(
                                  book.imageBase64,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.menu_book_outlined, color: BookSwapColors.muted),
                                )
                              : Image.memory(
                                  base64Decode(book.imageBase64),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.menu_book_outlined, color: BookSwapColors.muted),
                                ),
                        )
                      : const Icon(Icons.menu_book_outlined, color: BookSwapColors.muted),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: const TextStyle(
                          color: BookSwapColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        style: const TextStyle(
                          color: BookSwapColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        book.description,
                        style: const TextStyle(
                          color: BookSwapColors.muted,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: BookSwapColors.secondaryLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          book.condition,
                          style: const TextStyle(
                            color: BookSwapColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isPending)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddBookScreen(book: book),
                          ),
                        ),
                        icon: const Icon(Icons.edit, color: BookSwapColors.primary),
                      ),
                      IconButton(
                        onPressed: () => _deleteBook(book.id),
                        icon: const Icon(Icons.delete, color: BookSwapColors.danger),
                      ),
                    ],
                  ),
              ],
            ),
            if (!isPending) ...[
              const SizedBox(height: 16),
              StreamBuilder<List<Book>>(
                stream: _firestoreService.getBooks(),
                builder: (context, swapSnapshot) {
                  if (!swapSnapshot.hasData) {
                    return const SizedBox.shrink();
                  }
                  
                  final availableBooks = swapSnapshot.data!
                      .where((b) => b.ownerId != _authService.currentUser?.uid && b.isAvailable)
                      .toList();
                  
                  if (availableBooks.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: BookSwapColors.secondaryLight.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Text(
                        'No books available for swap',
                        style: TextStyle(
                          color: BookSwapColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }
                  
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BookSwapColors.secondaryLight.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Available for swap:',
                          style: TextStyle(
                            color: BookSwapColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: availableBooks.length,
                            itemBuilder: (context, swapIndex) {
                              final swapBook = availableBooks[swapIndex];
                              return Container(
                                width: 80,
                                margin: const EdgeInsets.only(right: 8),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: BookSwapColors.surface,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.05),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: swapBook.imageBase64.isNotEmpty
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(12),
                                              child: swapBook.imageBase64.startsWith('http')
                                                  ? Image.network(
                                                      swapBook.imageBase64,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (context, error, stackTrace) =>
                                                          const Icon(Icons.menu_book_outlined,
                                                              color: BookSwapColors.muted, size: 20),
                                                    )
                                                  : Image.memory(
                                                      base64Decode(swapBook.imageBase64),
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (context, error, stackTrace) =>
                                                          const Icon(Icons.menu_book_outlined,
                                                              color: BookSwapColors.muted, size: 20),
                                                    ),
                                            )
                                          : const Icon(Icons.menu_book_outlined,
                                              color: BookSwapColors.muted, size: 20),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      swapBook.title,
                                      style: const TextStyle(
                                        color: BookSwapColors.textSecondary,
                                        fontSize: 10,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}