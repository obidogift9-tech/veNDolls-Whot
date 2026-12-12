import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const VendollsWhotApp());
}

class WhotCard {
  final String shape;
  final int number;
  WhotCard(this.shape, this.number);
  String get label => '$number $shape';
  bool get isRule => [1, 2, 8, 14, 20].contains(number);
}

class VendollsWhotApp extends StatelessWidget {
  const VendollsWhotApp({super.key});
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double wallet = 1000;
  int stake = 0;
  BannerAd? banner;
  @override
  void initState() {
    super.initState();
    banner = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(onAdFailedToLoad: (ad, _) => ad.dispose()),
    )..load();
  }
  @override
  void dispose() { banner?.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: Image.asset('assets/board.png', fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0B3D2E)))),
        SafeArea(child: Column(children: [
          const SizedBox(height: 12),
          const Text('veNDolls-Whot', style: TextStyle(color: Color(0xFFFFD700), fontSize: 34, fontWeight: FontWeight.bold)),
          const Text('Real Naija Whot', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 10),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)), child: Column(children: [
            Text('WEBSITE VERSION - REAL MONEY WALLET', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Wallet ₦${wallet.toStringAsFixed(0)}', style: const TextStyle(color: Color(0xFFFFD700), fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              ElevatedButton(onPressed: () => setState(() => wallet += 500), child: const Text('Deposit')),
              const SizedBox(width: 8),
              ElevatedButton(onPressed: () { if (wallet >= 100) setState(() => wallet -= 100); }, child: const Text('Withdraw')),
            ]),
          ])),
          const SizedBox(height: 12),
          const Text('Choose Stake', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [0, 100, 500, 1000].map((s) => Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text(s == 0 ? 'FREE' : '₦$s'), selected: stake == s, onSelected: (_) => setState(() => stake = s)))).toList()),
          const Spacer(),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD700), padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)), onPressed: () async {
            final won = await Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(stake: stake)));
            if (won == true && stake > 0) setState(() => wallet += stake);
            if (won == false && stake > 0) setState(() => wallet -= stake);
          }, child: const Text('TAP TO PLAY NOW', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18))),
          const SizedBox(height: 8),
          const Text('Build 2 Version 2.7', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 8),
          if (banner != null) SizedBox(height: 50, child: AdWidget(ad: banner!)),
        ])),
      ]),
    );
  }
}

class GameScreen extends StatefulWidget {
  final int stake;
  const GameScreen({super.key, required this.stake});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final FlutterTts tts = FlutterTts();
  final AudioPlayer player = AudioPlayer();
  final Random rnd = Random();
  List<WhotCard> playerHand = [];
  List<WhotCard> cpuHand = [];
  List<WhotCard> drawPile = [];
  List<WhotCard> discard = [];
  String currentShape = '';
  int currentNumber = 0;
  bool isPlayerTurn = true;
  int pendingPickTwo = 0;
  String message = 'Your turn - play a card that matches shape or number';
  bool gameOver = false;

  @override
  void initState() { super.initState(); startGame(); }
  @override
  void dispose() { tts.stop(); player.dispose(); super.dispose(); }

  Future<void> speak(String text) async { await tts.setSpeechRate(0.9); await tts.speak(text); }
  Future<void> click() async { try { await player.play(AssetSource('click.mp3')); } catch (_) {} }
  Future<void> dingAndSpeak(String text) async { try { await player.play(AssetSource('ding.mp3')); } catch (_) {} await speak(text); }

  List<WhotCard> buildDeck() {
    final List<WhotCard> deck = [];
    for (final shape in ['Circle', 'Triangle', 'Cross', 'Square']) { for (int n = 1; n <= 14; n++) { deck.add(WhotCard(shape, n)); } }
    for (int n = 1; n <= 8; n++) { deck.add(WhotCard('Star', n)); }
    deck.shuffle(rnd);
    return deck;
  }

