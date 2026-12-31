import 'dart:async';

import 'package:flutter/foundation.dart';

/// The year on the timeline, and the play button that makes it run.
class TimelineController extends ChangeNotifier {
  TimelineController({
    required int minYear,
    required int maxYear,
    int? startYear,
    this.yearsPerTick = 6,
    this.tick = const Duration(milliseconds: 80),
  })  : _min = minYear,
        _max = maxYear,
        _year = (startYear ?? minYear).clamp(minYear, maxYear).toInt();

  final int yearsPerTick;
  final Duration tick;

  int _min;
  int _max;
  int _year;
  Timer? _timer;

  int get minYear => _min;
  int get maxYear => _max;

  /// Starts over with a new range, such as when another world is opened.
  void reset({required int minYear, required int maxYear, int? startYear}) {
    pause();
    _min = minYear;
    _max = maxYear;
    _year = (startYear ?? minYear).clamp(minYear, maxYear).toInt();
    notifyListeners();
  }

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
    if (_year >= maxYear) _year = _min;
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
