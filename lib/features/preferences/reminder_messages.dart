import 'dart:math';

class ReminderMessages {
  ReminderMessages._();

  static final _random = Random();

  static const List<({String title, String body})> entries = [
    (
      title: 'Your body is a temple! 🏛️',
      body: 'And it needs a little water right now. Take a sip! 💧',
    ),
    (
      title: 'Focus boost! ⚡',
      body:
          'Feeling tired? Dehydration might be the reason. Drink some water! 🥤',
    ),
    (
      title: 'Water break! ⏲️',
      body: 'Time to step away from the screen and hydrate 🌊',
    ),
    (
      title: 'Tiny sip, big win ⭐',
      body: 'Even a small glass counts. Your future self will thank you 🥛',
    ),
    (
      title: 'Hydration checkpoint 📍',
      body:
          'Quick check: when did you last drink water? Now is a great moment ✅',
    ),
    (
      title: 'Glow-up fuel ✨',
      body: 'Water helps your skin and energy. Pour yourself a glass! 🔋',
    ),
    (
      title: 'Desk-to-kitchen stroll 🚶‍♂️',
      body: 'Stretch your legs and refill your bottle — two birds, one sip 🚰',
    ),
    (
      title: 'Brain fog patrol 🧠',
      body: 'A splash of water can sharpen your thinking. Try it! 💡',
    ),
    (
      title: 'Cheers to you! 🥂',
      body:
          'You are building a healthy habit. Here is your friendly nudge to sip 😊',
    ),
    (
      title: 'Plant mode: watered 🌿',
      body: 'You water your plants — you deserve the same care. Hydrate! 🚿',
    ),
    (
      title: 'Power hour sip 💪',
      body: 'Keep momentum going with a refreshing drink of water ⛲',
    ),
    (
      title: 'Kind reminder 💙',
      body:
          'No pressure — just a gentle invite to drink water if you have not in a while 🌊',
    ),
  ];

  static ({String title, String body}) pick() {
    return entries[_random.nextInt(entries.length)];
  }
}
