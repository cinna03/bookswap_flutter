import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/book_service.dart';
import 'services/swap_service.dart';
import 'services/chat_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Firebase might not be configured yet
    // User needs to run: flutterfire configure
    debugPrint('Firebase initialization error: $e');
    debugPrint('Please run: flutterfire configure to set up Firebase');
  }
  runApp(const BookSwapApp());
}

class BookSwapApp extends StatelessWidget {
  const BookSwapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProxyProvider<AuthService, BookService>(
          create: (_) => BookService(),
          update: (_, auth, previous) =>
              previous ?? BookService()..setAuth(auth),
        ),
        ProxyProvider2<AuthService, BookService, SwapService>(
          create: (_) => SwapService(),
          update: (_, auth, bookService, previous) =>
              previous ?? SwapService()
                ..setAuth(auth)
                ..setBookService(bookService),
        ),
        ChangeNotifierProxyProvider<AuthService, ChatService>(
          create: (_) => ChatService(),
          update: (_, auth, previous) =>
              previous ?? ChatService()..setAuth(auth),
        ),
      ],
      child: MaterialApp(
        title: 'BookSwap',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    
    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData && snapshot.data != null) {
          return const MainScreen();
        }
        
        return const LoginScreen();
      },
    );
  }
}

