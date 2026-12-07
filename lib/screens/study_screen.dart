import 'package:flutter/material.dart';

import '../logic/flashcards.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key, required this.deckName, required this.cards});

  final String deckName;
  final List<Flashcard> cards;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  late final StudySession _session = StudySession(widget.cards);
  bool _revealed = false;

  void _answer(bool knewIt) {
    setState(() {
      _session.answer(knewIt);
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Flashcard? card = _session.current;

    return Scaffold(
      appBar: AppBar(title: Text('مراجعة · ${widget.deckName}')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LinearProgressIndicator(value: _session.progress),
            const SizedBox(height: 8),
            Text(
              '${_session.mastered} من ${_session.total} · فاضل ${_session.remaining}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            if (card == null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(Icons.check_circle_outline,
                          size: 64, color: theme.colorScheme.primary),
                      const SizedBox(height: 16),
                      Text(
                        sessionSummary(_session),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('رجوع للمجموعة'),
                      ),
                    ],
                  ),
                ),
              )
            else ...<Widget>[
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _revealed = true),
                  child: Card(
                    elevation: 0,
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              card.front,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall,
                            ),
                            if (_revealed) ...<Widget>[
                              const SizedBox(height: 24),
                              const Divider(),
                              const SizedBox(height: 12),
                              Text(
                                card.back,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium,
                              ),
                            ] else ...<Widget>[
                              const SizedBox(height: 20),
                              Text(
                                'اضغط على الكارت تشوف الإجابة',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _revealed ? () => _answer(false) : null,
                      icon: const Icon(Icons.refresh),
                      label: const Text('مش عارفها'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _revealed ? () => _answer(true) : null,
                      icon: const Icon(Icons.check),
                      label: const Text('عارفها'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
