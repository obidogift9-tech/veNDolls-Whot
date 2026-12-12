import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:url_launcher/url_launcher.dart';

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
  int wins = 1;
  List<String> history = ['Computer won - Stake 0', 'You won - Stake 0'];
  BannerAd? ad;

  // WHOT PAYSTACK REAL LINKS - NO LUDO LINK HERE
  String paystackDepositLink(int amount) {
    if (amount == 100) return 'https://paystack.shop/pay/whot-deposit-100';
    if (amount == 500) return 'https://paystack.shop/pay/whot-deposit-500';
    if (amount == 1000) return 'https://paystack.shop/pay/whot-deposit-1000';
    if (amount == 5000) return 'https://paystack.shop/pay/whot-deposit-5000';
    return 'https://paystack.shop/pay/whot-deposit-100';
  }

  String paystackWithdrawLink() {
    return 'https://paystack.shop/pay/whot-deposit-100';
  }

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
  void dispose() {
    ad?.dispose();
    super.dispose();
  }

  Future<void> openWebWallet() async {
    final uri = Uri.parse(paystackWithdrawLink());
    await launchUrl(uri, mode: LaunchMode.inAppWebView);
  }

  Future<void> openPaystackDeposit(int amount) async {
    final uri = Uri.parse(paystackDepositLink(amount));
    await launchUrl(uri, mode: LaunchMode.inAppWebView);
  }

  void showDepositSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF222222),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Deposit with Paystack', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text('Choose amount - Paystack go open inside Whot app, no go Ludo app again.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            ListTile(title: const Text('Deposit ₦100', style: TextStyle(color: Colors.white)), trailing: const Icon(Icons.arrow_forward_ios, color: Colors.yellow, size: 16), onTap: () { Navigator.pop(context); openPaystackDeposit(100); }),
            ListTile(title: const Text('Deposit ₦500', style: TextStyle(color: Colors.white)), trailing: const Icon(Icons.arrow_forward_ios, color: Colors.yellow, size: 16), onTap: () { Navigator.pop(context); openPaystackDeposit(500); }),
            ListTile(title: const Text('Deposit ₦1000', style: TextStyle(color: Colors.white)), trailing: const Icon(Icons.arrow_forward_ios, color: Colors.yellow, size: 16), onTap: () { Navigator.pop(context); openPaystackDeposit(1000); }),
            ListTile(title: const Text('Deposit ₦5000', style: TextStyle(color: Colors.white)), trailing: const Icon(Icons.arrow_forward_ios, color: Colors.yellow, size: 16), onTap: () { Navigator.pop(context); openPaystackDeposit(5000); }),
            const SizedBox(height: 8),
            const Text('Secured by Paystack - UCHA VENDOLLS ENTERPRISES', style: TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  List<Widget> historyWidgets() {
    List<Widget> list = [];
    for (int i = history.length - 1; i >= 0; i--) {
      list.add(Text(history[i], style: const TextStyle(color: Colors.white70)));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    Widget adWidget = const SizedBox(height: 1);
    if (ad != null) {
      adWidget = SizedBox(height: 50, child: AdWidget(ad: ad!));
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(6),
                decoration: BoxDecoration(border: Border.all(color: const Color(0xFFFFD700), width: 3)),
                child: Image.asset('assets/board.png', fit: BoxFit.cover),
              ),
              const SizedBox(height: 8),
              const Text('veNDolls-Whot', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFFFFD700))),
              const Text('Real Naija Whot - 64 Cards', style: TextStyle(color: Colors.white70, fontSize: 16)),
              const SizedBox(height: 16),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Wallet', style: TextStyle(color: Colors.white70)),
                          Text('₦$wallet', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white)),
                        ],
                      ),
                    ),
                    ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: showDepositSheet, child: const Text('Deposit')),
                    const SizedBox(width: 8),
                    ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, foregroundColor: Colors.black), onPressed: openWebWallet, child: const Text('Withdraw')),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ChoiceChip(label: const Text('FREE'), selected: stake == 0, selectedColor: Colors.yellow, onSelected: (_) => setState(() => stake = 0)),
                  ChoiceChip(label: const Text('₦100'), selected: stake == 100, selectedColor: Colors.yellow, onSelected: (_) => setState(() => stake = 100)),
                  ChoiceChip(label: const Text('₦500'), selected: stake == 500, selectedColor: Colors.yellow, onSelected: (_) => setState(() => stake = 500)),
                  ChoiceChip(label: const Text('₦1000'), selected: stake == 1000, selectedColor: Colors.yellow, onSelected: (_) => setState(() => stake = 1000)),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16)),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen(
                        stake: stake,
                        onResult: (youWon, st) {
                          setState(() {
                            if (youWon) {
                              wins++;
                              wallet += st;
                              history.add('You won - Stake $st');
                            } else {
                              history.add('Computer won - Stake $st');
                            }
                          });
                        },
                      )));
                    },
                    child: const Text('TAP TO PLAY NOW', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Leaderboard', style: TextStyle(fontSize: 24, color: Colors.white)),
              Text('1. You - $wins Wins', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              const Text('History', style: TextStyle(fontSize: 24, color: Colors.white)),
              Column(children: historyWidgets()),
              const SizedBox(height: 16),
              const Text('WEBSITE VERSION - REAL MONEY WALLET', style: TextStyle(color: Colors.white70)),
              const Text('Paystack Secured - UCHA VENDOLLS ENTERPRISES', style: TextStyle(color: Colors.white70)),
              const Text('Build 2 Version 2.7', style: TextStyle(color: Colors.white70)),
              adWidget,
            ],
          ),
        ),
      ),
    );
  }
}

