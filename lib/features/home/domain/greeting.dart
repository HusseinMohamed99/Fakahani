/// Time-of-day greeting buckets for the home app bar.
///
/// Ranges (local time, start inclusive, end exclusive):
/// morning 05:00-12:00, afternoon 12:00-17:00,
/// evening 17:00-21:00, night otherwise.
enum GreetingPeriod { morning, afternoon, evening, night }

GreetingPeriod greetingPeriodForHour(int hour) {
  if (hour >= 5 && hour < 12) return GreetingPeriod.morning;
  if (hour >= 12 && hour < 17) return GreetingPeriod.afternoon;
  if (hour >= 17 && hour < 21) return GreetingPeriod.evening;
  return GreetingPeriod.night;
}

GreetingPeriod greetingPeriodAt(DateTime time) =>
    greetingPeriodForHour(time.hour);
