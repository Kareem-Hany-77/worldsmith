import 'dart:async';

import 'package:flutter/foundation.dart';

/// The year on the timeline, and the play button that makes it run.
class TimelineController extends ChangeNotifier {
  TimelineController({
    required this.minYear,
    required this.maxYear,
    int? startYear,
    this.yearsPerTick = 6,
    this.tick = const Duration(milliseconds: 80),
  }) : _year = (startYear ?? minYear).clamp(minYear, maxYear).toInt();

  final int minYear;
  final int maxYear;
  final int yearsPerTick;
  final Duration tick;

  int _year;
  Timer? _timer;

  int get year => _year;
  bool get playing => _timer != null;
  double get progress => maxYear == minYear ? 0 : (_year - minYear) / (maxYear - minYear);

  void setYear(int year) {
    final next = year.clamp(minYear, maxYear).toInt();
    if (next == _year) return;
    _year = next;
    notifyListeners();
  }

  void togglePlay() => playing ? pause() : play();

  void play() {
    if (playing) return;
    if (_year >= maxYear) _year = minYear;
    _timer = Timer.periodic(tick, (_) => _advance());
    notifyListeners();
  }

  void pause() {
    if (!playing) return;
    _timer!.cancel();
    _timer = null;
    notifyListeners();
  }

  void _advance() {
    final next = _year + yearsPerTick;
    if (next >= maxYear) {
      _year = maxYear;
      pause();
      return;
    }
    _year = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}
