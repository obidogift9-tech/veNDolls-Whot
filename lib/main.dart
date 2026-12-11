import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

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

// ---------- CARD MODEL ----------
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

// ---------- SOUND ----------
void playClick() {
  SystemSound.play(SystemSoundType.alert);
  HapticFeedback.lightImpact();
}

void playWin() {
  SystemSound.play(SystemSoundType.alert);
  HapticFeedback.mediumImpact();
}

// ---------- HOME ----------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double wallet = 1000;
  BannerAd? banner;
  bool bannerLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    banner = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() => bannerLoaded = true);
        },
        onAdFailedToLoad: (_, __) {
          setState(() => bannerLoaded = false);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    banner?.dispose();
    super.dispose();
  }

  Widget adBox() {
    if (bannerLoaded && banner != null) {
      return Container(
        width: double.infinity,
        height: 60,
        color: Colors.white,
        alignment: Alignment.center,
        child: AdWidget(ad: banner!),
      );
    }
    return Container(
      width: double.infinity,
      height: 60,
      color: Colors.white,
      alignment: Alignment.center,
      child: const Text(
        'ADMOB TEST AD HERE',
        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Gold W Cover
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'icon.png',
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    height: 220,
                    color: Colors.amber,
                    alignment: Alignment.center,
                    child: const Text('veNDolls-Whot',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text('veNDolls-Whot',
                  style: TextStyle(color: Colors.amber, fontSize: 26, fontWeight: FontWeight.bold)),
              const Text('Real Naija Whot - 64 Cards',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 12),
              // Wallet
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Wallet', style: TextStyle(color: Colors.white70)),
                      Text('₦${wallet.toInt()}',
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    ]),
                    Row(children: [
                      ElevatedButton(
                        onPressed: () { playClick(); setState(() => wallet += 100); },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text('Deposit'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () { playClick(); if (wallet >= 100) setState(() => wallet -= 100); },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                        child: const Text('Withdraw', style: TextStyle(color: Colors.black)),
                      ),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _chip('FREE', () { playClick(); }),
                  _chip('₦100', () { playClick(); }),
                  _chip('₦500', () { playClick(); }),
                  _chip('₦1000', () { playClick(); }),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      playClick();
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                    child: const Text('TAP TO PLAY NOW',
                        style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Leaderboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              const Text('1. You - 0 Wins', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 10),
              const Text('History', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              const Text('No games yet', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 10),
              const Text('Build 2 Version 2.7', style: TextStyle(color: Colors.white54)),
              const SizedBox(height: 10),
              adBox(),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String t, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ---------- GAME ----------
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<WhotCard> deck;
  late List<WhotCard> hand;
  late List<WhotCard> computer;
  late WhotCard top;
  String msg = 'Your turn - Tap matching card or PICK';
  int wins = 0;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    deck = buildDeck();
    hand = deck.sublist(0, 5);
    computer = deck.sublist(5, 10);
    deck = deck.sublist(10);
    top = deck.removeAt(0);
    msg = 'Your turn - Tap matching card or PICK';
    setState(() {});
  }

  bool canPlay(WhotCard c) {
    if (c.isWhot) return true;
    return c.suit == top.suit || c.number == top.number;
  }

  void playCard(int i) {
    var c = hand[i];
    if (!canPlay(c)) {
      playClick();
      setState(() => msg = 'Cannot play ${c.suit} ${c.number}. Tap PICK or matching card.');
      return;
    }
    playClick();
    setState(() {
      hand.removeAt(i);
      top = c;
      msg = 'You played ${c.suit} ${c.number}';
    });
    if (hand.isEmpty) {
      playWin();
      setState(() { wins++; msg = 'YOU WIN! Tap NEW GAME'; });
      return;
    }
    Future.delayed(const Duration(milliseconds: 700), computerTurn);
  }

  void computerTurn() {
    for (int i = 0; i < computer.length; i++) {
      if (canPlay(computer[i])) {
        setState(() { top = computer.removeAt(i); msg = 'Computer played'; });
        if (computer.isEmpty) {
          setState(() => msg = 'Computer wins. Tap NEW GAME');
        }
        return;
      }
    }
    if (deck.isNotEmpty) {
      setState(() { computer.add(deck.removeAt(0)); msg = 'Computer picked'; });
    }
  }

  void pickCard() {
    playClick();
    if (deck.isEmpty) { setState(() => msg = 'No more cards'); return; }
    setState(() { hand.add(deck.removeAt(0)); msg = 'You picked a card'; });
  }

  Widget cardWidget(WhotCard c, {bool back = false}) {
    if (back) {
      return Container(
        width: 58,
        height: 82,
        decoration: BoxDecoration(
          color: Colors.purple,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.amber, width: 2),
        ),
        alignment: Alignment.center,
        child: const Text('W', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
      );
    }
    return Container(
      width: 58,
      height: 82,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${c.number}', style: TextStyle(color: suitColor(c.suit), fontWeight: FontWeight.bold)),
          Text(suitShape(c.suit), style: TextStyle(color: suitColor(c.suit), fontSize: 28)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(8)),
            child: Text(c.suit, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('veNDolls-Whot'),
        actions: [
          TextButton(
            onPressed: () { playClick(); _newGame(); },
            child: const Text('NEW GAME', style: TextStyle(color: Colors.amber)),
          )
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: Color(0xFF0B6B3A)),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const Text('Computer', style: TextStyle(color: Colors.white)),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: computer.map((c) => Padding(padding: const EdgeInsets.all(3), child: cardWidget(c, back: true))).toList()),
            const SizedBox(height: 14),
            const Text('TOP CARD', style: TextStyle(color: Colors.white70)),
            cardWidget(top),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
              child: Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: pickCard,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow),
              child: const Text('PICK', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
            const Text('Your Cards - Tap to play', style: TextStyle(color: Colors.white)),
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: hand.asMap().entries.map((e) {
                    return Padding(
                      padding: const EdgeInsets.all(4),
                      child: GestureDetector(onTap: () => playCard(e.key), child: cardWidget(e.value)),
                    );
                  }).toList(),
                ),
              ),
            ),
            Text('Wins: $wins', style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}
