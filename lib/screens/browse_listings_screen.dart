import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/book.dart';
import '../models/swap_offer.dart';
import 'add_book_screen.dart';
import 'book_selection_screen.dart';
import '../constants/theme_colors.dart';

class BrowseListingsScreen extends StatefulWidget {
  const BrowseListingsScreen({super.key});

  @override
  State<BrowseListingsScreen> createState() => _BrowseListingsScreenState();
}

class _BrowseListingsScreenState extends State<BrowseListingsScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();

  Future<void> _initiateSwap(Book targetBook) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => BookSelectionScreen(targetBook: targetBook),
      ),
    );
    
    if (result == null) return;
    
    final selectedBook = result['book'] as Book;
    final wantedDescription = result['wantedDescription'] as String;
    
    final user = _authService.currentUser!;
    final offer = SwapOffer(
      id: '',
      bookId: targetBook.id,
      bookTitle: targetBook.title,
      offeredBookId: selectedBook.id,
      offeredBookTitle: selectedBook.title,
      wantedBookDescription: wantedDescription,
      requesterId: user.uid,
      requesterName: user.email?.split('@')[0] ?? 'Unknown',
      ownerId: targetBook.ownerId,
      ownerName: targetBook.ownerName,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    await _firestoreService.createSwapOffer(offer);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Swap offer sent! You offered "${selectedBook.title}" for "${targetBook.title}"')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Listings'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddBookScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Book>>(
        stream: _firestoreService.getBooks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No books available',
                style: TextStyle(
                  color: BookSwapColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }
          
          final books = snapshot.data!;
          final currentUserId = _authService.currentUser?.uid;
          final availableBooks = books.where((book) => book.ownerId != currentUserId).toList();
          
          if (availableBooks.isEmpty) {
            return const Center(
              child: Text(
                'No books available for swap',
                style: TextStyle(color: BookSwapColors.muted),
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: availableBooks.length,
            itemBuilder: (context, index) {
              final book = availableBooks[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 64,
                            height: 90,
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
                                                const Icon(Icons.book, color: BookSwapColors.muted),
                                          )
                                        : Image.memory(
                                            base64Decode(book.imageBase64),
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) =>
                                                const Icon(Icons.book, color: BookSwapColors.muted),
                                          ),
                                  )
                                : const Icon(Icons.menu_book_rounded, color: BookSwapColors.muted),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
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
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _ConditionPill(text: book.condition),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Owner: ${book.ownerName}',
                                  style: const TextStyle(
                                    color: BookSwapColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _initiateSwap(book),
                          child: const Text('Request Swap'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ConditionPill extends StatelessWidget {
  final String text;

  const _ConditionPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: BookSwapColors.secondaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: BookSwapColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}