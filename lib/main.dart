import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'app.dart';
import 'core/database.dart';
import 'features/exercises/importer.dart';
import 'features/exercises/sqlite_exercise_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    log('Flutter error', error: details.exception, stackTrace: details.stack);
  };
  final path = join(await getDatabasesPath(), 'zaya.db');
  final db = await openAppDatabase(databaseFactory, path);
  await importExercises(db, await rootBundle.loadString('assets/exercises.json'));
  runApp(ZayaApp(repository: SqliteExerciseRepository(db)));
}
