enum EventDuration {
  lessThanHour('Less than 1 hour'),
  oneToThreeHours('1–3 hours'),
  halfDay('Half day'),
  fullDay('Full day'),
  eveningEvent('Evening event');

  const EventDuration(this.name);
  final String name;
}