  void startGame() {
    final deck = buildDeck();
    playerHand = deck.sublist(0, 4);
    cpuHand = deck.sublist(4, 8);
    drawPile = deck.sublist(8);
    final first = drawPile.removeAt(0);
    discard = [first];
    currentShape = first.shape; currentNumber = first.number;
    message = 'First card: ${first.label}. Your turn';
  }

  bool canPlay(WhotCard c) {
    if (gameOver) return false;
    if (pendingPickTwo > 0) return c.number == 2;
    if (c.number == 20) return true;
    return c.shape == currentShape || c.number == currentNumber;
  }

  void checkLastCard(List<WhotCard> hand, bool isPlayer) {
    if (hand.length == 2) speak('Semi last card');
    if (hand.length == 1) speak('Last card');
  }

  Future<void> playCard(WhotCard c, bool isPlayer) async {
    if (!canPlay(c)) { setState(() => message = 'Cannot play ${c.label} now. Match $currentShape or $currentNumber${pendingPickTwo > 0 ? ' - you must play 2 or draw $pendingPickTwo' : ''}'); return; }
    setState(() {
      if (isPlayer) playerHand.remove(c); else cpuHand.remove(c);
      discard.add(c); currentShape = c.shape; currentNumber = c.number;
    });
    if (isPlayer) { await click(); }
    if ((isPlayer ? playerHand : cpuHand).isEmpty) {
      setState(() { gameOver = true; message = isPlayer ? 'You win!' : 'Computer wins!'; });
      await speak(isPlayer ? 'You win' : 'Computer wins');
      if (isPlayer) Navigator.pop(context, true); else Navigator.pop(context, false);
      return;
    }
    checkLastCard(isPlayer ? playerHand : cpuHand, isPlayer);
    // RULES - obeyed and respected
    if (c.number == 1) {
      await dingAndSpeak('Hold On. Extra turn');
      setState(() => message = '1 Hold On - ${isPlayer ? 'You play' : 'Computer plays'} again right away');
      if (!isPlayer) Future.delayed(const Duration(seconds: 1), cpuTurn);
      return;
    }
    if (c.number == 2) {
      await dingAndSpeak('Pick Two');
      setState(() { pendingPickTwo += 2; message = '2 Pick Two - next player must draw $pendingPickTwo or stack another 2'; });
      passTurn();
      return;
    }
    if (c.number == 8) {
      await dingAndSpeak('Suspension');
      if (c.shape == 'Star') {
        setState(() => message = 'Star 8 Suspension - skips next two players');
      } else {
        setState(() => message = '8 Suspension - next player turn skipped');
      }
      // In 2-player game, skip means opponent loses turn, same player plays again
      if (isPlayer) { setState(() => isPlayerTurn = true); } else { Future.delayed(const Duration(seconds: 1), cpuTurn); }
      return;
    }
    if (c.number == 14) {
      await dingAndSpeak('General Market');
      setState(() => message = '14 General Market - every other player draws one card');
      drawOne(isPlayer ? false : true);
      passTurn();
      return;
    }
    if (c.number == 20) {
      await dingAndSpeak('Whot');
      if (isPlayer) {
        final chosen = await showChooseShape();
        if (chosen != null) setState(() { currentShape = chosen; message = '20 Whot - you called $chosen. Computer must follow $chosen'; });
      } else {
        final shapes = ['Circle', 'Triangle', 'Cross', 'Square', 'Star'];
        String best = shapes[0]; int bestCount = -1;
        for (final s in shapes) { final cnt = cpuHand.where((x) => x.shape == s).length; if (cnt > bestCount) { bestCount = cnt; best = s; } }
        setState(() { currentShape = best; message = '20 Whot - computer called $best. You must follow $best'; });
      }
      passTurn();
      return;
    }
    passTurn();
  }

