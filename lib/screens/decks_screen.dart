import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/flashcards.dart';
import 'deck_screen.dart';

class DecksScreen extends StatefulWidget {
  const DecksScreen({super.key});

  @override
  State<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends State<DecksScreen> {
  static const String storageKey = 'hafiza.decks.v1';

  List<Deck> _decks = <Deck>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(storageKey);
    final List<Deck> loaded = <Deck>[];
    if (raw != null && raw.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
        for (final dynamic item in decoded) {
          loaded.add(Deck.fromJson(item as Map<String, dynamic>));
        }
      } catch (_) {
        // a broken save should not stop the app from opening
      }
    }
    if (!mounted) return;
    setState(() {
      _decks = loaded;
      _loading = false;
    });
  }

  Future<void> _persist() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(_decks.map((Deck deck) => deck.toJson()).toList()),
    );
  }

  Future<void> _newDeck() async {
    final TextEditingController name = TextEditingController();
    final String? title = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('مجموعة جديدة'),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'اسم المجموعة',
            border: OutlineInputBorder(),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(name.text.trim()),
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
    if (title == null || title.isEmpty) return;
    final Deck deck = Deck(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: title,
      cards: const <Flashcard>[],
    );
    setState(() => _decks = <Deck>[..._decks, deck]);
    await _persist();
  }

  Future<void> _openDeck(Deck deck) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DeckScreen(
          deck: deck,
          onChanged: (Deck updated) {
            setState(() {
              _decks = _decks
                  .map((Deck item) => item.id == updated.id ? updated : item)
                  .toList();
            });
            _persist();
          },
        ),
      ),
    );
  }

  Future<void> _deleteDeck(Deck deck) async {
    setState(() => _decks = _decks.where((Deck item) => item.id != deck.id).toList());
    await _persist();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('حافظة')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newDeck,
        icon: const Icon(Icons.add),
        label: const Text('مجموعة جديدة'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _decks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'اعمل مجموعة، حط فيها الكروت، والمراجعة تفضل ترجع الكارت اللي مش عارفه لحد ما تعرفه.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: _decks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final Deck deck = _decks[index];
                    return Card(
                      elevation: 0,
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                      child: ListTile(
                        title: Text(deck.name),
                        subtitle: Text('${deck.cards.length} كارت'),
                        trailing: IconButton(
                          tooltip: 'حذف المجموعة',
                          onPressed: () => _deleteDeck(deck),
                          icon: const Icon(Icons.delete_outline),
                        ),
                        onTap: () => _openDeck(deck),
                      ),
                    );
                  },
                ),
    );
  }
}
