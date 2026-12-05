import 'dart:async';

import 'package:chess/chess.dart' as chess_lib;
import 'package:flutter/material.dart';

import 'api_client.dart';
import 'theme.dart';
import 'widgets.dart';

class NewGameScreen extends StatelessWidget {
  const NewGameScreen({super.key, required this.api});
  final ApiClient api;

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) => ScreenScaffold(
        title: 'New game',
        subtitle:
            'Choose how you want to play. Pick a time control for rated matchmaking, challenge a friend, or practice on this device.',
        child: Column(children: [
          FeatureTile(
              title: 'Rated game',
              subtitle: 'Match with a player around your rating.',
              icon: Icons.bolt,
              onTap: () => _open(context, TimeControlScreen(api: api))),
          const SizedBox(height: 10),
          FeatureTile(
              title: 'Play a bot',
              subtitle: 'Choose an opponent and play at your own pace.',
              icon: Icons.smart_toy_outlined,
              onTap: () => _open(context, BotSetupScreen(api: api))),
          const SizedBox(height: 10),
          FeatureTile(
              title: 'Play a friend',
              subtitle: 'Create a challenge link or join with a code.',
              icon: Icons.person_add_alt_1,
              onTap: () => _open(context, PlayWithFriendScreen(api: api))),
          const SizedBox(height: 10),
          FeatureTile(
              title: 'Pass & play',
              subtitle: 'Two players, one device. No account needed.',
              icon: Icons.swap_horiz,
              onTap: () => _open(
                  context,
                  const ChessGameScreen(
                      title: 'Pass & play', localGame: true))),
          const SizedBox(height: 10),
          FeatureTile(
              title: 'Daily games',
              subtitle: 'Make a move whenever you have time.',
              icon: Icons.schedule,
              onTap: () => _open(
                  context,
                  const SimpleFeatureScreen(
                      title: 'Daily games',
                      description:
                          'Long-form games and your turns waiting for a move.'))),
          const SizedBox(height: 10),
          FeatureTile(
              title: 'Spectate',
              subtitle: 'Watch an active game or enter a game code.',
              icon: Icons.visibility_outlined,
              onTap: () => _open(
                  context,
                  const SimpleFeatureScreen(
                      title: 'Watch games',
                      description:
                          'Follow live games and spectate by game code.'))),
        ]),
      );
}

class TimeControlScreen extends StatefulWidget {
  const TimeControlScreen({super.key, required this.api});
  final ApiClient api;
  @override
  State<TimeControlScreen> createState() => _TimeControlScreenState();
}

class _TimeControlScreenState extends State<TimeControlScreen> {
  static const controls = <(String, int, int)>[
    ('Bullet', 1, 0),
    ('Bullet', 2, 1),
    ('Blitz', 3, 0),
    ('Blitz', 3, 2),
    ('Blitz', 5, 0),
    ('Rapid', 10, 0),
    ('Rapid', 10, 5),
    ('Rapid', 15, 10),
    ('Classical', 30, 0),
  ];
  int _selected = 3;
  bool _rated = true;
  bool _busy = false;
  String? _error;