class WhotShapePainter extends CustomPainter {
  final String suit;
  final Color color;
  WhotShapePainter(this.suit, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.fill;
    final outline = Paint()..color = Colors.black.withOpacity(0.25)..style = PaintingStyle.stroke..strokeWidth = 1;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    if (suit == 'Circle') {
      canvas.drawCircle(Offset(cx, cy), r, paint);
      canvas.drawCircle(Offset(cx, cy), r, outline);
      canvas.drawCircle(Offset(cx, cy), r * 0.55, Paint()..color = Colors.white.withOpacity(0.25)..style = PaintingStyle.fill);
    } else if (suit == 'Square') {
      canvas.drawRRect(RRect.fromLTRBR(2, 2, size.width - 2, size.height - 2, const Radius.circular(6)), paint);
      canvas.drawRRect(RRect.fromLTRBR(6, 6, size.width - 6, size.height - 6, const Radius.circular(4)), Paint()..color = Colors.white.withOpacity(0.22)..style = PaintingStyle.fill);
    } else if (suit == 'Triangle') {
      final path = Path();
      path.moveTo(cx, 2);
      path.lineTo(size.width - 2, size.height - 2);
      path.lineTo(2, size.height - 2);
      path.close();
      canvas.drawPath(path, paint);
      canvas.drawPath(path, outline);
    } else if (suit == 'Cross') {
      final w = size.width * 0.32;
      canvas.drawRRect(RRect.fromLTRBR(cx - w / 2, 2, cx + w / 2, size.height - 2, const Radius.circular(4)), paint);
      canvas.drawRRect(RRect.fromLTRBR(2, cy - w / 2, size.width - 2, cy + w / 2, const Radius.circular(4)), paint);
    } else if (suit == 'Star') {
      final path = Path();
      for (int i = 0; i < 10; i++) {
        final angle = -pi / 2 + i * pi / 5;
        final rad = i.isEven ? r : r * 0.45;
        final x = cx + rad * cos(angle);
        final y = cy + rad * sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
      canvas.drawPath(path, outline);
      canvas.drawCircle(Offset(cx, cy), r * 0.22, Paint()..color = Colors.white.withOpacity(0.35)..style = PaintingStyle.fill);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GameScreen extends StatefulWidget {
  final int stake;
  final Function(bool, int) onResult;
  const GameScreen({super.key, required this.stake, required this.onResult});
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
  bool reported = false;
  @override
  void initState() {
    super.initState();
    startGame();
  }
  List<WhotCard> fullDeck() {
    List<WhotCard> d = [];
    for (var suit in ['Circle', 'Triangle', 'Cross', 'Square', 'Star']) {
      for (int n = 1; n <= 14; n++) {
        if (n == 6 || n == 9) continue;
        d.add(WhotCard(n, suit));
      }
    }
    for (int i = 0; i < 5; i++) {
      d.add(const WhotCard(20, 'Whot'));
    }
    return d;
  }
  bool sameCard(WhotCard a, WhotCard b) {
    return a.number == b.number && a.suit == b.suit;
  }
  void ensureDeck() {
    if (deck.isNotEmpty) return;
    List<WhotCard> all = fullDeck();
    List<WhotCard> used = [...playerHand, ...compHand, top];
    List<WhotCard> remaining = List.from(all);
    for (var u in used) {
      for (int i = 0; i < remaining.length; i++) {
        if (sameCard(remaining[i], u)) {
          remaining.removeAt(i);
          break;
        }
      }
    }
    remaining.shuffle();
    deck = remaining;
    if (deck.isNotEmpty) {
      message = 'Market finish - new market reshuffled!';
    }
  }
  void startGame() {
    deck = fullDeck();
    deck.shuffle();
    playerHand = [for (int i = 0; i < 4; i++) deck.removeLast()];
    compHand = [for (int i = 0; i < 4; i++) deck.removeLast()];
    top = deck.removeLast();
    while (top.number == 20 || top.number == 2 || top.number == 1 || top.number == 8 || top.number == 14) {
      deck.insert(0, top);
      deck.shuffle();
      top = deck.removeLast();
    }
    currentSuit = top.suit;
    currentNumber = top.number;
    message = 'Follow $currentSuit or $currentNumber';
  }
  Color suitColor(String s) {
    if (s == 'Circle') return Colors.red;
    if (s == 'Triangle') return Colors.blue;
    if (s == 'Cross') return Colors.black87;
    if (s == 'Square') return Colors.green;
    if (s == 'Star') return Colors.orange;
    return Colors.purple;
  }
  Future<void> ruleSound(String t) async {
    try { await player.play(AssetSource('sounds/ding.mp3')); } catch (_) {}
    try { await tts.setSpeechRate(0.9); await tts.speak(t); } catch (_) {}
  }
  Future<void> clickSound() async {
    try { await player.play(AssetSource('sounds/click.mp3')); } catch (_) {}
  }
  bool canPlay(WhotCard c) {
    if (pendingDraw > 0) return c.number == 2;
    if (c.isWhot) return true;
    return c.suit == currentSuit || c.number == currentNumber;
  }
  void checkWin() {
    if (!reported) {
      if (playerHand.isEmpty) {
        gameOver = true;
        reported = true;
        message = 'You win!';
        ruleSound('You win');
        widget.onResult(true, widget.stake);
      }
      if (compHand.isEmpty) {
        gameOver = true;
        reported = true;
        message = 'Computer wins';
        ruleSound('Computer wins');
        widget.onResult(false, widget.stake);
      }
    }
  }
  void applyRule(WhotCard c, bool byPlayer) {
    if (c.number == 1) {
      message = 'Hold On - play again';
      ruleSound('Hold On, play again');
      if (byPlayer) {
        playerTurn = true;
      } else {
        playerTurn = false;
        Future.delayed(const Duration(seconds: 1), computerTurn);
      }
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
      if (byPlayer) {
        playerTurn = true;
      } else {
        playerTurn = false;
        Future.delayed(const Duration(seconds: 1), computerTurn);
      }
      return;
    }
    if (c.number == 14) {
      message = 'General Market - every other player draws one';
      ruleSound('General Market');
      if (byPlayer) {
        ensureDeck();
        if (deck.isNotEmpty) compHand.add(deck.removeLast());
        playerTurn = false;
        Future.delayed(const Duration(seconds: 1), computerTurn);
      } else {
        ensureDeck();
        if (deck.isNotEmpty) playerHand.add(deck.removeLast());
        playerTurn = true;
      }
      return;
    }
    if (c.isWhot) {
      if (byPlayer) {
        chooseSuit();
        return;
      } else {
        currentSuit = ['Circle', 'Triangle', 'Cross', 'Square', 'Star'][Random().nextInt(5)];
        message = 'Whot - Computer calls $currentSuit';
        ruleSound('Whot, computer calls $currentSuit');
        playerTurn = true;
        return;
      }
    }
    playerTurn = !byPlayer;
    if (!playerTurn) Future.delayed(const Duration(seconds: 1), computerTurn);
  }
  void chooseSuit() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('WHOT - Choose Shape'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: const Text('Circle'), onTap: () => pickSuit('Circle')),
            ListTile(title: const Text('Triangle'), onTap: () => pickSuit('Triangle')),
            ListTile(title: const Text('Cross'), onTap: () => pickSuit('Cross')),
            ListTile(title: const Text('Square'), onTap: () => pickSuit('Square')),
            ListTile(title: const Text('Star'), onTap: () => pickSuit('Star')),
          ],
        ),
      ),
    );
  }
  void pickSuit(String s) {
    currentSuit = s;
    message = 'Whot - You called $s';
    ruleSound('Whot, you called $s');
    Navigator.pop(context);
    setState(() => playerTurn = false);
    Future.delayed(const Duration(seconds: 1), computerTurn);
  }
  void playCard(WhotCard c) {
    if (!playerTurn || gameOver) return;
    if (!canPlay(c)) {
      setState(() => message = pendingDraw > 0 ? 'You must play 2 or draw $pendingDraw' : 'Follow $currentSuit or $currentNumber');
      return;
    }
    clickSound();
    setState(() {
      playerHand.remove(c);
      top = c;
      currentNumber = c.number;
      if (!c.isWhot) currentSuit = c.suit;
      if (c.number != 2) pendingDraw = 0;
      if (playerHand.length == 2) message = 'Semi last card - 2 cards left';
      if (playerHand.length == 1) message = 'Last card - 1 card left';
    });
    checkWin();
    if (gameOver) {
      setState(() {});
      return;
    }
    applyRule(c, true);
    setState(() {});
  }
  void drawCard() {
    if (!playerTurn || gameOver) return;
    clickSound();
    ensureDeck();
    setState(() {
      if (deck.isEmpty) {
        message = 'Market finish - pass, no card to draw';
        playerTurn = false;
      } else if (pendingDraw > 0) {
        for (int i = 0; i < pendingDraw && deck.isNotEmpty; i++) playerHand.add(deck.removeLast());
        message = 'You draw $pendingDraw';
        pendingDraw = 0;
        playerTurn = false;
      } else {
        playerHand.add(deck.removeLast());
        message = 'You draw one';
        playerTurn = false;
      }
    });
    Future.delayed(const Duration(seconds: 1), computerTurn);
  }
  void computerTurn() {
    if (gameOver || playerTurn) return;
    WhotCard? pick;
    for (var c in compHand) {
      if (canPlay(c)) {
        pick = c;
        break;
      }
    }
    if (pick == null) {
      ensureDeck();
      setState(() {
        if (deck.isEmpty) {
          message = 'Market finish - Computer pass';
          playerTurn = true;
          return;
        }
        if (pendingDraw > 0) {
          for (int i = 0; i < pendingDraw && deck.isNotEmpty; i++) compHand.add(deck.removeLast());
          message = 'Computer draws $pendingDraw';
          pendingDraw = 0;
        } else {
          compHand.add(deck.removeLast());
          message = 'Computer draws one';
        }
        playerTurn = true;
      });
      return;
    }
    setState(() {
      compHand.remove(pick);
      top = pick!;
      currentNumber = pick.number;
      if (!pick.isWhot) currentSuit = pick.suit;
      if (pick.number != 2) pendingDraw = 0;
      if (compHand.length == 2) message = 'Computer: Semi last card';
      if (compHand.length == 1) message = 'Computer: Last card';
    });
    checkWin();
    if (gameOver) {
      setState(() {});
      return;
    }
    applyRule(pick, false);
    setState(() {});
  }
  Widget whotCardWidget() {
    return Container(
      width: 64,
      height: 90,
      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFF8DC), Colors.white, Color(0xFFFFEFB5)]),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0xFFFFD700), width: 2.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.45), blurRadius: 5, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          const Text('★ WHOT ★', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Color(0xFFB8860B), letterSpacing: 0.5)),
          const SizedBox(height: 1),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10), border: Border.all(color: Color(0xFFFFD700))),
            child: const Text('20', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFFFFD700))),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 36,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(top: 0, child: SizedBox(width: 14, height: 14, child: CustomPaint(painter: WhotShapePainter('Circle', Colors.red)))),
                Positioned(bottom: 0, left: 2, child: SizedBox(width: 14, height: 14, child: CustomPaint(painter: WhotShapePainter('Square', Colors.green)))),
                Positioned(bottom: 0, right: 2, child: SizedBox(width: 14, height: 14, child: CustomPaint(painter: WhotShapePainter('Triangle', Colors.blue)))),
                Positioned(left: 0, top: 12, child: SizedBox(width: 13, height: 13, child: CustomPaint(painter: WhotShapePainter('Cross', Colors.black87)))),
                Positioned(right: 0, top: 12, child: SizedBox(width: 13, height: 13, child: CustomPaint(painter: WhotShapePainter('Star', Colors.orange)))),
                Container(width: 16, height: 16, decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle), alignment: Alignment.center, child: const Text('W', style: TextStyle(color: Color(0xFFFFD700), fontSize: 10, fontWeight: FontWeight.w900))),
              ],
            ),
          ),
          const Spacer(),
          const Text('CALL ANY SHAPE', style: TextStyle(fontSize: 6, fontWeight: FontWeight.bold, color: Colors.black54)),
          const Text('veNDolls', style: TextStyle(fontSize: 7, fontWeight: FontWeight.w900, color: Color(0xFFB8860B))),
        ],
      ),
    );
  }
  Widget shapeCard(WhotCard c, {bool playable = false, VoidCallback? onTap}) {
    if (c.isWhot) {
      return GestureDetector(onTap: onTap, child: whotCardWidget());
    }
    final col = suitColor(c.suit);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 62,
        height: 88,
        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white, Color(0xFFFFF8E1)]),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: playable ? Colors.yellow : Colors.black87, width: playable ? 3 : 1.2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text('${c.number}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.black)),
                const SizedBox(width: 2),
                SizedBox(width: 11, height: 11, child: CustomPaint(painter: WhotShapePainter(c.suit, col))),
                const Spacer(),
                Text('${c.number}', style: const TextStyle(fontSize: 8, color: Colors.black45)),
              ],
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(width: 50, height: 50, decoration: BoxDecoration(shape: BoxShape.circle, color: col.withOpacity(0.12))),
                  SizedBox(width: 46, height: 46, child: CustomPaint(painter: WhotShapePainter(c.suit, col))),
                  Text('${c.number}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, shadows: [Shadow(color: Colors.black, blurRadius: 3)])),
                ],
              ),
            ),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(8)), child: Text(c.suit.toUpperCase(), style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Colors.white))),
          ],
        ),
      ),
    );
  }
  Widget backCard() {
    return Container(
      width: 62,
      height: 88,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF283593)]),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Color(0xFFFFD700)),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text('veNDolls', style: TextStyle(color: Color(0xFFFFD700), fontSize: 8, fontWeight: FontWeight.bold)),
          Text('WHOT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
          Text('★', style: TextStyle(color: Color(0xFFFFD700))),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B3D2E),
      appBar: AppBar(title: Text('Stake ₦${widget.stake}'), backgroundColor: Colors.black87),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Text('COMPUTER  •  ${compHand.length} cards', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: compHand.map((_) => backCard()).toList()),
              ],
            ),
          ),
          Container(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14), decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(20)), child: Text(playerTurn ? '▶ YOUR TURN' : '▶ COMPUTER TURN', style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.w900))),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          Text('Must follow: $currentSuit / $currentNumber ${pendingDraw > 0 ? '| Pick $pendingDraw' : ''} | Market: ${deck.length}', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: drawCard,
                child: Container(width: 62, height: 88, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1A237E), Color(0xFF283593)]), borderRadius: BorderRadius.circular(9), border: Border.all(color: Colors.white)), alignment: Alignment.center, child: const Text('MARKET\nDraw', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              ),
              const SizedBox(width: 12),
              shapeCard(top),
            ],
          ),
          const Spacer(),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            color: playerTurn ? Colors.yellow.withOpacity(0.25) : Colors.black26,
            child: Column(
              children: [
                Text('YOU  •  ${playerHand.length} cards  ${playerTurn ? '◀ PLAYING NOW' : ''}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const Text('Your cards - tap to play', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: playerHand.map((c) => shapeCard(c, playable: playerTurn && canPlay(c), onTap: () => playCard(c))).toList())),
              ],
            ),
          ),
          if (gameOver) ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Back to Dashboard')),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
