import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const VendollsApp());
}

class WhotCard {
  final String suit;
  final int number;
  WhotCard(this.suit, this.number);
  String get label => suit == 'Whot' ? 'Whot 20' : '$suit $number';
}

class VendollsApp extends StatelessWidget {
  const VendollsApp({super.key});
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
  int wallet = 1000;
  int stake = 0;
  String stakeLabel = 'FREE';
  List<String> history = [];
  List<String> leaders = ['You - 0 wins', 'Computer - 0 wins'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      wallet = p.getInt('wallet') ?? 1000;
      history = p.getStringList('history') ?? [];
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('wallet', wallet);
    await p.setStringList('history', history);
  }

  void _pickStake(int s, String label) {
    setState(() { stake = s; stakeLabel = label; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B3D2E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset('icon.png', height: 230, width: double.infinity, fit: BoxFit.cover),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    const Text('WALLET', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    Text('₦$wallet', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: ElevatedButton(onPressed: () => _money(true), child: const Text('Deposit'))),
                        const SizedBox(width: 8),
                        Expanded(child: ElevatedButton(onPressed: () => _money(false), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), child: const Text('Withdraw'))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text('CHOOSE STAKE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _stakeBtn(0, 'FREE'),
                  _stakeBtn(100, '₦100'),
                  _stakeBtn(500, '₦500'),
                  _stakeBtn(1000, '₦1000'),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, padding: const EdgeInsets.all(16)),
                  onPressed: () async {
                    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => PlayScreen(stake: stake, stakeLabel: stakeLabel, wallet: wallet)));
                    if (result != null && result is Map) {
                      setState(() {
                        wallet = result['wallet'] ?? wallet;
                        if (result['history'] != null) history.insert(0, result['history']);
                      });
                      await _save();
                    }
                  },
                  child: const Text('TAP TO PLAY NOW', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('LEADERBOARD', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    ...leaders.map((e) => Text(e)),
                    const SizedBox(height: 10),
                    const Text('HISTORY', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    if (history.isEmpty) const Text('No game yet. Play 1 FREE game.'),
                    ...history.take(5).map((e) => Text(e)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text('Build 2 Version 2.7', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stakeBtn(int s, String label) {
    final selected = stake == s;
    return ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => _pickStake(s, label));
  }

  void _money(bool deposit) {
    final c = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(deposit ? 'Deposit' : 'Withdraw'),
      content: TextField(controller: c, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Enter amount')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: () {
          final v = int.tryParse(c.text) ?? 0;
          if (v > 0) {
            setState(() { wallet = deposit ? wallet + v : wallet - v; });
            _save();
          }
          Navigator.pop(context);
        }, child: const Text('Confirm')),
      ],
    ));
  }
}

class PlayScreen extends StatefulWidget {
  final int stake;
  final String stakeLabel;
  final int wallet;
  const PlayScreen({super.key, required this.stake, required this.stakeLabel, required this.wallet});
  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
    BannerAd? _bannerAd;
  bool _bannerLoaded = false;
  void _loadBanner() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) { setState(() { _bannerLoaded = true; }); },
        onAdFailedToLoad: (ad, err) { ad.dispose(); },
      ),
    )..load();
  }
  List<WhotCard> deck = [];
