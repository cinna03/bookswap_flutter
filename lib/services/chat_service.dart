import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/chat_message_model.dart';
import 'auth_service.dart';

class ChatService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  AuthService? _authService;

  Map<String, List<ChatMessageModel>> _chats = {};
  Map<String, List<ChatMessageModel>> get chats => _chats;

  void setAuth(AuthService authService) {
    _authService = authService;
  }

  String _getChatId(String userId1, String userId2) {
    final sorted = [userId1, userId2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  Stream<List<ChatMessageModel>> getChatMessages(String otherUserId) {
    if (_authService?.currentUser == null) {
      return Stream.value([]);
    }

    final chatId = _getChatId(_authService!.currentUser!.uid, otherUserId);
    
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessageModel.fromMap({
                  ...doc.data(),
                  'id': doc.id,
                }))
            .toList());
  }

  Future<String?> sendMessage(String otherUserId, String message) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      if (message.trim().isEmpty) {
        return 'Message cannot be empty';
      }

      final chatId = _getChatId(_authService!.currentUser!.uid, otherUserId);
      final messageModel = ChatMessageModel(
        id: '',
        chatId: chatId,
        senderId: _authService!.currentUser!.uid,
        senderEmail: _authService!.currentUser!.email,
        message: message.trim(),
        timestamp: DateTime.now(),
      );

      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add(messageModel.toMap());

      // Update chat metadata
      await _firestore.collection('chats').doc(chatId).set({
        'participants': [
          _authService!.currentUser!.uid,
          otherUserId,
        ],
        'lastMessage': message.trim(),
        'lastMessageTime': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));

      return null; // Success
    } catch (e) {
      return 'Error sending message: $e';
    }
  }

  Future<String?> initializeChat(String otherUserId) async {
    try {
      if (_authService?.currentUser == null) {
        return 'User not authenticated';
      }

      final chatId = _getChatId(_authService!.currentUser!.uid, otherUserId);
      
      // Create chat document if it doesn't exist
      await _firestore.collection('chats').doc(chatId).set({
        'participants': [
          _authService!.currentUser!.uid,
          otherUserId,
        ],
        'createdAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));

      return null; // Success
    } catch (e) {
      return 'Error initializing chat: $e';
    }
  }
}