  Future<void> _start() async {
    final control = controls[_selected];
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await widget.api.postJson('api/matchmaking/join', body: {
        'time_control_minutes': control.$2,
        'increment_seconds': control.$3,
        'rated': _rated,
        'ignore_tilt': false,
      });
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => MatchmakingScreen(
              api: widget.api,
              minutes: control.$2,
              increment: control.$3,
              initial: result)));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenScaffold(
        title: 'Time controls',
        subtitle:
            'Choose a pace that feels right. Ratings are tracked separately for each format.',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Eyebrow('Classical to bullet'),
          const SizedBox(height: 11),
          ...['Bullet', 'Blitz', 'Rapid', 'Classical'].map((group) {
            final items =
                controls.indexed.where((item) => item.$2.$1 == group).toList();
            return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(group,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: items.map((item) {
                            final index = item.$1;
                            final control = item.$2;
                            final label = '${control.$2}+${control.$3}';
                            return ChoiceChip(
                                label: Text(label),
                                selected: _selected == index,
                                onSelected: (_) =>
                                    setState(() => _selected = index),
                                selectedColor: const Color(0xFF123347),
                                side: BorderSide(
                                    color: _selected == index
                                        ? MosaicColors.cyan
                                        : MosaicColors.border),
                                labelStyle: TextStyle(
                                    color: _selected == index
                                        ? MosaicColors.cyan
                                        : MosaicColors.text,
                                    fontWeight: FontWeight.w700));
                          }).toList()),
                    ]));
          }),
          MosaicCard(
              child: SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Rated game'),
                  subtitle: const Text('Update your rating after the game.',
                      style: TextStyle(color: MosaicColors.muted)),
                  value: _rated,
                  activeThumbColor: MosaicColors.cyan,
                  onChanged: (value) => setState(() => _rated = value))),
          if (_error != null)
            Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(_error!,
                    style: const TextStyle(color: Color(0xFFF87171)))),
          const SizedBox(height: 15),
          PrimaryAction(
              label: _busy ? 'Joining queue…' : 'Find an opponent',
              onPressed: _busy ? null : _start,
              icon: Icons.search),
        ]),
      );
}

class MatchmakingScreen extends StatefulWidget {
  const MatchmakingScreen(
      {super.key,
      required this.api,
      required this.minutes,
      required this.increment,
      this.initial});
  final ApiClient api;
  final int minutes;
  final int increment;
  final Map<String, dynamic>? initial;
  @override
  State<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

class _MatchmakingScreenState extends State<MatchmakingScreen> {
  Timer? _timer;
  bool _cancelled = false;
  String? _message;
  String? _gameId;

  @override
  void initState() {
    super.initState();
    _accept(widget.initial ?? const {});
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _checkStatus());
    if (_gameId == null) _checkStatus();
  }

  void _accept(Map<String, dynamic> data) {
    final gameId = data['game_id'] ?? data['gameId'];
    if (gameId != null && gameId.toString().isNotEmpty) {
      _timer?.cancel();
      if (mounted) {
        setState(() {
          _gameId = gameId.toString();
          _message = 'Opponent found. Opening your game…';
        });
      }
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (mounted && !_cancelled) {
          Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
              builder: (_) => ChessGameScreen(
                  title: 'Online game • ${widget.minutes}+${widget.increment}',
                  localGame: false,
                  gameId: gameId.toString())));
        }
      });
      return;
    }
    if (mounted && data['state'] != null) {
      setState(() => _message = data['state'].toString());
    }
  }

  Future<void> _checkStatus() async {
    if (_cancelled || _gameId != null) return;
    try {
      _accept(await widget.api.getJson('api/matchmaking/status'));
    } catch (_) {}
  }

  Future<void> _cancel() async {
    _cancelled = true;
    _timer?.cancel();
    try {
      await widget.api.postJson('api/matchmaking/cancel');
    } catch (_) {}
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScreenScaffold(
      title: 'Matchmaking',
      child: Column(children: [
        const SizedBox(height: 35),
        Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: MosaicColors.cyan.withValues(alpha: .08),
                border: Border.all(
                    color: MosaicColors.cyan.withValues(alpha: .25))),
            child: const Center(
                child: SizedBox(
                    width: 58,
                    height: 58,
                    child: CircularProgressIndicator(
                        strokeWidth: 3, color: MosaicColors.cyan)))),
        const SizedBox(height: 25),
        const Text('Looking for a worthy opponent',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 9),
        Text(
            _message ??
                'Searching for a ${widget.minutes}+${widget.increment} game…',
            textAlign: TextAlign.center,
            style: const TextStyle(color: MosaicColors.muted)),
        const SizedBox(height: 22),
        MosaicCard(
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
              _smallStat(
                  'TIME CONTROL', '${widget.minutes}+${widget.increment}'),
              _smallStat('MODE', 'RATED'),
            ])),
        const SizedBox(height: 17),
        OutlinedButton.icon(
            onPressed: _cancel,
            icon: const Icon(Icons.close),
            label: const Text('Cancel search'),
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: MosaicColors.text,
                side: const BorderSide(color: MosaicColors.border))),
      ]));
}

