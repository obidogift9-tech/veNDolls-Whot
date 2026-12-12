import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'veNDolls-Whot',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const HomeScreen(),
    );
  }
}

class WhotCard {
  final String suit;
  final int number;
  final bool isWhot;
  WhotCard(this.suit, this.number, {this.isWhot = false});
}

List<WhotCard> buildDeck() {
  List<WhotCard> deck = [];
  List<String> suits = ['Circle', 'Triangle', 'Square', 'Star'];
  for (var s in suits) {
    for (int n = 1; n <= 14; n++) {
      deck.add(WhotCard(s, n));
    }
  }
  for (int i = 0; i < 8; i++) {
    deck.add(WhotCard('Whot', 20, isWhot: true));
  }
  deck.shuffle();
  return deck;
}

Color suitColor(String suit) {
  if (suit == 'Circle') return Colors.red;
  if (suit == 'Triangle') return Colors.blue;
  if (suit == 'Square') return Colors.green;
  if (suit == 'Star') return Colors.orange;
  return Colors.purple;
}

String suitShape(String suit) {
  if (suit == 'Circle') return '●';
  if (suit == 'Triangle') return '▲';
  if (suit == 'Square') return '■';
  if (suit == 'Star') return '★';
  if (suit == 'Whot') return 'W';
  return '●';
}

// ===== SOUND + VOICE COMBINED - ONLY FOR RULES CARDS =====
final FlutterTts tts = FlutterTts();

Future<void> playRuleSound() async {
  HapticFeedback.heavyImpact();
  try {
    final p = AudioPlayer();
    await p.play(UrlSource('https://actions.google.com/sounds/v1/alarms/beep_short.ogg'));
  } catch (e) {
    SystemSound.play(SystemSoundType.alert);
  }
}

Future<void> speak(String text) async {
  try {
    await tts.setLanguage('en-NG');
    await tts.setPitch(1.0);
    await tts.setSpeechRate(0.5);
    await tts.setVolume(1.0);
    await tts.speak(text);
  } catch (e) {
    try {
      await tts.setLanguage('en-US');
      await tts.speak(text);
    } catch (_) {}
  }
}

Future<void> speakRule(String text) async {
  await playRuleSound();
  await Future.delayed(const Duration(milliseconds: 300));
  await speak(text);
}

String talkForCard(WhotCard c) {
  if (c.isWhot) return 'Whot! Choose Shape';
  if (c.number == 1) return 'Hold On';
  if (c.number == 2) return 'Pick Two';
  if (c.number == 8) return 'Suspension';
  if (c.number == 14) return 'General Market';
  return '';
}

Future<void> playClick() async {
  HapticFeedback.heavyImpact();
  try {
    final p = AudioPlayer();
    await p.play(UrlSource('https://actions.google.com/sounds/v1/ui/click.ogg'));
  } catch (e) {
    SystemSound.play(SystemSoundType.click);
  }
}

Future<void> playPick() async {
  HapticFeedback.mediumImpact();
  try {
    final p = AudioPlayer();
    await p.play(UrlSource('https://actions.google.com/sounds/v1/ui/click.ogg'));
  } catch (e) {
    SystemSound.play(SystemSoundType.click);
  }
}

Future<void> playWin() async {
  HapticFeedback.heavyImpact();
  try {
    final p = AudioPlayer();
    await p.play(UrlSource('https://actions.google.com/sounds/v1/cartoon/cheer.ogg'));
  } catch (e) {
    SystemSound.play(SystemSoundType.alert);
  }
}

void playLose() {
  HapticFeedback.heavyImpact();
  SystemSound.play(SystemSoundType.alert);
}

