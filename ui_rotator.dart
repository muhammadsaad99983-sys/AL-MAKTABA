import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import 'duas_data.dart';
import 'i18n.dart';

/// Daily rotating line: shows one dua after another, starting from today's dua.
class DailyRotator extends StatefulWidget {
  const DailyRotator({super.key});

  @override
  State<DailyRotator> createState() => _DailyRotatorState();
}

class _DailyRotatorState extends State<DailyRotator> {
  Timer? timer;
  int index = 0;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    final int dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    index = kDuas.isEmpty ? 0 : dayOfYear % kDuas.length;
    timer = Timer.periodic(const Duration(seconds: 8), (Timer _) {
      if (!mounted || kDuas.isEmpty) return;
      setState(() => index = (index + 1) % kDuas.length);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kDuas.isEmpty) return const SizedBox.shrink();
    final Dua d = kDuas[index];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: const Color(0xFFFFF7E0), borderRadius: BorderRadius.circular(14)),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        child: Column(
          key: ValueKey<int>(index),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(d.titleUr,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2B1D00))),
            const SizedBox(height: 4),
            Text(d.ur,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF4A3500))),
          ],
        ),
      ),
    );
  }
}
