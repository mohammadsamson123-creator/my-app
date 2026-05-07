import 'database_helper.dart';
import 'dart:math';
import 'package:flutter/material.dart';

class ProgressTracker {
  static final ProgressTracker _instance = ProgressTracker._internal();

  factory ProgressTracker() => _instance;

  ProgressTracker._internal();

  int totalCorrect = 0;
  int totalCardsAttempted = 0;

  void addResult(int correct, int total) {
    totalCorrect += correct;
    totalCardsAttempted += total;
  }

  double get accuracy {
    if (totalCardsAttempted == 0) return 0.0;
    return totalCorrect / totalCardsAttempted;
  }
}

void main() {
  runApp(FlashStudyApp());
}

class FlashStudyApp extends StatelessWidget {
  const FlashStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FlashStudy',
      // Defined a consistent Purple Theme
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(
          0xFFF3E5F5,
        ), // Very light purple bg
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    HomeScreen(),
    DeckScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        // Navigation colors
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.deepPurple.withOpacity(0.5),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Decks"),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Stats"),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keep background transparent to use the theme's scaffoldBackgroundColor
      backgroundColor: Colors.transparent,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.menu_book, size: 100, color: Colors.deepPurple),
              const SizedBox(height: 20),
              const Text(
                "Welcome to FlashStudy",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple, // Explicit color for visibility
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DeckScreen()),
                  );
                },
                child: const Text("Start Studying"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// DeckScreen allows users to manage their flashcard decks
class DeckScreen extends StatefulWidget {
  const DeckScreen({super.key});

  @override
  State<DeckScreen> createState() => _DeckScreenState();
}

class _DeckScreenState extends State<DeckScreen> {
  List<Map<String, dynamic>> decks = [];

  @override
  void initState() {
    super.initState();
    loadDecks();
  }

  void loadDecks() async {
    final data = await DatabaseHelper.instance.getDecks();
    setState(() {
      decks = data;
    });
  }

  void addDeckDialog() {
    TextEditingController title = TextEditingController();
    TextEditingController desc = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Deck"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: desc,
              decoration: const InputDecoration(labelText: "Description"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await DatabaseHelper.instance.createDeck(title.text, desc.text);
              Navigator.pop(context);
              loadDecks();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  //  Deck Dialog
  void editDeckDialog(Map<String, dynamic> deck) {
    TextEditingController title = TextEditingController(text: deck['title']);
    TextEditingController desc = TextEditingController(
      text: deck['description'],
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Deck"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: desc,
              decoration: const InputDecoration(labelText: "Description"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await DatabaseHelper.instance.updateDeck(
                deck['id'],
                title.text,
                desc.text,
              );
              Navigator.pop(context);
              loadDecks();
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Decks"),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: addDeckDialog),
        ],
      ),
      body: ListView.builder(
        itemCount: decks.length,
        itemBuilder: (context, index) {
          final deck = decks[index];

          return ListTile(
            leading: const Icon(Icons.folder, color: Colors.deepPurple),
            title: Text(deck['title']),
            subtitle: Text(deck['description']),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FlashcardScreen(deckId: deck['id']),
                ),
              );
            },

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => editDeckDialog(deck),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    await DatabaseHelper.instance.deleteDeck(deck['id']);
                    loadDecks();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class FlashcardScreen extends StatefulWidget {
  final int? deckId;

  const FlashcardScreen({super.key, this.deckId});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  List<Map<String, dynamic>> cards = [];

  int currentIndex = 0;
  bool showAnswer = false;
  int correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    loadCards();
  }

  void loadCards() async {
    if (widget.deckId != null) {
      final data = await DatabaseHelper.instance.getCards(widget.deckId!);
      setState(() {
        cards = data;
      });
    }
  }

  void addCardDialog() {
    if (widget.deckId == null) return;

    TextEditingController q = TextEditingController();
    TextEditingController a = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Card"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: q,
              decoration: const InputDecoration(labelText: "Question"),
            ),
            TextField(
              controller: a,
              decoration: const InputDecoration(labelText: "Answer"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await DatabaseHelper.instance.createCard(
                widget.deckId!,
                q.text,
                a.text,
              );
              Navigator.pop(context);
              loadCards();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void editCardDialog(Map<String, dynamic> card) {
    TextEditingController q = TextEditingController(text: card['question']);
    TextEditingController a = TextEditingController(text: card['answer']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit Card"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: q,
              decoration: InputDecoration(labelText: "Question"),
            ),
            TextField(
              controller: a,
              decoration: InputDecoration(labelText: "Answer"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await DatabaseHelper.instance.updateCard(
                card['id'],
                q.text,
                a.text,
              );
              Navigator.pop(context);
              loadCards();
            },
            child: Text("Update"),
          ),
        ],
      ),
    );
  }

  void deleteCard(int id) async {
    await DatabaseHelper.instance.deleteCard(id);
    loadCards();
  }

  void nextCard(bool correct) {
    if (correct) correctAnswers++;

    if (currentIndex < cards.length - 1) {
      setState(() {
        currentIndex++;
        showAnswer = false;
      });
    } else {
      ProgressTracker().addResult(correctAnswers, cards.length);

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Session Complete"),
          content: Text("You got $correctAnswers / ${cards.length} correct!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text("Finish"),
            ),
          ],
        ),
      );
    }
  }

  void shuffleCards() {
    setState(() {
      cards.shuffle(Random());
      currentIndex = 0;
      showAnswer = false;
      correctAnswers = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    double progress = cards.isEmpty ? 0 : (currentIndex / cards.length);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Study Mode"),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: addCardDialog),
          IconButton(icon: const Icon(Icons.shuffle), onPressed: shuffleCards),
        ],
      ),
      body: cards.isEmpty
          ? const Center(child: Text("No cards yet"))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.deepPurple.withOpacity(0.2),
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          showAnswer = !showAnswer;
                        });
                      },
                      child: Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              showAnswer
                                  ? cards[currentIndex]["answer"]
                                  : cards[currentIndex]["question"],
                              style: const TextStyle(
                                fontSize: 24,
                                color: Colors.deepPurple,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (showAnswer)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                          ),
                          onPressed: () => nextCard(false),
                          child: const Text("Wrong"),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          onPressed: () => nextCard(true),
                          child: const Text("Correct"),
                        ),
                      ],
                    )
                  else
                    const Text(
                      "Tap card to see answer",
                      style: TextStyle(color: Colors.deepPurple),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.orange),
                        onPressed: () => editCardDialog(cards[currentIndex]),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          deleteCard(cards[currentIndex]['id']);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Statistics")),
      body: const Center(
        child: Text(
          "Progress Tracking Coming Soon",
          style: TextStyle(fontSize: 18, color: Colors.deepPurple),
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        children: [
          SwitchListTile(
            activeThumbColor: Colors.deepPurple,
            title: const Text("Shuffle Cards"),
            value: true,
            onChanged: (value) {},
          ),
        ],
      ),
    );
  }
}
