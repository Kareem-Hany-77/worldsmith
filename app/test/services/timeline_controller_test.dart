import 'package:app/services/timeline_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts where it is told and clamps the year', () {
    final t = TimelineController(minYear: 0, maxYear: 100, startYear: 40);
    expect(t.year, 40);
    t.setYear(500);
    expect(t.year, 100);
    t.setYear(-5);
    expect(t.year, 0);
    t.dispose();
  });

  test('setYear only notifies when the year changes', () {
    final t = TimelineController(minYear: 0, maxYear: 100);
    var calls = 0;
    t.addListener(() => calls++);
    t.setYear(10);
    t.setYear(10);
    expect(calls, 1);
    t.dispose();
  });

  testWidgets('play moves the year on and stops at the end', (tester) async {
    final t = TimelineController(
      minYear: 0,
      maxYear: 20,
      startYear: 0,
      yearsPerTick: 10,
      tick: const Duration(milliseconds: 100),
    );
    t.play();
    expect(t.playing, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    expect(t.year, 10);
    await tester.pump(const Duration(milliseconds: 100));
    expect(t.year, 20);
    expect(t.playing, isFalse);
    t.dispose();
  });

  testWidgets('pressing play at the end starts again from the beginning', (tester) async {
    final t = TimelineController(
      minYear: 0,
      maxYear: 20,
      startYear: 20,
      yearsPerTick: 10,
      tick: const Duration(milliseconds: 100),
    );
    t.play();
    expect(t.year, 0);
    expect(t.playing, isTrue);
    t.pause();
    expect(t.playing, isFalse);
    t.dispose();
  });
}
