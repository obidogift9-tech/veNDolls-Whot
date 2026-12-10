import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HomePage(),
  ));
}

class WhotCard {
  final String shape;
  final int number;
  WhotCard(this.shape, this.number);
  String get label {
    if (shape == 'Whot') return 'Whot 20';
    if (number == 1) return '$shape 1';
    if (number == 14) return '$shape 14';
    return '$shape $number';
  }
  bool get isWhot => shape == 'Whot';
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int balance = 1000;
  int wins = 0;
  int ownerWallet = 0;
  List<String> history = [];
  List<int> stakes = [0, 100, 200, 500, 1000];
  int selectedStake = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      balance = p.getInt('balance') ?? 1000;
      wins = p.getInt('wins') ?? 0;
      ownerWallet = p.getInt('ownerWallet') ?? 0;
      history = p.getStringList('history') ?? [];
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('balance', balance);
    await p.setInt('wins', wins);
    await p.setInt('ownerWallet', ownerWallet);
    await p.setStringList('history', history);
  }

  void _deposit() async {
    final c = TextEditingController();
    final v = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deposit'),
        content: TextField(controller: c, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Amount e.g 1000')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Deposit')),
        ],
      ),
    );
    if (v == null || v.isEmpty) return;
    final amt = int.tryParse(v) ?? 0;
    if (amt <= 0) return;
    setState(() {
      balance += amt;
      history.insert(0, 'Deposit +$amt');
    });
    await _save();
  }

  void _withdraw() async {
    final c = TextEditingController();
    final v = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Withdraw'),
        content: TextField(controller: c, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Amount')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Withdraw')),
        ],
      ),
    );
    if (v == null || v.isEmpty) return;
    final amt = int.tryParse(v) ?? 0;
    if (amt <= 0 || amt > balance) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough balance')));
      return;
    }
    setState(() {
      balance -= amt;
      history.insert(0, 'Withdraw -$amt');
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[900],
      appBar: AppBar(backgroundColor: Colors.green[900], title: const Text('veNDolls-Whot', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Real Naija Whot - 64 Cards', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Text('WALLET: ₦$balance', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Wins: $wins | Owner Wallet: ₦$ownerWallet', style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: ElevatedButton(onPressed: _deposit, child: const Text('Deposit'))),
                      const SizedBox(width: 8),
                      Expanded(child: ElevatedButton(onPressed: _withdraw, child: const Text('Withdraw'))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('CHOOSE STAKE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: stakes.map((s) => ChoiceChip(label: Text(s == 0 ? 'FREE' : '₦$s'), selected: selectedStake == s, onSelected: (_) => setState(() => selectedStake = s))).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: const EdgeInsets.all(16)),
                onPressed: () async {
                  if (selectedStake > 0 && balance < selectedStake) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough balance. Deposit first or play FREE')));
                    return;
                  }
                  final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => PlayPage(stake: selectedStake)));
                  if (result == true) {
                    final pot = selectedStake * 2;
                    final commission = (pot * 10) ~/ 100;
                    final winnerGets = pot - commission;
                    setState(() {
                      wins += 1;
                      balance += winnerGets;
                      ownerWallet += commission;
                      history.insert(0, 'Win +$winnerGets (Stake ₦$selectedStake, Commission ₦$commission)');
                    });
                    await _save();
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('You win! Pot ₦$pot | Commission 10% ₦$commission | Winner gets ₦$winnerGets')));
                  } else if (result == false) {
                    setState(() {
                      if (selectedStake > 0) balance -= selectedStake;
                      history.insert(0, 'Loss -₦$selectedStake');
                    });
                    await _save();
                  }
                },
                child: const Text('TAP TO PLAY NOW', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('LEADERBOARD', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(children: [const Expanded(child: Text('1. Champion', style: TextStyle(fontWeight: FontWeight.bold))), Text(wins == 0 ? '0 Wins' : '$wins Wins')]),
                  const Row(children: [Expanded(child: Text('2. YOU', style: TextStyle(fontWeight: FontWeight.bold))), Text('You')]),
                  const SizedBox(height: 12),
                  const Text('HISTORY', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  if (history.isEmpty) const Text('No history yet. Play and win.'),
                  for (final h in history.take(10)) Text(h),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('Build 2 Version 2.7 - Privacy: no real money in Build 2. Live version will use Paystack.', style: TextStyle(color: Colors.white70, fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class PlayPage extends StatefulWidget {
  final int stake;
  const PlayPage({super.key, required this.stake});
  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  List<WhotCard> playerPile = [];
  List<WhotCard> computerPile = [];
  List<WhotCard> drawPile = [];
  WhotCard? topCard;
  String currentShape = 'Circle';
  String msg = 'Your turn - tap a card that matches shape or number';
  bool playerTurn = true;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final shapes = ['Circle', 'Triangle', 'Cross', 'Star', 'Square'];
    final numbers = [1, 2, 3, 4, 5, 7, 8, 10, 11, 12, 13, 14];
    List<WhotCard> deck = [];
    for (final s in shapes) {
      for (final n in numbers) {
        deck.add(WhotCard(s, n));
      }
    }
    deck.add(WhotCard('Whot', 20));
    deck.add(WhotCard('Whot', 20));
    deck.add(WhotCard('Whot', 20));
    deck.add(WhotCard('Whot', 20));
    deck.shuffle(Random());
    setState(() {
      playerPile = deck.sublist(0, 5);
      computerPile = deck.sublist(5, 10);
      drawPile = deck.sublist(10);
      topCard = drawPile.removeLast();
      currentShape = topCard!.isWhot ? 'Circle' : topCard!.shape;
      msg = 'Top: ${topCard!.label} - Your turn';
    });
  }

  bool _canPlay(WhotCard c) {
    if (topCard == null) return true;
    if (c.isWhot) return true;
    return c.shape == currentShape || c.number == topCard!.number;
  }

  void _playCard(WhotCard card) {
    if (!playerTurn) return;
    if (!_canPlay(card)) {
      setState(() => msg = 'Cannot play ${card.label}. Match shape $currentShape or number ${topCard!.number}');
      return;
    }
    setState(() {
      playerPile.remove(card);
      topCard = card;
      if (!card.isWhot) currentShape = card.shape;
      msg = 'You played ${card.label}';
    });
    if (playerPile.isEmpty) {
      Navigator.pop(context, true);
      return;
    }
    if (card.number == 1) {
      setState(() => msg = 'Hold On! Play again.');
      return;
    }
    if (card.number == 2) {
      setState(() {
        for (int i = 0; i < 2 && drawPile.isNotEmpty; i++) {
          computerPile.add(drawPile.removeLast());
        }
        msg = 'Pick Two! Computer picks 2.';
      });
    }
    if (card.number == 14) {
      setState(() => msg = 'General Market! Computer picks 1.');
      if (drawPile.isNotEmpty) computerPile.add(drawPile.removeLast());
    }
    if (card.isWhot) {
      _askWhotShape(card);
      return;
    }
    _computerTurn();
  }

  void _askWhotShape(WhotCard card) async {
    final shape = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Choose shape'),
        children: ['Circle', 'Triangle', 'Cross', 'Star', 'Square'].map((s) => SimpleDialogOption(onPressed: () => Navigator.pop(context, s), child: Text(s))).toList(),
      ),
    );
    if (shape != null) {
      setState(() {
        currentShape = shape;
        msg = 'You called $shape';
      });
    }
    _computerTurn();
  }

  void _computerTurn() {
    setState(() => playerTurn = false);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      WhotCard? found;
      for (final c in computerPile) {
        if (c.isWhot || c.shape == currentShape || c.number == (topCard?.number ?? -1)) {
          found = c;
          break;
        }
      }
      if (found == null) {
        if (drawPile.isNotEmpty) {
          setState(() {
            computerPile.add(drawPile.removeLast());
            msg = 'Computer picks 1. Your turn.';
            playerTurn = true;
          });
        } else {
          setState(() {
            msg = 'No more cards. Your turn.';
            playerTurn = true;
          });
        }
        return;
      }
      final WhotCard played = found;
      setState(() {
        computerPile.remove(played);
        topCard = played;
        if (!played.isWhot) currentShape = played.shape;
        msg = 'Computer played ${found!.label}. Your turn. Pile: ${computerPile.length} cards';
        playerTurn = true;
      });
      if (computerPile.isEmpty) {
        Navigator.pop(context, false);
        return;
      }
      if (played.number == 1) {
        setState(() => msg = 'Computer Hold On! Computer plays again.');
        _computerTurn();
        return;
      }
      if (played.number == 2) {
        setState(() {
          for (int i = 0; i < 2 && drawPile.isNotEmpty; i++) {
            playerPile.add(drawPile.removeLast());
          }
          msg = 'Computer Pick Two! You pick 2. Computer played ${found!.label}';
        });
      }
    });
  }

  Widget _frontCard(WhotCard c, bool small) {
    return Container(
      width: small ? 54 : 64,
      height: small ? 78 : 110,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.black)),
      child: Center(child: Text(c.label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[800],
      appBar: AppBar(backgroundColor: Colors.green[900], title: Text('Stake: ${widget.stake == 0 ? 'FREE' : '₦${widget.stake}'} | Pot: ₦${widget.stake * 2} | Commission 10%', style: const TextStyle(color: Colors.white, fontSize: 13))),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text('Computer: ${computerPile.length} cards', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, children: computerPile.map((c) => Container(width: 40, height: 56, decoration: BoxDecoration(color: Colors.purple, borderRadius: BorderRadius.circular(8)))).toList()),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _frontCard(topCard ?? WhotCard('Circle', 1), false),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    if (!playerTurn) return;
                    if (drawPile.isEmpty) return;
                    setState(() {
                      playerPile.add(drawPile.removeLast());
                      msg = 'You picked 1. Computer turn.';
                    });
                    _computerTurn();
                  },
                  child: Container(width: 64, height: 110, decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(10)), child: const Center(child: Text('PICK', style: TextStyle(fontWeight: FontWeight.bold)))),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Current shape: $currentShape', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            Text(msg, style: const TextStyle(color: Colors.white), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            const Text('YOUR CARDS - Tap to play', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: playerPile.map((c) => GestureDetector(onTap: () => _playCard(c), child: _frontCard(c, true))).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
