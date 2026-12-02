import 'package:flutter/material.dart' hide Text;
import 'api.dart';
import 'common.dart';
import 'i18n.dart';

/// Admin screen: add or delete the lines that rotate on the home screen.
class HomeLinesScreen extends StatefulWidget {
  const HomeLinesScreen({super.key});

  @override
  State<HomeLinesScreen> createState() => _HomeLinesScreenState();
}

class _HomeLinesScreenState extends State<HomeLinesScreen> {
  final TextEditingController ctl = TextEditingController();
  List<dynamic> rows = <dynamic>[];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      rows = await Api.getList('home_lines');
    } catch (e) {
      _show('$e');
    }
    if (mounted) setState(() => loading = false);
  }

  void _show(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> add() async {
    final String t = ctl.text.trim();
    if (t.isEmpty) return;
    try {
      await Api.insert('home_lines', <String, dynamic>{'text': t});
      ctl.clear();
      await load();
    } catch (e) {
      _show('$e');
    }
  }

  Future<void> remove(String id) async {
    try {
      await Api.deleteRow('home_lines', id);
      await load();
    } catch (e) {
      _show('$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar('ہوم اسکرین کی لائنیں'),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: <Widget>[
          const Text('یہاں جو لکھیں گے وہی ہوم اسکرین پر باری باری ظاہر ہوگا۔ دعا، حدیث یا خبر کوئی بھی لکھ سکتے ہیں۔'),
          const SizedBox(height: 12),
          TextField(
            controller: ctl,
            maxLines: 4,
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'نئی لائن لکھیں'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: add, child: const Text('شامل کریں')),
          const SizedBox(height: 18),
          if (loading) const Center(child: CircularProgressIndicator()),
          if (!loading && rows.isEmpty) Text('ابھی کوئی لائن نہیں ہے', style: TextStyle(color: kMuted)),
          for (final dynamic r in rows)
            if (r is Map)
              Card(
                child: ListTile(
                  title: Text('${r['text'] ?? ''}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => remove('${r['id']}'),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
