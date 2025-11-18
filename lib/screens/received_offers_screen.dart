import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/swap_offer.dart';
import 'chat_screen.dart';
import '../constants/theme_colors.dart';

class ReceivedOffersScreen extends StatefulWidget {
  const ReceivedOffersScreen({super.key});

  @override
  State<ReceivedOffersScreen> createState() => _ReceivedOffersScreenState();
}

class _ReceivedOffersScreenState extends State<ReceivedOffersScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();

  Future<void> _respondToOffer(String swapId, String status) async {
    await _firestoreService.updateSwapStatus(swapId, status);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Offer $status')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _authService.currentUser?.uid;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Received Offers'),
      ),
      body: StreamBuilder<List<SwapOffer>>(
        stream: _firestoreService.getReceivedOffers(currentUserId ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'No offers received yet',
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
                      const Text(
                        'Book Exchange Offer',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: BookSwapColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: BookSwapColors.secondaryLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.book, color: BookSwapColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'They want: ${offer.bookTitle}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: BookSwapColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.swap_horiz, color: BookSwapColors.success),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'They offer: ${offer.offeredBookTitle}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: BookSwapColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (offer.wantedBookDescription.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: BookSwapColors.secondaryLight.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'They want in return:',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: BookSwapColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(offer.wantedBookDescription),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        'From: ${offer.requesterName}',
                        style: const TextStyle(color: BookSwapColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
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
                      const SizedBox(height: 16),
                      if (offer.status == 'pending') ...[
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _respondToOffer(offer.id, 'accepted'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: BookSwapColors.success,
                                ),
                                child: const Text('Accept'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _respondToOffer(offer.id, 'rejected'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: BookSwapColors.danger,
                                ),
                                child: const Text('Reject'),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (offer.status == 'accepted') ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatScreen(
                                    swapId: offer.id,
                                    otherUserName: offer.requesterName,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat),
                            label: const Text('Chat'),
                          ),
                        ),
                      ],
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
}