Widget _smallStat(String label, String value) => Column(children: [
      Text(label,
          style: const TextStyle(
              color: MosaicColors.muted, fontSize: 9, letterSpacing: 1)),
      const SizedBox(height: 5),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w800))
    ]);

class ChessGameScreen extends StatefulWidget {
  const ChessGameScreen(
      {super.key,
      required this.title,
      required this.localGame,
      this.gameId,
      this.fen});
  final String title;
  final bool localGame;
  final String? gameId;
  final String? fen;

  @override
  State<ChessGameScreen> createState() => _ChessGameScreenState();
}

class _ChessGameScreenState extends State<ChessGameScreen> {
  late chess_lib.Chess _game;
  String? _selected;
  Set<String> _targets = {};
  bool _flipped = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    try {
      _game = widget.fen == null
          ? chess_lib.Chess()
          : chess_lib.Chess.fromFEN(widget.fen!);
    } catch (_) {
      _game = chess_lib.Chess();
    }
    _selected = null;
    _targets = {};
    _status = null;
  }

  void _tapSquare(String square) {
    final piece = _game.get(square);
    if (_selected == null) {
      if (piece == null) return;
      setState(() {
        _selected = square;
        _targets = _game
            .generate_moves({'square': square})
            .map((move) => move.toAlgebraic)
            .toSet();
      });
      return;
    }
    if (square == _selected) {
      setState(() {
        _selected = null;
        _targets = {};
      });
      return;
    }
    if (_targets.contains(square)) {
      final from = _selected!;
      final moving = _game.get(from);
      final promotion = moving?.type == chess_lib.Chess.PAWN &&
              (square.endsWith('8') || square.endsWith('1'))
          ? 'q'
          : null;
      final ok = _game.move({
        'from': from,
        'to': square,
        if (promotion != null) 'promotion': promotion
      });
      setState(() {
        _selected = null;
        _targets = {};
        if (ok && _game.game_over) {
          _status = _game.in_checkmate
              ? 'Checkmate'
              : _game.in_draw
                  ? 'Draw'
                  : 'Game over';
        }
      });
      return;
    }
    if (piece != null) {
      setState(() {
        _selected = square;
        _targets = _game
            .generate_moves({'square': square})
            .map((move) => move.toAlgebraic)
            .toSet();
      });
    } else {
      setState(() {
        _selected = null;
        _targets = {};
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(widget.title,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            actions: [
              IconButton(
                  tooltip: 'Flip board',
                  onPressed: () => setState(() => _flipped = !_flipped),
                  icon: const Icon(Icons.flip)),
              PopupMenuButton<String>(
                  onSelected: (value) => setState(() {
                        if (value == 'undo') {
                          _game.undo();
                        } else {
                          _newGame();
                        }
                      }),
                  itemBuilder: (_) => const [
                        PopupMenuItem(value: 'undo', child: Text('Undo move')),
                        PopupMenuItem(value: 'reset', child: Text('New game'))
                      ])
            ]),
        body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
          final boardSize = (constraints.maxWidth - 28).clamp(260.0, 620.0);
          return ListView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
              children: [
                MosaicCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 12),
                    child: Row(children: [
                      const CircleAvatar(
                          radius: 17,
                          backgroundColor: Color(0xFF253241),
                          child: Icon(Icons.person, size: 18)),
                      const SizedBox(width: 10),
                      const Expanded(
                          child: Text('Black',
                              style: TextStyle(fontWeight: FontWeight.w700))),
                      Text(
                          _game.turn == chess_lib.Chess.BLACK
                              ? 'YOUR TURN'
                              : '',
                          style: const TextStyle(
                              color: MosaicColors.cyan,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1))
                    ])),
                const SizedBox(height: 10),
                Center(
                    child: SizedBox(
                        width: boardSize,
                        height: boardSize,
                        child: _ChessBoard(
                            game: _game,
                            flipped: _flipped,
                            selected: _selected,
                            targets: _targets,
                            onTap: _tapSquare))),
                const SizedBox(height: 10),
                MosaicCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 12),
                    child: Row(children: [
                      const CircleAvatar(
                          radius: 17,
                          backgroundColor: Color(0xFF253241),
                          child: Icon(Icons.person, size: 18)),
                      const SizedBox(width: 10),
                      const Expanded(
                          child: Text('White',
                              style: TextStyle(fontWeight: FontWeight.w700))),
                      Text(
                          _game.turn == chess_lib.Chess.WHITE
                              ? 'YOUR TURN'
                              : '',
                          style: const TextStyle(
                              color: MosaicColors.cyan,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1))
                    ])),
                if (_status != null)
                  Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: MosaicCard(
                          child: Text(_status!,
                              style: const TextStyle(
                                  color: MosaicColors.green,
                                  fontWeight: FontWeight.w800)))),
                if (!widget.localGame && widget.gameId != null)
                  Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: const Text(
                          'Game created. Live server move synchronization is part of the WebSocket port.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: MosaicColors.muted, fontSize: 11))),
                const SizedBox(height: 12),
                Text(_game.getHistory().join('  '),
                    style: const TextStyle(
                        color: MosaicColors.muted, fontFamily: 'monospace'),
                    textAlign: TextAlign.center),
              ]);
        })),
      );
}