void checkLastCardWarning(int count, bool isYou) {
  if (count == 2) {
    speakRule(isYou ? 'Semi last card' : 'Computer semi last card');
  } else if (count == 1) {
    speakRule(isYou ? 'Last card' : 'Computer last card');
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double wallet = 1000;
  BannerAd? banner;
  bool bannerLoaded = false;
  int wins = 0;
  List<String> history = [];
  int selectedStake = 0;

  @override
  void initState() {
    super.initState();
    banner = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => bannerLoaded = true),
        onAdFailedToLoad: (_, __) => setState(() => bannerLoaded = false),
      ),
    )..load();
  }

  @override
  void dispose() {
    banner?.dispose();
    super.dispose();
  }

  void openGame() {
    playClick();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          stake: selectedStake,
          onGameEnd: (youWon) {
            setState(() {
              if (youWon) {
                wins++;
                playWin();
                if (selectedStake > 0) wallet += selectedStake;
                history.insert(0, 'You won - Stake $selectedStake');
              } else {
                playLose();
                if (selectedStake > 0) wallet -= selectedStake;
                history.insert(0, 'Computer won - Stake $selectedStake');
              }
            });
          },
        ),
      ),
    );
  }

  void showDeposit() {
    playClick();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Deposit'),
        content: const Text('Deposit will be connected to Paystack on website version. For now wallet is demo balance.'),
        actions: [TextButton(onPressed: () { playClick(); Navigator.pop(context); }, child: const Text('OK'))],
      ),
    );
  }

  void showWithdraw() {
    playClick();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Withdraw'),
        content: Text('Withdraw ₦${wallet.toInt()} will be connected to Paystack on website version.'),
        actions: [TextButton(onPressed: () { playClick(); Navigator.pop(context); }, child: const Text('OK'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // ===== DASHBOARD BANNER - SAME AS APP ICON =====
                  Container(
                    height: 220,
                    width: double.infinity,
                    decoration: BoxDecoration(border: Border.all(color: Colors.amber, width: 3)),
                    child: Image.asset(
                      'assets/board.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.green[900],
                        child: const Center(child: Text('veNDolls-Whot', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, color: Colors.amber, fontWeight: FontWeight.bold))),
                      ),
                    ),
                  ),
                  const Text('veNDolls-Whot', style: TextStyle(color: Colors.amber, fontSize: 32, fontWeight: FontWeight.bold)),
                  const Text('Real Naija Whot - 64 Cards', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  const SizedBox(height: 12),
                  Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Wallet', style: TextStyle(color: Colors.white70)),
                          Text('₦${wallet.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                        ])),
                        ElevatedButton(onPressed: showDeposit, style: ElevatedButton.styleFrom(backgroundColor: Colors.green), child: const Text('Deposit')),
                        const SizedBox(width: 8),
                        ElevatedButton(onPressed: showWithdraw, style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), child: const Text('Withdraw', style: TextStyle(color: Colors.black))),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [_stakeChip('FREE', 0), _stakeChip('₦100', 100), _stakeChip('₦500', 500), _stakeChip('₦1000', 1000)],
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: openGame,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                        child: const Text('TAP TO PLAY NOW', style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('Leaderboard', style: TextStyle(color: Colors.white, fontSize: 22)),
                  Text('1. You - $wins Wins', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  const Text('History', style: TextStyle(color: Colors.white, fontSize: 22)),
                  Text(history.isEmpty ? 'No games yet' : history.join('\n'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  const Text('WEBSITE VERSION - REAL MONEY WALLET', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                  const Text('Build 2 Version 2.7', style: TextStyle(color: Colors.white54)),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          if (bannerLoaded && banner != null)
            SizedBox(height: 50, child: AdWidget(ad: banner!))
          else
            Container(height: 50, color: Colors.white, child: const Center(child: Text('ADMOB TEST AD HERE', style: TextStyle(fontWeight: FontWeight.bold)))),
        ],
      ),
    );
  }

  Widget _stakeChip(String label, int value) {
    bool sel = selectedStake == value;
    return GestureDetector(
      onTap: () { playClick(); setState(() => selectedStake = value); },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: sel ? Colors.amber : Colors.white24, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: TextStyle(color: sel ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final int stake;
  final Function(bool) onGameEnd;
  const GameScreen({super.key, required this.stake, required this.onGameEnd});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<WhotCard> deck;
  List<WhotCard> myCards = [];
  List<WhotCard> compCards = [];
  late WhotCard topCard;
  String chosenShape = '';
  String message = 'Your turn - Tap a card';
  int wins = 0;
  bool gameOver = false;

  @override
  void initState() {
    super.initState();
    startGame();
  }

  void startGame() {
    deck = buildDeck();
    myCards = deck.sublist(0, 5);
    compCards = deck.sublist(5, 10);
    deck = deck.sublist(10);
    topCard = deck.removeAt(0);
    chosenShape = '';
    message = 'Your turn - Tap a card';
    gameOver = false;
    setState(() {});
  }

  bool canPlay(WhotCard card) {
    if (card.isWhot) return true;
    if (topCard.isWhot) {
      if (chosenShape.isEmpty) return true;
      return card.suit == chosenShape;
    }
    return card.suit == topCard.suit || card.number == topCard.number;
  }

  void tryPlayCard(int index) {
    if (gameOver) return;
    var card = myCards[index];
    if (!canPlay(card)) {
      playPick();
      setState(() => message = 'Cannot play ${card.suit} ${card.number}. Tap PICK or matching card.');
      return;
    }
    if (card.isWhot) {
      playClick();
      showChooseShape(index);
      return;
    }
    doPlayCard(index, '');
  }

  void showChooseShape(int cardIndex) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('You played 20 - Choose Shape'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(context); doPlayCard(cardIndex, 'Star'); }, child: const Text('⭐ Star'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(context); doPlayCard(cardIndex, 'Circle'); }, child: const Text('🔴 Circle'))),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(context); doPlayCard(cardIndex, 'Triangle'); }, child: const Text('🔺 Triangle'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(context); doPlayCard(cardIndex, 'Square'); }, child: const Text('🟦 Square'))),
              ]),
            ],
          ),
        );
      },
    );
  }

  void doPlayCard(int index, String shapeChoice) {
    playClick();
    var card = myCards.removeAt(index);
    topCard = card;
    String talk = talkForCard(card);
    if (talk.isNotEmpty) speakRule(talk);
    if (card.isWhot) {
      chosenShape = shapeChoice;
      message = 'You chose $shapeChoice - Computer turn...';
    } else {
      chosenShape = '';
      message = 'Computer turn...';
    }
    setState(() {});
    checkLastCardWarning(myCards.length, true);
    if (myCards.isEmpty) {
      endGame(true);
      return;
    }
    if (card.number == 1 || card.number == 8) {
      setState(() => message = '${talkForCard(card)} - Computer miss turn, play again');
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!gameOver) setState(() => message = 'Your turn again - Play');
      });
      return;
    }
    if (card.number == 2) {
      for (int i = 0; i < 2 && deck.isNotEmpty; i++) { compCards.add(deck.removeAt(0)); }
      setState(() => message = 'Pick Two - Computer picked 2 cards - Your turn again');
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!gameOver) setState(() => message = 'Your turn again - Play');
      });
      return;
    }
    if (card.number == 14) {
      if (deck.isNotEmpty) compCards.add(deck.removeAt(0));
      setState(() => message = 'General Market - Computer picked 1 card');
    }
    Future.delayed(const Duration(milliseconds: 900), computerTurn);
  }

  void computerTurn() {
    if (gameOver) return;
    int found = -1;
    for (int i = 0; i < compCards.length; i++) {
      if (canPlay(compCards[i])) { found = i; break; }
    }
    if (found == -1) {
      if (deck.isNotEmpty) compCards.add(deck.removeAt(0));
      setState(() => message = 'Computer PICKED - Your turn');
      return;
    }
    var card = compCards.removeAt(found);
    topCard = card;
    playPick();
    String talk = talkForCard(card);
    if (talk.isNotEmpty) speakRule(talk);
    if (card.isWhot) {
      String best = 'Star';
      int bestCount = -1;
      for (var s in ['Circle', 'Triangle', 'Square', 'Star']) {
        int c = compCards.where((e) => e.suit == s).length;
        if (c > bestCount) { bestCount = c; best = s; }
      }
      chosenShape = best;
      setState(() => message = 'Computer played 20 - Computer chose $best - Your turn');
    } else {
      chosenShape = '';
      setState(() => message = 'Computer played ${card.suit} ${card.number} - Your turn');
    }
    checkLastCardWarning(compCards.length, false);
    if (compCards.isEmpty) {
      endGame(false);
      return;
    }
    if (card.number == 1 || card.number == 8) {
      setState(() => message = '${talkForCard(card)} - You miss turn, Computer plays again');
      Future.delayed(const Duration(milliseconds: 1200), computerTurn);
      return;
    }
    if (card.number == 2) {
      for (int i = 0; i < 2 && deck.isNotEmpty; i++) { myCards.add(deck.removeAt(0)); }
      setState(() => message = 'Pick Two - You picked 2 cards');
      Future.delayed(const Duration(milliseconds: 1200), computerTurn);
      return;
    }
    if (card.number == 14) {
      if (deck.isNotEmpty) myCards.add(deck.removeAt(0));
      setState(() => message = 'General Market - You picked 1 card - Your turn');
    }
  }

  void pickCard() {
    if (gameOver) return;
    playPick();
    if (deck.isEmpty) {
      setState(() => message = 'No more cards - Tap NEW GAME');
      return;
    }
    setState(() {
      myCards.add(deck.removeAt(0));
      message = 'You PICKED - Tap a matching card';
    });
    Future.delayed(const Duration(milliseconds: 600), computerTurn);
  }

  void endGame(bool youWon) {
    gameOver = true;
    if (youWon) {
      playWin();
      wins++;
      setState(() => message = '🎉 YOU WIN! Tap NEW GAME');
    } else {
      playLose();
      setState(() => message = 'Computer wins. Tap NEW GAME');
    }
    widget.onGameEnd(youWon);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[800],
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('veNDolls-Whot', style: TextStyle(color: Colors.amber)),
        actions: [TextButton(onPressed: () { playClick(); startGame(); }, child: const Text('NEW GAME', style: TextStyle(color: Colors.amber)))],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          const Text('Computer', style: TextStyle(color: Colors.white, fontSize: 18)),
          SizedBox(height: 90, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: compCards.length, itemBuilder: (_, i) => _backCard())),
          const SizedBox(height: 16),
          const Text('TOP CARD', style: TextStyle(color: Colors.white70)),
          _frontCard(topCard, null),
          if (topCard.isWhot && chosenShape.isNotEmpty)
            Padding(padding: const EdgeInsets.only(top: 6), child: Text('Chosen: $chosenShape ${suitShape(chosenShape)}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16))),
          const SizedBox(height: 10),
          Container(margin: const EdgeInsets.symmetric(horizontal: 12), padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)), child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16))),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: pickCard, style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Padding(padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10), child: Text('PICK', style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)))),
          const SizedBox(height: 12),
          const Text('Your Cards - Tap to play', style: TextStyle(color: Colors.white)),
          Expanded(child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [for (int i = 0; i < myCards.length; i++) _frontCard(myCards[i], i)]))),
          Text('Wins: $wins', style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _backCard() {
    return Container(width: 60, height: 80, margin: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.purple, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.amber, width: 2)), child: const Center(child: Text('W', style: TextStyle(color: Colors.white, fontSize: 28))));
  }

  Widget _frontCard(WhotCard card, int? index) {
    bool playable = index == null ? false : canPlay(card);
    return GestureDetector(
      onTap: index == null ? null : () => tryPlayCard(index),
      child: Container(
        width: 75, height: 105,
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber, width: 3), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 6)]),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${card.number}', style: TextStyle(color: suitColor(card.suit), fontSize: 18, fontWeight: FontWeight.bold)),
            Text(suitShape(card.suit), style: TextStyle(color: suitColor(card.suit), fontSize: 32)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(10)), child: Text(card.suit, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}
