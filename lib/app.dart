import 'package:flutter/material.dart';

import 'core/taxonomy.dart';
import 'features/exercises/exercise.dart';

final _muscleNames = {for (final m in muscles) m.$1: m.$4};
final _equipmentNames = {for (final e in equipment) e.$1: e.$3};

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
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: LibraryScreen(repository: repository),
    );
  }
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.repository});
  final ExerciseRepository repository;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _page = 30;
  final _items = <Exercise>[];
  String _query = '';
  String? _muscle;
  String? _equipment;
  bool _more = false;
  bool _loading = true;
  bool _failed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool append = false}) async {
    final request = ++_request;
    setState(() => _loading = true);
    try {
      final result = await widget.repository.search(
        _query,
        muscleId: _muscle,
        equipmentId: _equipment,
        limit: _page,
        offset: append ? _items.length : 0,
      );
      if (!mounted || request != _request) return;
      setState(() {
        if (!append) _items.clear();
        _items.addAll(result);
        _more = result.length == _page;
        _loading = false;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  Widget _filter(
    String hint,
    Iterable<String> ids,
    Map<String, String> names,
    String? value,
    ValueChanged<String?> onChanged,
  ) {
    return Expanded(
      child: DropdownButton<String?>(
        isExpanded: true,
        value: value,
        items: [
          DropdownMenuItem(value: null, child: Text(hint)),
          for (final id in ids.toSet())
            DropdownMenuItem(value: id, child: Text(names[id]!)),
        ],
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مكتبة تمارين ZAYA')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث باسم التمرين أو العضلة',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) {
                _query = v;
                _load();
              },
            ),
            Row(
              children: [
                _filter('كل العضلات', sourceMuscles.values, _muscleNames,
                    _muscle, (v) {
                  _muscle = v;
                  _load();
                }),
                const SizedBox(width: 12),
                _filter('كل الأجهزة', sourceEquipment.values, _equipmentNames,
                    _equipment, (v) {
                  _equipment = v;
                  _load();
                }),
              ],
            ),
            Expanded(child: _list()),
          ],
        ),
      ),
    );
  }

  Widget _list() {
    if (_failed) return const Center(child: Text('تعذر تحميل التمارين'));
    if (_items.isEmpty) {
      return Center(
        child: _loading
            ? const CircularProgressIndicator()
            : const Text('لا توجد نتائج'),
      );
    }
    return ListView.builder(
      itemCount: _items.length + (_more ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == _items.length) {
          return TextButton(
            onPressed: _loading ? null : () => _load(append: true),
            child: const Text('عرض المزيد'),
          );
        }
        final e = _items[i];
        return ListTile(
          title: Text(e.nameEn),
          subtitle: Text(
            '${_muscleNames[e.muscleId] ?? '-'} • '
            '${_equipmentNames[e.equipmentId] ?? '-'}',
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => DetailsScreen(exercise: e)),
          ),
        );
      },
    );
  }
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value) =>
        ListTile(title: Text(label), subtitle: Text(value));
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل التمرين')),
      body: ListView(
        children: [
          row('الاسم', exercise.nameEn),
          row('العضلة الأساسية', _muscleNames[exercise.muscleId] ?? '-'),
          row('الجهاز', _equipmentNames[exercise.equipmentId] ?? '-'),
          row('حالة المحتوى', 'مسودة: الشرح والصور لم تتم إضافتها بعد'),
        ],
      ),
    );
  }
}
