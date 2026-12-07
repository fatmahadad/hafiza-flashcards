import 'package:flutter_test/flutter_test.dart';
import 'package:hafiza_flashcards/logic/flashcards.dart';

Flashcard card(String id) => Flashcard(id: id, front: 'f$id', back: 'b$id');

void main() {
  test('a session ends once every card is known', () {
    final StudySession session = StudySession(<Flashcard>[card('1'), card('2')]);
    expect(session.current?.id, '1');
    session.answer(true);
    expect(session.current?.id, '2');
    session.answer(true);
    expect(session.isDone, isTrue);
    expect(session.mastered, 2);
    expect(session.reviews, 2);
  });

  test('a card you did not know comes back at the end of the queue', () {
    final StudySession session = StudySession(<Flashcard>[card('1'), card('2')]);
    session.answer(false);
    expect(session.current?.id, '2');
    session.answer(true);
    expect(session.current?.id, '1');
    session.answer(true);
    expect(session.isDone, isTrue);
    expect(session.reviews, 3);
    expect(session.misses, 1);
  });

  test('progress follows the mastered cards', () {
    final StudySession session =
        StudySession(<Flashcard>[card('1'), card('2'), card('3'), card('4')]);
    expect(session.progress, 0);
    session.answer(true);
    expect(session.progress, 0.25);
    session.answer(false);
    expect(session.progress, 0.25);
    expect(session.remaining, 3);
  });

  test('an empty deck is done straight away', () {
    final StudySession session = StudySession(<Flashcard>[]);
    expect(session.isDone, isTrue);
    expect(session.progress, 1);
    expect(session.current, isNull);
  });

  test('answering a finished session does nothing', () {
    final StudySession session = StudySession(<Flashcard>[card('1')]);
    session.answer(true);
    session.answer(true);
    expect(session.reviews, 1);
    expect(session.mastered, 1);
  });

  test('a deck survives a round trip through json', () {
    final Deck deck = Deck(
      id: 'd1',
      name: 'Biology',
      cards: <Flashcard>[card('1'), card('2')],
    );
    final Deck copy = Deck.fromJson(deck.toJson());
    expect(copy.name, 'Biology');
    expect(copy.cards.length, 2);
    expect(copy.cards.first.front, 'f1');
  });

  test('the summary says when a session was clean', () {
    final StudySession clean = StudySession(<Flashcard>[card('1'), card('2')]);
    clean.answer(true);
    clean.answer(true);
    expect(sessionSummary(clean), contains('من غير ولا غلطة'));

    final StudySession messy = StudySession(<Flashcard>[card('1')]);
    messy.answer(false);
    messy.answer(true);
    expect(sessionSummary(messy), contains('احتاج تكرار'));
  });
}
