import 'package:book_store/models/book.dart';
import 'package:book_store/view/screens/get_started.dart';
import 'package:book_store/view/screens/home.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:book_store/services/auth_service.dart';
import 'package:book_store/themes/theme_manager.dart';

final List<Book> cartManager = []; // Global cart list

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await AuthService.removeLegacyToken();
  } on Exception {
    // Launch still works on browsers that disallow local storage.
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeManager(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BookHive',
      theme: ThemeManager.lightTheme,
      darkTheme: ThemeManager.darkTheme,
      themeMode: themeManager.mode,
      home: const _SessionGate(),
    );
  }
}

class _SessionGate extends StatefulWidget {
  const _SessionGate();

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  late final Future<bool> _session = AuthService.isLoggedIn();

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
        future: _session,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return snapshot.data == true ? const Home() : const GetStarted();
          }
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_stories_outlined, size: 40),
                  const SizedBox(height: 16),
                  Text('BookHive',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 24),
                  const CircularProgressIndicator(
                      semanticsLabel: 'Starting BookHive'),
                ],
              ),
            ),
          );
        },
      );
}