class _ChessBoard extends StatelessWidget {
  const _ChessBoard(
      {required this.game,
      required this.flipped,
      required this.selected,
      required this.targets,
      required this.onTap});
  final chess_lib.Chess game;
  final bool flipped;
  final String? selected;
  final Set<String> targets;
  final ValueChanged<String> onTap;
  static const glyphs = <String, String>{
    'K': '♔',
    'Q': '♕',
    'R': '♖',
    'B': '♗',
    'N': '♘',
    'P': '♙',
    'k': '♚',
    'q': '♛',
    'r': '♜',
    'b': '♝',
    'n': '♞',
    'p': '♟'
  };

  @override
  Widget build(BuildContext context) {
    final files = flipped ? 'hgfedcba' : 'abcdefgh';
    final ranks = flipped ? '12345678' : '87654321';
    return ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Column(
            children: List.generate(
                8,
                (row) => Expanded(
                        child: Row(
                            children: List.generate(8, (column) {
                      final file = files[column];
                      final rank = ranks[row];
                      final square = '$file$rank';
                      final piece = game.get(square);
                      final light = game.square_color(square) == 'light';
                      final color = square == selected
                          ? const Color(0xFFB7C94D)
                          : targets.contains(square)
                              ? (piece == null
                                  ? const Color(0xFF8DA54C)
                                  : const Color(0xFFD66A68))
                              : light
                                  ? const Color(0xFFE7E5D5)
                                  : const Color(0xFF77916B);
                      final symbol = piece == null
                          ? ''
                          : glyphs[piece.color == chess_lib.Chess.WHITE
                                  ? piece.type.name.toUpperCase()
                                  : piece.type.name] ??
                              '';
                      return Expanded(
                          child: GestureDetector(
                              onTap: () => onTap(square),
                              child: Container(
                                  color: color,
                                  child: Stack(fit: StackFit.expand, children: [
                                    if (piece != null)
                                      Center(
                                          child: FittedBox(
                                              child: Text(symbol,
                                                  style: TextStyle(
                                                      fontSize: 48,
                                                      color: piece.color ==
                                                              chess_lib
                                                                  .Chess.WHITE
                                                          ? const Color(
                                                              0xFFF8F7EF)
                                                          : const Color(
                                                              0xFF18201A),
                                                      shadows: const [
                                                        Shadow(
                                                            color:
                                                                Colors.black54,
                                                            blurRadius: 2,
                                                            offset:
                                                                Offset(1, 2))
                                                      ])))),
                                    if (targets.contains(square) &&
                                        piece == null)
                                      Center(
                                          child: Container(
                                              width: 13,
                                              height: 13,
                                              decoration: BoxDecoration(
                                                  color: const Color(0xFF243323)
                                                      .withValues(alpha: .35),
                                                  shape: BoxShape.circle))),
                                    if (column == 0)
                                      Positioned(
                                          left: 2,
                                          top: 1,
                                          child: Text(rank,
                                              style: TextStyle(
                                                  fontSize: 9,
                                                  color: light
                                                      ? const Color(0xFF77916B)
                                                      : const Color(0xFFE7E5D5),
                                                  fontWeight:
                                                      FontWeight.bold))),
                                    if (row == 7)
                                      Positioned(
                                          right: 3,
                                          bottom: 1,
                                          child: Text(file,
                                              style: TextStyle(
                                                  fontSize: 9,
                                                  color: light
                                                      ? const Color(0xFF77916B)
                                                      : const Color(0xFFE7E5D5),
                                                  fontWeight:
                                                      FontWeight.bold))),
                                  ]))));
                    }))))));
  }
}

