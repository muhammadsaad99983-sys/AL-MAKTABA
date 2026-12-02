import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import 'api.dart';
import 'common.dart';
import 'i18n.dart';

/// Rotating line on the home screen. It shows the lines the admin added
/// (table home_lines), one after another. Nothing is shown when there are none.
class DailyRotator extends StatefulWidget {
  const DailyRotator({super.key});

  @override
  State<DailyRotator> createState() => _DailyRotatorState();
}

class _DailyRotatorState extends State<DailyRotator> {
  Timer? timer;
  List<String> lines = <String>[];
  int index = 0;

  @override
  void initState() {
    super.initState();
    load();
    timer = Timer.periodic(const Duration(seconds: 8), (Timer _) {
      if (!mounted || lines.length < 2) return;
      setState(() => index = (index + 1) % lines.length);
    });
  }

  Future<void> load() async {
    try {
      final List<dynamic> rows = await Api.getList('home_lines');
      final List<String> found = <String>[];
      for (final dynamic r in rows) {
        if (r is! Map) continue;
        if (r['active'] == false) continue;
        final String t = '${r['text'] ?? ''}'.trim();
        if (t.isNotEmpty) found.add(t);
      }
      if (mounted) {
        setState(() {
          lines = found;
          index = 0;
        });
      }
    } catch (_) {
      // No network or no table yet: show nothing.
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) return const SizedBox.shrink();
    final String t = lines[index % lines.length];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: const Color(0xFFFFF7E0), borderRadius: BorderRadius.circular(14)),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        child: Text(
          t,
          key: ValueKey<int>(index),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF2B1D00)),
        ),
      ),
    );
  }
}
