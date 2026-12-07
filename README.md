# Hafiza — حافظة

A flashcard app that will not let you call a deck done until every card has actually been answered right.

## What it does

- Make a deck, then add cards with a front (the question) and a back (the answer).
- Start a session and the app shows one card at a time. Tap the card to turn it over.
- Then say whether you knew it or not. A card you did not know goes to the back of the queue and comes round again.
- The session only ends when every card has been answered right, so the summary says how many rounds it took and which cards gave trouble.
- Progress bar and a running count of what is left.
- Decks and cards are saved on the device with `shared_preferences`, so they are still there next time.

## Built with

Flutter and Dart. The study rules live in `lib/logic/flashcards.dart` so they can be tested without the UI: the queue, re-queuing a missed card, mastery, the progress numbers and the closing summary.

```
lib/main.dart                      the app and the right-to-left wrapper
lib/logic/flashcards.dart          cards, decks, the study session
lib/screens/decks_screen.dart      the deck list and new-deck dialog
lib/screens/deck_screen.dart       one deck: add, remove, start studying
lib/screens/study_screen.dart      the card, the turn-over, knew it / did not
test/flashcards_test.dart          tests for the study rules
```

## Running it

```
flutter test
flutter run -d chrome
```