class DailyPuzzleScreen extends StatefulWidget {
  const DailyPuzzleScreen({super.key});
  @override
  State<DailyPuzzleScreen> createState() => _DailyPuzzleScreenState();
}

class _DailyPuzzleScreenState extends State<DailyPuzzleScreen> {
  final ApiClient _api = ApiClient();
  chess_lib.Chess? _game;
  Map<String, dynamic>? _puzzle;
  String? _selected;
  Set<String> _targets = {};
  String? _message;
  String? _error;
  bool _loading = true;
  bool _sending = false;
  late DateTime _started;
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _api.getJson('puzzles/daily');
      final puzzle = data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : data;
      final game = chess_lib.Chess.fromFEN(puzzle['fen'] as String);
      final initial = (puzzle['initial_move'] ?? '').toString();
      if (initial.length >= 4) {
        game.move({
          'from': initial.substring(0, 2),
          'to': initial.substring(2, 4),
          if (initial.length > 4) 'promotion': initial.substring(4, 5)
        });
      }
      if (mounted) {
        setState(() {
          _puzzle = puzzle;
          _game = game;
          _flipped = ((puzzle['fen'] as String).split(' ').length > 1) &&
              (puzzle['fen'] as String).split(' ')[1] == 'w';
          _started = DateTime.now();
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _loading = false;
        });
      }
    }
  }

  void _tap(String square) {
    if (_game == null || _sending) return;
    final game = _game!;
    final piece = game.get(square);
    if (_selected == null) {
      if (piece == null) return;
      setState(() {
        _selected = square;
        _targets = game
            .generate_moves({'square': square})
            .map((m) => m.toAlgebraic)
            .toSet();
      });
      return;
    }
    if (_targets.contains(square)) {
      _submitMove(_selected!, square);
    } else if (piece != null) {
      setState(() {
        _selected = square;
        _targets = game
            .generate_moves({'square': square})
            .map((m) => m.toAlgebraic)
            .toSet();
      });
    } else {
      setState(() {
        _selected = null;
        _targets = {};
      });
    }
  }

  Future<void> _submitMove(String from, String to) async {
    final game = _game!;
    final piece = game.get(from);
    final promotion = piece?.type == chess_lib.Chess.PAWN &&
            (to.endsWith('8') || to.endsWith('1'))
        ? 'q'
        : null;
    final before = game.generate_fen();
    final move = {
      'from': from,
      'to': to,
      if (promotion != null) 'promotion': promotion
    };
    game.move(move);
    final uci = '$from$to${promotion ?? ''}';
    setState(() {
      _sending = true;
      _selected = null;
      _targets = {};
      _message = 'Checking your move…';
    });
    try {
      final response = await _api.postJson('puzzles/daily/attempt', body: {
        'puzzle_id': _puzzle?['puzzle_id'],
        'move': uci,
        'time_taken_ms': DateTime.now().difference(_started).inMilliseconds,
      });
      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
      final correct = data['correct'] == true;
      if (!correct) {
        game.load(before);
      } else {
        final next = (data['next_move'] ?? '').toString();
        if (next.length >= 4) {
          game.move({
            'from': next.substring(0, 2),
            'to': next.substring(2, 4),
            if (next.length > 4) 'promotion': next.substring(4, 5)
          });
        }
      }
      if (mounted) {
        setState(() {
          _message = data['message']?.toString() ??
              (data['solved'] == true
                  ? 'Puzzle solved! Great work.'
                  : correct
                      ? 'Good move. Keep going!'
                      : 'Not quite. Try another move.');
          if (data['solved'] == true) {
            _message =
                'Puzzle solved! Rating change: ${data['rating_change'] ?? 0}';
          }
        });
      }
    } catch (error) {
      game.load(before);
      if (mounted) setState(() => _message = error.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _hint() async {
    if (_puzzle == null) return;
    try {
      final result = await _api.postJson('puzzles/daily/hint',
          body: {'puzzle_id': _puzzle!['puzzle_id']});
      final data = result['data'] is Map<String, dynamic>
          ? result['data'] as Map<String, dynamic>
          : result;
      if (mounted) {
        setState(() => _message =
            data['message']?.toString() ?? 'Look for a forcing move.');
      }
    } catch (error) {
      if (mounted) setState(() => _message = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Daily puzzle',
                style: TextStyle(fontWeight: FontWeight.w800)),
            actions: [
              IconButton(onPressed: _load, icon: const Icon(Icons.refresh))
            ]),
        body: SafeArea(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: MosaicColors.cyan))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                    children: [
                        if (_error != null)
                          MosaicCard(
                              child: Column(children: [
                            Text(_error!,
                                style:
                                    const TextStyle(color: Color(0xFFF87171))),
                            const SizedBox(height: 10),
                            OutlinedButton(
                                onPressed: _load,
                                child: const Text('Try again'))
                          ]))
                        else if (_game != null) ...[
                          MosaicCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 12),
                              child: Row(children: [
                                const Icon(Icons.extension,
                                    color: MosaicColors.cyan),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Text(
                                        'Puzzle rating ${_puzzle?['rating'] ?? '—'}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800))),
                                Text(
                                    'Streak ${_puzzle?['current_streak'] ?? 0}',
                                    style: const TextStyle(
                                        color: MosaicColors.amber,
                                        fontWeight: FontWeight.w800))
                              ])),
                          const SizedBox(height: 12),
                          Center(child:
                              LayoutBuilder(builder: (context, constraints) {
                            final size =
                                (constraints.maxWidth - 4).clamp(260.0, 560.0);
                            return SizedBox(
                                width: size,
                                height: size,
                                child: _ChessBoard(
                                    game: _game!,
                                    flipped: _flipped,
                                    selected: _selected,
                                    targets: _targets,
                                    onTap: _tap));
                          })),
                          const SizedBox(height: 12),
                          if (_message != null)
                            MosaicCard(
                                child: Text(_message!,
                                    style: TextStyle(
                                        color: _message!.contains('solved')
                                            ? MosaicColors.green
                                            : MosaicColors.text,
                                        fontWeight: FontWeight.w700))),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(
                                child: OutlinedButton.icon(
                                    onPressed: _sending ? null : _hint,
                                    icon: const Icon(Icons.lightbulb_outline),
                                    label: const Text('Hint'))),
                            const SizedBox(width: 10),
                            Expanded(
                                child: OutlinedButton.icon(
                                    onPressed: _sending ? null : _showSolution,
                                    icon: const Icon(Icons.visibility_outlined),
                                    label: const Text('Solution')))
                          ]),
                          if (_sending)
                            const Padding(
                                padding: EdgeInsets.all(14),
                                child: Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: MosaicColors.cyan))),
                        ],
                      ])),
      );

  Future<void> _showSolution() async {
    if (_puzzle == null) return;
    try {
      final response = await _api.postJson('puzzles/daily/solution',
          body: {'puzzle_id': _puzzle!['puzzle_id']});
      if (mounted) {
        setState(() =>
            _message = 'Solution loaded: ${response['data'] ?? response}');
      }
    } catch (error) {
      if (mounted) setState(() => _message = error.toString());
    }
  }
}

