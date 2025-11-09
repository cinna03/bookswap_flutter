import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/swap_model.dart';
import '../../models/book_model.dart';
import '../../services/swap_service.dart';
import '../chats/chat_detail_screen.dart';

class MyOffersScreen extends StatelessWidget {
  const MyOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Sent Offers'),
              Tab(text: 'Received Offers'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildSentOffersTab(context),
                _buildReceivedOffersTab(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSentOffersTab(BuildContext context) {
    return Consumer<SwapService>(
      builder: (context, swapService, child) {
        final myOffers = swapService.myOffers;

        if (myOffers.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.swap_horiz,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No swap offers sent yet',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: myOffers.length,
          itemBuilder: (context, index) {
            final swap = myOffers[index];
            return _buildSentSwapCard(context, swap);
          },
        );
      },
    );
  }

  Widget _buildReceivedOffersTab(BuildContext context) {
    return Consumer<SwapService>(
      builder: (context, swapService, child) {
        final receivedOffers = swapService.receivedOffers;

        if (receivedOffers.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No received swap offers',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: receivedOffers.length,
          itemBuilder: (context, index) {
            final swap = receivedOffers[index];
            return _buildReceivedSwapCard(context, swap);
          },
        );
      },
    );
  }

  Widget _buildSentSwapCard(BuildContext context, SwapModel swap) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('books')
          .doc(swap.bookId)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: ListTile(
              leading: CircularProgressIndicator(),
              title: Text('Loading...'),
            ),
          );
        }

        final bookData = snapshot.data!.data() as Map<String, dynamic>;
        final book = BookModel.fromMap({...bookData, 'id': snapshot.data!.id});

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: ListTile(
            leading: const Icon(Icons.swap_horiz, size: 40),
            title: Text(
              book.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('by ${book.author}'),
                const SizedBox(height: 4),
                Text('Owner: ${swap.ownerEmail}'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(swap.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        swap.status.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: swap.status == SwapStatus.pending ||
                    swap.status == SwapStatus.accepted
                ? IconButton(
                    icon: const Icon(Icons.chat),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatDetailScreen(
                            otherUserId: swap.ownerId,
                            otherUserEmail: swap.ownerEmail,
                          ),
                        ),
                      );
                    },
                  )
                : null,
            onTap: () {
              _showSentSwapDetails(context, swap, book);
            },
          ),
        );
      },
    );
  }

  Widget _buildReceivedSwapCard(BuildContext context, SwapModel swap) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('books')
          .doc(swap.bookId)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: ListTile(
              leading: CircularProgressIndicator(),
              title: Text('Loading...'),
            ),
          );
        }

        final bookData = snapshot.data!.data() as Map<String, dynamic>;
        final book = BookModel.fromMap({...bookData, 'id': snapshot.data!.id});

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: ListTile(
            leading: const Icon(Icons.inbox, size: 40),
            title: Text(
              book.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('by ${book.author}'),
                const SizedBox(height: 4),
                Text('Requested by: ${swap.requesterEmail}'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(swap.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        swap.status.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: swap.status == SwapStatus.pending ||
                    swap.status == SwapStatus.accepted
                ? IconButton(
                    icon: const Icon(Icons.chat),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChatDetailScreen(
                            otherUserId: swap.requesterId,
                            otherUserEmail: swap.requesterEmail,
                          ),
                        ),
                      );
                    },
                  )
                : null,
            onTap: () {
              _showReceivedSwapDetails(context, swap, book);
            },
          ),
        );
      },
    );
  }

  void _showSentSwapDetails(
    BuildContext context,
    SwapModel swap,
    BookModel book,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(book.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Author: ${book.author}'),
            const SizedBox(height: 8),
            Text('Owner: ${swap.ownerEmail}'),
            const SizedBox(height: 8),
            Text('Status: ${swap.status.name.toUpperCase()}'),
            const SizedBox(height: 8),
            Text('Requested: ${_formatDate(swap.createdAt)}'),
          ],
        ),
        actions: [
          if (swap.status == SwapStatus.pending)
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final swapService =
                    Provider.of<SwapService>(context, listen: false);
                final error = await swapService.cancelSwap(swap.id);
                if (context.mounted) {
                  if (error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error)),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Swap request cancelled'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Cancel Request'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showReceivedSwapDetails(
    BuildContext context,
    SwapModel swap,
    BookModel book,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(book.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Author: ${book.author}'),
            const SizedBox(height: 8),
            Text('Requested by: ${swap.requesterEmail}'),
            const SizedBox(height: 8),
            Text('Status: ${swap.status.name.toUpperCase()}'),
            const SizedBox(height: 8),
            Text('Requested: ${_formatDate(swap.createdAt)}'),
          ],
        ),
        actions: [
          if (swap.status == SwapStatus.pending)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    final swapService =
                        Provider.of<SwapService>(context, listen: false);
                    final error = await swapService.rejectSwap(swap.id);
                    if (context.mounted) {
                      if (error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error)),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Swap request rejected'),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('Reject'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    final swapService =
                        Provider.of<SwapService>(context, listen: false);
                    final error = await swapService.acceptSwap(swap.id);
                    if (context.mounted) {
                      if (error != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error)),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Swap request accepted!'),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text('Accept'),
                ),
              ],
            ),
          if (swap.status != SwapStatus.pending)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
        ],
      ),
    );
  }

  Color _getStatusColor(SwapStatus status) {
    switch (status) {
      case SwapStatus.pending:
        return Colors.orange;
      case SwapStatus.accepted:
        return Colors.blue;
      case SwapStatus.completed:
        return Colors.purple;
      case SwapStatus.cancelled:
        return Colors.grey;
      case SwapStatus.available:
        return Colors.green;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

