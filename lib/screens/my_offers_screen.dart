import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/swap_offer.dart';
import 'chat_screen.dart';
import '../constants/theme_colors.dart';

class MyOffersScreen extends StatefulWidget {
  const MyOffersScreen({super.key});

  @override
  State<MyOffersScreen> createState() => _MyOffersScreenState();
}

class _MyOffersScreenState extends State<MyOffersScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return BookSwapColors.warning;
      case 'accepted':
        return BookSwapColors.success;
      case 'rejected':
        return BookSwapColors.danger;
      default:
        return BookSwapColors.muted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _authService.currentUser?.uid;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Offers'),
      ),
      body: StreamBuilder<List<SwapOffer>>(
        stream: _firestoreService.getUserOffers(currentUserId ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No swap offers yet',
                style: TextStyle(
                  color: BookSwapColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }
          
          final offers = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Book Exchange',
                              style: const TextStyle(
                                color: BookSwapColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(offer.status),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              offer.status.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: BookSwapColors.secondaryLight.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.book, color: BookSwapColors.primary, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'You want: ${offer.bookTitle}',
                                    style: const TextStyle(
                                      color: BookSwapColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.swap_horiz, color: BookSwapColors.success, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'You offered: ${offer.offeredBookTitle}',
                                    style: const TextStyle(
                                      color: BookSwapColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'To: ${offer.ownerName}',
                        style: const TextStyle(
                          color: BookSwapColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Requested: ${_formatDate(offer.createdAt)}',
                        style: const TextStyle(
                          color: BookSwapColors.muted,
                          fontSize: 12,
                        ),
                      ),
                      if (offer.status == 'accepted') ...{
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    swapId: offer.id,
                                    otherUserName: offer.ownerName,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat),
                            label: const Text('Chat'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: BookSwapColors.primary,
                            ),
                          ),
                        ),
                      }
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}