class PuzzleRushScreen extends StatefulWidget {
  const PuzzleRushScreen({super.key, required this.api});
  final ApiClient api;
  @override
  State<PuzzleRushScreen> createState() => _PuzzleRushScreenState();
}

class _PuzzleRushScreenState extends State<PuzzleRushScreen> {
  bool _busy = false;
  String? _status;
  Map<String, dynamic>? _session;

  Future<void> _start(String mode) async {
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final response =
          await widget.api.postJson('puzzles/rush/start', body: {'mode': mode});
      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
      if (mounted) {
        setState(() {
          _session = data;
          _status = 'Session started';
        });
      }
    } catch (error) {
      if (mounted) setState(() => _status = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenScaffold(
      title: 'Puzzle Rush',
      subtitle:
          'Solve as many puzzles as you can before three strikes. Choose a pace and start your run.',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final mode in [
          ('3min', '3 minutes', 'A quick tactical sprint.'),
          ('5min', '5 minutes', 'A longer run to build your score.'),
          ('survival', 'Survival', 'Keep going until you miss.')
        ]) ...[
          FeatureTile(
              title: mode.$2,
              subtitle: mode.$3,
              icon: Icons.bolt,
              onTap: _busy ? () {} : () => _start(mode.$1),
              trailing: const Icon(Icons.play_arrow, color: MosaicColors.cyan)),
          const SizedBox(height: 10),
        ],
        if (_busy)
          const Center(
              child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(color: MosaicColors.cyan))),
        if (_status != null)
          Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(_status!,
                  style: const TextStyle(color: MosaicColors.muted))),
        if (_session != null) ...[
          const SizedBox(height: 12),
          MosaicCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Eyebrow('Active rush'),
                const SizedBox(height: 8),
                Text(
                    'Score ${_session!['score'] ?? 0}  •  Strikes ${_session!['strikes_left'] ?? 3}',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 7),
                Text('Session ${_session!['session_id'] ?? ''}',
                    style: const TextStyle(
                        color: MosaicColors.muted, fontSize: 12)),
                const SizedBox(height: 12),
                ApiDataPanel(
                    api: widget.api,
                    endpoint: 'puzzles/rush/stats',
                    label: 'Load rush stats')
              ]))
        ],
      ]));
}

