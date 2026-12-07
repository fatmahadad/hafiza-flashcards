import 'package:flutter/material.dart';

import '../logic/flashcards.dart';
import 'study_screen.dart';

class DeckScreen extends StatefulWidget {
  const DeckScreen({super.key, required this.deck, required this.onChanged});

  final Deck deck;
  final ValueChanged<Deck> onChanged;

  @override
  State<DeckScreen> createState() => _DeckScreenState();
}

class _DeckScreenState extends State<DeckScreen> {
  final TextEditingController _front = TextEditingController();
  final TextEditingController _back = TextEditingController();
  late List<Flashcard> _cards = List<Flashcard>.of(widget.deck.cards);
  String? _error;

  @override
  void dispose() {
    _front.dispose();
    _back.dispose();
    super.dispose();
  }

  void _publish() {
    widget.onChanged(Deck(
      id: widget.deck.id,
      name: widget.deck.name,
      cards: List<Flashcard>.of(_cards),
    ));
  }

  void _addCard() {
    final String front = _front.text.trim();
    final String back = _back.text.trim();
    if (front.isEmpty || back.isEmpty) {
      setState(() => _error = 'اكتب وش الكارت وظهره.');
      return;
    }
    setState(() {
      _cards = <Flashcard>[
        ..._cards,
        Flashcard(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          front: front,
          back: back,
        ),
      ];
      _error = null;
    });
    _front.clear();
    _back.clear();
    _publish();
  }

  void _removeCard(Flashcard card) {
    setState(() {
      _cards = _cards.where((Flashcard item) => item.id != card.id).toList();
    });
    _publish();
  }

  Future<void> _study() async {
    if (_cards.isEmpty) {
      setState(() => _error = 'المجموعة فاضية، حط كروت الأول.');
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StudyScreen(deckName: widget.deck.name, cards: _cards),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.deck.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: <Widget>[
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('كارت جديد', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _front,
                    decoration: const InputDecoration(
                      labelText: 'وش الكارت (السؤال)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _back,
                    decoration: const InputDecoration(
                      labelText: 'ظهر الكارت (الإجابة)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _addCard,
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة الكارت'),
                  ),
                ],
              ),
            ),
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text('${_cards.length} كارت', style: theme.textTheme.titleSmall),
              FilledButton.icon(
                onPressed: _study,
                icon: const Icon(Icons.play_arrow),
                label: const Text('ابدأ المراجعة'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._cards.map(
            (Flashcard card) => Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(card.front),
                subtitle: Text(card.back),
                trailing: IconButton(
                  tooltip: 'حذف الكارت',
                  onPressed: () => _removeCard(card),
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
