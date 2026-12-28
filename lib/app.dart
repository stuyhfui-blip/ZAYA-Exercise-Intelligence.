import 'package:flutter/material.dart';

import 'features/exercises/exercise.dart';

class ZayaApp extends StatelessWidget {
  const ZayaApp({super.key, required this.repository});
  final ExerciseRepository repository;

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness b) => ThemeData(
          colorSchemeSeed: const Color(0xFF00BFA5),
          brightness: b,
        );
    return MaterialApp(
      title: 'ZAYA Exercise Intelligence',
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      home: Scaffold(
        appBar: AppBar(title: const Text('ZAYA Exercise Intelligence')),
        body: Center(
          child: FutureBuilder<int>(
            future: repository.count(),
            builder: (context, s) {
              if (s.hasError) return const Text('Could not load the library');
              if (!s.hasData) return const CircularProgressIndicator();
              return Text('Exercises in database: ${s.data}');
            },
          ),
        ),
      ),
    );
  }
}