List<WhotCard> me = [];
  List<WhotCard> computer = [];
  WhotCard top = WhotCard('Circle', 1);
  late int wallet;
  String msg = 'Your turn - tap a card that matches suit or number';
  bool over = false;
    void _click() { SystemSound.play(SystemSoundType.alert); }
  void _winSound() { SystemSound.play(SystemSoundType.alert); }

  @override
  void initState() {
    super.initState();
    wallet = widget.wallet;
    _newGame();
        _loadBanner();
  }

  void _newGame() {
    deck = [];
    const suits = ['Circle', 'Triangle', 'Cross', 'Star', 'Square'];
    for (final s in suits) {
      for (int n = 1; n <= 12; n++) deck.add(WhotCard(s, n));
    }
    for (int i = 0; i < 4; i++) deck.add(WhotCard('Whot', 20));
    deck.shuffle(Random());
    me = deck.sublist(0, 5);
    computer = deck.sublist(5, 10);
    deck = deck.sublist(10);
    top = deck.removeAt(0);
    over = false;
    msg = 'Your turn - tap a card that matches suit or number';
    setState(() {});
  }

  bool _canPlay(WhotCard c) {
    if (c.suit == 'Whot') return true;
    if (top.suit == 'Whot') return true;
    return c.suit == top.suit || c.number == top.number;
  }

  void _playMe(WhotCard c) {
    if (over) return;
    if (!_canPlay(c)) {
      setState(() { msg = 'Cannot play ${c.label}. Tap PICK or matching card.'; });
      return;
    }
    setState(() { me.remove(c); top = c; msg = 'You played ${c.label}'; });
    _click();
    if (me.isEmpty) { _win(true); return; }
    Future.delayed(const Duration(milliseconds: 700), _computerTurn);
  }

  void _computerTurn() {
    if (over) return;
    WhotCard? pick;
    for (final c in computer) { if (_canPlay(c)) { pick =,,,, by p c; break; } }
    if (pick != null) {
      setState(() { computer.remove(pick); top = pick!; msg = 'Computer played ${pick.label}. Your turn.'; });
      if (computer.isEmpty) { _win(false); return; }
      _click();
    } else if (deck.isNotEmpty) {
      final d = deck.removeAt(0);
      setState(() { computer.add(d); msg = 'Computer picked. Your turn.'; });
    } else {
      setState(() { msg = 'No more deck. Your turn.'; });
    }
  }

  void _pick() {
    if (over || deck.isEmpty) return;
    final d = deck.removeAt(0);
    setState(() { me.add(d); msg = 'You picked ${d.label}'; });
    _click();
    Future.delayed(const Duration(milliseconds: 500), _computerTurn);
  }

  void _win(bool iWon) {
    setState(() { over = true; });
    _winSound();
    int pot = widget.stake * 2;
    if (widget.stake > 0) {
      if (iWon) wallet = wallet + (pot - (pot * 10 ~/ 100)) - widget.stake;
    }
    final text = iWon ? 'YOU WIN - Stake ${widget.stakeLabel} - Pot ₦$pot' : 'COMPUTER WINS - Stake ${widget.stakeLabel}';
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(
      title: Text(iWon ? 'YOU WIN!' : 'Computer Wins'),
      content: Text(text),
      actions: [ElevatedButton(onPressed: () => Navigator.pop(context, {'wallet': wallet, 'history': text}), child: const Text('Back Home'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('board.png', fit: BoxFit.cover)),
          Positioned.fill(child: Container(color: Colors.black.withOpacity(0.25))),
          SafeArea(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  color: Colors.black.withOpacity(0.55),
                  child: Row(
                    children: [
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white)),
                      Expanded(child: Text('Stake: ${widget.stakeLabel} | Pot: ₦${widget.stake * 2} | Wallet: ₦$wallet', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
                Padding(padding: const EdgeInsets.all(10), child: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                const Text('COMPUTER - 5 cards', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: computer.map((_) => const Padding(padding: EdgeInsets.all(2), child: BackCard())).toList()),
                const SizedBox(height: 14),
                const Text('TOP CARD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                FrontCard(card: top, big: true),
                const SizedBox(height: 14),
                ElevatedButton(onPressed: _pick, style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black), child: const Text('PICK')),
                const Spacer(),
                const Text('YOUR CARDS - tap matching card', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                SizedBox(
                  height: 125,
                  child: ListView(scrollDirection: Axis.horizontal, children: me.map((c) => Padding(padding: const EdgeInsets.all(3), child: GestureDetector(onTap: () => _playMe(c), child: FrontCard(card: c)))).toList()),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _symbol(String suit) {
  if (suit == 'Circle') return '○';
  if (suit == 'Triangle') return '△';
  if (suit == 'Cross') return '+';
  if (suit == 'Star') return '★';
  if (suit == 'Square') return '□';
  return 'W';
}

Color _suitColor(String suit) {
  if (suit == 'Circle') return Colors.blue;
  if (suit == 'Triangle') return Colors.green;
  if (suit == 'Cross') return Colors.red;
  if (suit == 'Star') return const Color(0xFFB8860B);
  if (suit == 'Square') return Colors.purple;
  return Colors.black;
}

class FrontCard extends StatelessWidget {
  final WhotCard card;
  final bool big;
  const FrontCard({super.key, required this.card, this.big = false});
  @override
  Widget build(BuildContext context) {
    final color = _suitColor(card.suit);
    final symbol = _symbol(card.suit);
    return Container(
      width: big ? 90 : 72,
      height: big ? 125 : 105,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: color, width: 2), boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)]),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${card.number}', style: TextStyle(fontSize: big ? 22 : 18, fontWeight: FontWeight.bold, color: color)),
          Text(symbol, style: TextStyle(fontSize: big ? 44 : 36, fontWeight: FontWeight.bold, color: color)),
          Text(card.suit, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

class BackCard extends StatelessWidget {
  const BackCard({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 60,
      decoration: BoxDecoration(color: Colors.purple[900], borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber, width: 2)),
      child: const Center(child: Text('W', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22))),
    );
  }
}