class MiniMatesScreen extends StatelessWidget {
  const MiniMatesScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenScaffold(
      title: 'Mini Mates',
      subtitle: 'Learn checkmate patterns one level at a time.',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const MosaicCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Eyebrow('Mini Mates'),
          SizedBox(height: 8),
          Text('Small boards. Big ideas.',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          SizedBox(height: 6),
          Text('Work through bite-sized mate-in-one and mate-in-two positions.',
              style: TextStyle(color: MosaicColors.muted, height: 1.4))
        ])),
        const SizedBox(height: 14),
        for (var i = 1; i <= 8; i++)
          Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: FeatureTile(
                  title: 'Level $i',
                  subtitle: i == 1 ? 'Ready to play' : 'Mate in ${i % 2 + 1}',
                  icon: i == 1 ? Icons.play_circle_outline : Icons.lock_outline,
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => ChessGameScreen(
                              title: 'Mini Mates • Level $i',
                              localGame: true))))),
      ]));
}

class BotSetupScreen extends StatelessWidget {
  const BotSetupScreen({super.key, required this.api});
  final ApiClient api;
  @override
  Widget build(BuildContext context) => ScreenScaffold(
      title: 'Choose a bot',
      subtitle: 'Practice against computer opponents with different strengths.',
      child: Column(children: [
        ApiDataPanel(api: api, endpoint: 'api/bots', label: 'Load bots'),
        const SizedBox(height: 12),
        for (final bot in [
          ('Rookie', '800'),
          ('Tactician', '1200'),
          ('Strategist', '1600'),
          ('Grandmaster', '2000')
        ])
          Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: FeatureTile(
                  title: bot.$1,
                  subtitle: 'Rating ${bot.$2}',
                  icon: Icons.smart_toy_outlined,
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => ChessGameScreen(
                              title: 'Play ${bot.$1}', localGame: true))))),
      ]));
}

