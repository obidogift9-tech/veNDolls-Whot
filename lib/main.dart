import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const VendollsWhotApp());
}

class WhotCard {
  final int number;
  final String suit;
  const WhotCard(this.number, this.suit);
  bool get isWhot => number == 20;
  String get label => isWhot ? 'WHOT 20' : '$number $suit';
}

class VendollsWhotApp extends StatelessWidget {
  const VendollsWhotApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'veNDolls-Whot',
      theme: ThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int wallet = 1000;
  int stake = 0;
  BannerAd? ad;
  @override
  void initState() {
    super.initState();
    ad = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(onAdLoaded: (_) => setState(() {})),
    )..load();
  }
  @override
  void dispose() { ad?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/board.png', fit: BoxFit.cover),
          Container(color: Colors.black.withOpacity(0.25)),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),
                const Text('veNDolls-Whot', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFFFFD700))),
                const Text('Real Naija Whot', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 10),
                const Text('WEBSITE VERSION - REAL MONEY WALLET', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                Text('Wallet ₦$wallet', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.yellow)),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  ElevatedButton(onPressed: () => setState(() => wallet += 1000), child: const Text('Deposit')),
                  const SizedBox(width: 12),
                  ElevatedButton(onPressed: () => setState(() => wallet = max(0, wallet - 100)), child: const Text('Withdraw')),
                ]),
                const SizedBox(height: 12),
                const Text('Choose Stake', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                Wrap(spacing: 8, children: [0, 100, 500, 1000].map((s) => ChoiceChip(
                  label: Text(s == 0 ? 'FREE' : '₦$s'),
                  selected: stake == s,
                  onSelected: (_) => setState(() => stake = s),
                )).toList()),
                const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(stake: stake, onWin: (w) => setState(() => wallet += w)))),
                  child: const Text('TAP TO PLAY NOW', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 8),
                const Text('Build 2 Version 2.7', style: TextStyle(color: Colors.white70)),
                if (ad != null) SizedBox(height: 50, child: AdWidget(ad: ad!)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final int stake; final Function(int) onWin;
  const GameScreen({super.key, required this.stake, required this.onWin});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final AudioPlayer player = AudioPlayer();
  final FlutterTts tts = FlutterTts();
  List<WhotCard> deck = [];
  List<WhotCard> playerHand = [];
  List<WhotCard> compHand = [];
  WhotCard top = const WhotCard(1, 'Circle');
  String currentSuit = 'Circle';
  int currentNumber = 1;
  int pendingDraw = 0;
  bool playerTurn = true;
  bool gameOver = false;
  String message = 'Your turn';
  String? pending20By;

  @override
  void initState() { super.initState(); startGame(); }
  void startGame() {
    deck = [];
    for (var suit in ['Circle', 'Triangle', 'Cross', 'Square', 'Star']) {
      for (int n = 1; n <= 14; n++) { if (n == 6 || n == 9) continue; deck.add(WhotCard(n, suit)); }
    }
    for (int i = 0; i < 5; i++) deck.add(const WhotCard(20, 'Whot'));
    deck.shuffle();
    playerHand = [for (int i = 0; i < 4; i++) deck.removeLast()];
    compHand = [for (int i = 0; i < 4; i++) deck.removeLast()];
    top = deck.removeLast();
    while (top.number == 20 || top.number == 2 || top.number == 1 || top.number == 8 || top.number == 14) { deck.insert(0, top); deck.shuffle(); top = deck.removeLast(); }
    currentSuit = top.suit; currentNumber = top.number;
    message = 'First card: ${top.label}. Your turn';
    if (playerHand.length == 2) message += ' - Semi last card';
  }

  Color suitColor(String s) {
    if (s == 'Circle') return Colors.blue;
    if (s == 'Triangle') return Colors.green;
    if (s == 'Cross') return Colors.black87;
    if (s == 'Square') return Colors.orange;
    if (s == 'Star') return Colors.red;
    return Colors.purple;
  }
  String suitSymbol(String s) {
    if (s == 'Circle') return '●';
    if (s == 'Triangle') return '▲';
    if (s == 'Cross') return '✚';
    if (s == 'Square') return '■';
    if (s == 'Star') return '★';
    return '★';
  }
  Future<void> ruleSound(String text) async {
    try { await player.play(AssetSource('sounds/ding.mp3')); } catch (_) {}
    try { await tts.setSpeechRate(0.9); await tts.speak(text); } catch (_) {}
  }
  Future<void> clickSound() async {
    try { await player.play(AssetSource('sounds/click.mp3')); } catch (_) {}
  }
  bool canPlay(WhotCard c) {
    if (pendingDraw > 0) return c.number == 2;
    if (c.isWhot) return true;
    return c.suit == currentSuit || c.number == currentNumber;
  }
  void warn() {
    if (playerHand.length == 2) { setState(() => message = 'Semi last card - 2 cards left'); }
    if (playerHand.length == 1) { setState(() => message = 'Last card - 1 card left'); }
  }
  void checkWin() {
    if (playerHand.isEmpty) { gameOver = true; message = 'You win!'; widget.onWin(widget.stake); ruleSound('You win'); }
    if (compHand.isEmpty) { gameOver = true; message = 'Computer wins'; ruleSound('Computer wins'); }
  }
  void applyRule(WhotCard c, bool byPlayer) {
    if (c.number == 1) {
      message = 'Hold On - play again';
      ruleSound('Hold On, play again');
      if (byPlayer) { playerTurn = true; } else { playerTurn = false; Future.delayed(const Duration(seconds: 1), computerTurn); }
      return;
    }
    if (c.number == 2) {
      pendingDraw += 2;
      message = 'Pick Two - next player must pick $pendingDraw or play 2';
      ruleSound('Pick Two');
      playerTurn = !byPlayer;
      if (!playerTurn) Future.delayed(const Duration(seconds: 1), computerTurn);
      return;
    }
    if (c.number == 8) {
      message = c.suit == 'Star' ? 'Suspension - Star 8 skips two' : 'Suspension - skip next player';
      ruleSound('Suspension');
      if (byPlayer) { playerTurn = true; } else { playerTurn = false; Future.delayed(const Duration(seconds: 1), computerTurn); }
      return;
    }
    if (c.number == 14) {
      message = 'General Market - every other player draws one';
      ruleSound('General Market');
      if (byPlayer) { if (deck.isNotEmpty) compHand.add(deck.removeLast()); playerTurn = false; Future.delayed(const Duration(seconds: 1), computerTurn); }
      else { if (deck.isNotEmpty) playerHand.add(deck.removeLast()); playerTurn = true; }
      return;
    }
    if (c.isWhot) {
      if (byPlayer) { pending20By = 'player'; chooseSuit(); return; }
      else { currentSuit = ['Circle', 'Triangle', 'Cross', 'Square', 'Star'][Random().nextInt(5)]; message = 'Whot - Computer calls $currentSuit'; ruleSound('Whot, computer calls $currentSuit'); playerTurn = true; return; }
    }
    playerTurn = !byPlayer;
    if (!playerTurn) Future.delayed(const Duration(seconds: 1), computerTurn);
  }
  void chooseSuit() {
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
      title: const Text('WHOT - Choose Shape'),
      content: Column(mainAxisSize: MainAxisSize.min, children: ['Circle', 'Triangle', 'Cross', 'Square', 'Star'].map((s) => ListTile(
        leading: Text(suitSymbol(s), style: TextStyle(fontSize: 28, color: suitColor(s))),
        title: Text(s),
        onTap: () { currentSuit = s; message = 'Whot - You called $s'; ruleSound('Whot, you called $s'); Navigator.pop(context); setState(() { playerTurn = false; }); Future.delayed(const Duration(seconds: 1), computerTurn); },
      )).toList()),
    ));
  }
  void playCard(WhotCard c) {
    if (!playerTurn || gameOver) return;
    if (!canPlay(c)) { setState(() => message = pendingDraw > 0 ? 'You must play 2 or draw $pendingDraw' : 'Follow $currentSuit or $currentNumber'); return; }
    clickSound();
    setState(() { playerHand.remove(c); top = c; currentNumber = c.number; if (!c.isWhot) currentSuit = c.suit; if (c.number == 2) {} else if (pendingDraw > 0 && c.number != 2) {} });
    if (c.number != 2) pendingDraw = 0;
    warn(); checkWin(); if (gameOver) { setState(() {}); return; }
    applyRule(c, true);
    setState(() {});
  }
  void drawCard() {
    if (!playerTurn || gameOver) return;
    clickSound();
    setState(() {
      if (pendingDraw > 0) { for (int i = 0; i < pendingDraw && deck.isNotEmpty; i++) playerHand.add(deck.removeLast()); message = 'You draw $pendingDraw'; pendingDraw = 0; }
      else { if (deck.isNotEmpty) playerHand.add(deck.removeLast()); message = 'You draw one'; }
      playerTurn = false;
    });
    Future.delayed(const Duration(seconds: 1), computerTurn);
  }
  void computerTurn() {
    if (gameOver || playerTurn) return;
    WhotCard? pick;
    for (var c in compHand) { if (canPlay(c)) { pick = c; break; } }
    if (pick == null) {
      setState(() {
        if (pendingDraw > 0) { for (int i = 0; i < pendingDraw && deck.isNotEmpty; i++) compHand.add(deck.removeLast()); message = 'Computer draws $pendingDraw'; pendingDraw = 0; }
        else { if (deck.isNotEmpty) compHand.add(deck.removeLast()); message = 'Computer draws one'; }
        playerTurn = true;
      });
      return;
    }
    setState(() { compHand.remove(pick); top = pick!; currentNumber = pick.number; if (!pick.isWhot) currentSuit = pick.suit; if (pick.number != 2) pendingDraw = 0; });
    if (compHand.length == 2) message = 'Computer: Semi last card';
    if (compHand.length == 1) message = 'Computer: Last card';
    checkWin(); if (gameOver) { setState(() {}); return; }
    applyRule(pick, false);
    setState(() {});
  }
  Widget cardWidget(WhotCard c, {bool playable = false, VoidCallback? onTap}) {
    final col = c.isWhot ? Colors.black87 : suitColor(c.suit);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72, height: 104,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: playable ? Colors.yellow : Colors.black26, width: playable ? 3 : 1), boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 4)]),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(c.isWhot ? 'WHOT' : suitSymbol(c.suit), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: col)),
          Text(c.isWhot ? '20' : '${c.number}', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: col)),
          Text(c.isWhot ? '★' : suitSymbol(c.suit), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: col)),
          Text(c.isWhot ? 'WHOT' : c.suit, style: const TextStyle(fontSize: 10, color: Colors.black87)),
        ]),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B3D2E),
      appBar: AppBar(title: Text('Stake ₦${widget.stake} - ${playerTurn ? 'Your Turn' : 'Computer Turn'}'), backgroundColor: Colors.black87),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(10), child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        Text('Computer cards: ${compHand.length} | Market: ${deck.length} | Must follow: $currentSuit / $currentNumber${pendingDraw > 0 ? ' | Pick $pendingDraw' : ''}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          GestureDetector(onTap: drawCard, child: Container(width: 72, height: 104, decoration: BoxDecoration(color: Colors.blueGrey, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white)), alignment: Alignment.center, child: const Text('MARKET\nDraw', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
          const SizedBox(width: 16),
          cardWidget(top),
        ]),
        const Spacer(),
        const Text('Your cards - tap to play', style: TextStyle(color: Colors.white)),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: playerHand.map((c) => cardWidget(c, playable: playerTurn && canPlay(c), onTap: () => playCard(c))).toList())),
        const SizedBox(height: 16),
        if (gameOver) ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Dashboard')),
        const SizedBox(height: 12),
      ]),
    );
  }
}
