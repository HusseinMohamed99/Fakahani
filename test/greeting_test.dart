import 'package:fakahani/features/home/domain/greeting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('greetingPeriodForHour boundaries', () {
    final cases = <int, GreetingPeriod>{
      0: GreetingPeriod.night,
      4: GreetingPeriod.night,
      5: GreetingPeriod.morning,
      11: GreetingPeriod.morning,
      12: GreetingPeriod.afternoon,
      16: GreetingPeriod.afternoon,
      17: GreetingPeriod.evening,
      20: GreetingPeriod.evening,
      21: GreetingPeriod.night,
      23: GreetingPeriod.night,
    };
    cases.forEach((hour, expected) {
      test('hour $hour is $expected', () {
        expect(greetingPeriodForHour(hour), expected);
      });
    });

    test('injected time 21:41 is night, not morning', () {
      expect(
        greetingPeriodAt(DateTime(2026, 12, 12, 21, 41)),
        GreetingPeriod.night,
      );
    });
  });
}