  Future<String?> showChooseShape() {
    return showDialog<String>(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
      title: const Text('20 Whot - Choose Shape'),
      content: const Text('Next player must match the shape you call'),
      actions: ['Star', 'Circle', 'Triangle', 'Cross', 'Square'].map((s) => TextButton(onPressed: () => Navigator.pop(context, s), child: Text(s))).toList(),
    ));
  }

  void drawOne(bool forPlayer) {
    if (drawPile.isEmpty) return;
    final c = drawPile.removeAt(0);
    setState(() { if (forPlayer) playerHand.add(c); else cpuHand.add(c); });
  }

  void passTurn() {
    setState(() => isPlayerTurn = !isPlayerTurn);
    if (!isPlayerTurn && !gameOver) Future.delayed(const Duration(seconds: 1), cpuTurn);
  }

  Future<void> cpuTurn() async {
    if (gameOver || isPlayerTurn) return;
    await Future.delayed(const Duration(milliseconds: 600));
    if (pendingPickTwo > 0) {
      final two = cpuHand.where((c) => c.number == 2).toList();
      if (two.isNotEmpty) { await playCard(two.first, false); return; }
      setState(() => message = 'Computer has no 2, draws $pendingPickTwo');
      for (int i = 0; i < pendingPickTwo; i++) drawOne(false);
      setState(() => pendingPickTwo = 0);
      setState(() => isPlayerTurn = true);
      return;
    }
    final playable = cpuHand.where((c) => canPlay(c)).toList();
    if (playable.isEmpty) {
      drawOne(false);
      setState(() { message = 'Computer draws one. Your turn'; isPlayerTurn = true; });
      return;
    }
    playable.shuffle(rnd);
    await playCard(playable.first, false);
  }

  void playerDraw() {
    if (!isPlayerTurn || gameOver) return;
    if (pendingPickTwo > 0) {
      setState(() => message = 'You have no 2, you draw $pendingPickTwo');
      for (int i = 0; i < pendingPickTwo; i++) drawOne(true);
      setState(() => pendingPickTwo = 0);
      passTurn();
      return;
    }
    drawOne(true);
    setState(() => message = 'You draw one. Computer turn');
    passTurn();
  }

  @override
  Widget build(BuildContext context) {
    final top = discard.isNotEmpty ? discard.last : null;
    return Scaffold(
      backgroundColor: const Color(0xFF0B3D2E),
      appBar: AppBar(title: Text('Stake ₦${widget.stake} - ${isPlayerTurn ? 'Your Turn' : 'Computer Turn'}'), backgroundColor: Colors.black87),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(8), child: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
        Text('Computer cards: ${cpuHand.length}  |  Market: ${drawPile.length}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          GestureDetector(onTap: playerDraw, child: Container(width: 70, height: 100, decoration: BoxDecoration(color: Colors.blueGrey, borderRadius: BorderRadius.circular(8)), alignment: Alignment.center, child: const Text('MARKET\nDraw', textAlign: TextAlign.center, style: TextStyle(color: Colors.white)))),
          const SizedBox(width: 16),
          Container(width: 70, height: 100, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)), alignment: Alignment.center, child: Text(top == null ? '' : '${top.number}\n${top.shape}\nMust follow:\n$currentShape / $currentNumber', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold))),
        ]),
        if (pendingPickTwo > 0) Padding(padding: const EdgeInsets.all(8), child: Text('PICK TWO PENDING: Draw $pendingPickTwo or play a 2 to stack', style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold))),
        const Spacer(),
        const Text('Your cards - tap to play', style: TextStyle(color: Colors.white)),
        const SizedBox(height: 8),
        SizedBox(height: 120, child: ListView(scrollDirection: Axis.horizontal, children: playerHand.map((c) => GestureDetector(onTap: () { if (isPlayerTurn) playCard(c, true); }, child: Container(width: 70, margin: const EdgeInsets.all(4), decoration: BoxDecoration(color: canPlay(c) && isPlayerTurn ? Colors.white : Colors.white70, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.isRule ? Colors.amber : Colors.black)), alignment: Alignment.center, child: Text('${c.number}\n${c.shape}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold))))).toList())),
        const SizedBox(height: 16),
      ]),
    );
  }
}