class PlayWithFriendScreen extends StatefulWidget {
  const PlayWithFriendScreen({super.key, required this.api});
  final ApiClient api;
  @override
  State<PlayWithFriendScreen> createState() => _PlayWithFriendScreenState();
}

class _PlayWithFriendScreenState extends State<PlayWithFriendScreen> {
  final _code = TextEditingController();
  String? _shareCode;
  String? _error;
  bool _busy = false;

  Future<void> _createInvite() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await widget.api.postJson('api/v1/invite', body: {
        'time_control_minutes': 5,
        'increment_seconds': 0,
        'color': 'random',
        'rated': false,
        'public_spectators': false,
      });
      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
      final code = data['code'] ?? data['invite_code'] ?? data['inviteCode'];
      if (code == null) {
        throw const ApiException('The server did not return an invite code.');
      }
      if (mounted) setState(() => _shareCode = code.toString());
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinInvite() async {
    final code = _code.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.getJson('api/v1/invite/${Uri.encodeComponent(code)}');
      final response = await widget.api
          .postJson('api/v1/invite/${Uri.encodeComponent(code)}/join');
      final data = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
      final gameId = data['game_id'] ?? data['gameId'];
      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => ChessGameScreen(
              title: 'Friend game',
              localGame: false,
              gameId: gameId?.toString())));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScreenScaffold(
      title: 'Play with a friend',
      subtitle:
          'Challenge someone you know with a shareable game link, or join their game with a code.',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MosaicCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              const Eyebrow('Create invite'),
              const SizedBox(height: 8),
              const Text(
                  'Create a challenge and send the link to your friend.'),
              const SizedBox(height: 13),
              PrimaryAction(
                  label: _busy ? 'Please wait…' : 'Create game link',
                  onPressed: _busy ? null : _createInvite,
                  icon: Icons.link)
            ])),
        if (_shareCode != null) ...[
          const SizedBox(height: 10),
          MosaicCard(
              child: SelectableText('Invite code: $_shareCode',
                  style: const TextStyle(
                      color: MosaicColors.cyan, fontWeight: FontWeight.w800)))
        ],
        const SizedBox(height: 14),
        MosaicCard(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              const Eyebrow('Join invite'),
              const SizedBox(height: 9),
              TextField(
                  controller: _code,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                      labelText: 'Invite code', prefixIcon: Icon(Icons.tag))),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                  onPressed:
                      _busy || _code.text.trim().isEmpty ? null : _joinInvite,
                  icon: const Icon(Icons.login),
                  label: const Text('Join game'))
            ])),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: Color(0xFFF87171)))
        ],
      ]));
}

class SimpleFeatureScreen extends StatelessWidget {
  const SimpleFeatureScreen(
      {super.key, required this.title, required this.description});
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) => ScreenScaffold(
      title: title,
      subtitle: description,
      child: const MosaicCard(
          child: Text(
              'This feature screen is awaiting its complete MOSAIC feature implementation.',
              style: TextStyle(color: MosaicColors.muted, height: 1.5))));
}
