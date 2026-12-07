/// The study logic, kept away from the widgets so it can be tested alone.
library;

class Flashcard {
  const Flashcard({required this.id, required this.front, required this.back});

  final String id;
  final String front;
  final String back;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'front': front,
        'back': back,
      };

  factory Flashcard.fromJson(Map<String, dynamic> json) => Flashcard(
        id: json['id'] as String,
        front: (json['front'] as String?) ?? '',
        back: (json['back'] as String?) ?? '',
      );
}

class Deck {
  const Deck({required this.id, required this.name, required this.cards});

  final String id;
  final String name;
  final List<Flashcard> cards;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'cards': cards.map((Flashcard card) => card.toJson()).toList(),
      };

  factory Deck.fromJson(Map<String, dynamic> json) => Deck(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? '',
        cards: ((json['cards'] as List<dynamic>?) ?? <dynamic>[])
            .map((dynamic item) => Flashcard.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}

/// One pass through a deck. A card you did not know goes to the back of the
/// queue and comes round again, so the session only ends when every card has
/// been answered correctly.
class StudySession {
  StudySession(List<Flashcard> cards)
      : _queue = List<Flashcard>.of(cards),
        _total = cards.length;

  final List<Flashcard> _queue;
  final int _total;
  final Set<String> _mastered = <String>{};
  int _reviews = 0;
  int _misses = 0;

  Flashcard? get current => _queue.isEmpty ? null : _queue.first;

  bool get isDone => _queue.isEmpty;

  int get total => _total;

  int get remaining => _queue.length;

  int get reviews => _reviews;

  int get misses => _misses;

  int get mastered => _mastered.length;

  double get progress => _total == 0 ? 1 : _mastered.length / _total;

  void answer(bool knewIt) {
    if (_queue.isEmpty) return;
    final Flashcard card = _queue.removeAt(0);
    _reviews += 1;
    if (knewIt) {
      _mastered.add(card.id);
    } else {
      _misses += 1;
      _queue.add(card);
    }
  }
}

/// A short summary line for the end of a session.
String sessionSummary(StudySession session) {
  if (session.misses == 0) {
    return 'خلصت ${session.total} كارت من غير ولا غلطة، في ${session.reviews} مراجعة.';
  }
  return 'خلصت ${session.total} كارت في ${session.reviews} مراجعة، و${session.misses} كارت احتاج تكرار.';
}
