import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const TicTacToeApp());

// ─── THEME ────────────────────────────────────────────────────────────────────
const kBg = Color(0xFFF8F9FA);
const kSurface = Color(0xFFFFFFFF);
const kBorder = Color(0xFFE0E0E0);
const kText = Color(0xFF1A1A2E);
const kTextSoft = Color(0xFF9E9E9E);
const kX = Color(0xFF2563EB); // kék – X
const kO = Color(0xFFDC2626); // piros – O
const kWinHighlight = Color(0xFFFFF176);
const kAccent = Color(0xFF1A1A2E);

// ─── MODELS ───────────────────────────────────────────────────────────────────
enum Player { x, o }

enum GameMode { pvp, pvc }

enum Difficulty { easy, medium, hard }

enum GameStatus { playing, xWins, oWins, draw }

class GameResult {
  final GameStatus status;
  final List<int> winLine; // indices of winning cells
  const GameResult(this.status, [this.winLine = const []]);
}

// ─── APP ──────────────────────────────────────────────────────────────────────
class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        fontFamily: 'Georgia',
        colorScheme: ColorScheme.fromSeed(seedColor: kAccent),
      ),
      home: const MenuScreen(),
    );
  }
}

// ─── MENU SCREEN ──────────────────────────────────────────────────────────────
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  GameMode _mode = GameMode.pvp;
  Difficulty _difficulty = Difficulty.medium;
  late AnimationController _ac;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _ac.forward();
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  void _startGame() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, a, __) =>
            GameScreen(mode: _mode, difficulty: _difficulty),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo
                    _buildLogo(),
                    const SizedBox(height: 48),

                    // Mode selector
                    _SectionLabel(label: 'Játékmód'),
                    const SizedBox(height: 12),
                    _SegmentedPicker<GameMode>(
                      options: const [GameMode.pvp, GameMode.pvc],
                      labels: const ['Játékos vs Játékos', 'Játékos vs Gép'],
                      icons: const [Icons.people, Icons.smart_toy],
                      selected: _mode,
                      onSelect: (m) => setState(() => _mode = m),
                    ),

                    // Difficulty (only PvC)
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: _mode == GameMode.pvc
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 28),
                                _SectionLabel(label: 'Nehézség'),
                                const SizedBox(height: 12),
                                _DifficultyPicker(
                                  selected: _difficulty,
                                  onSelect: (d) =>
                                      setState(() => _difficulty = d),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),

                    const SizedBox(height: 40),

                    // Start button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _startGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kAccent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Játék indítása',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        // Mini board logo
        SizedBox(
          width: 72,
          height: 72,
          child: CustomPaint(painter: _LogoPainter()),
        ),
        const SizedBox(height: 20),
        const Text(
          'Tic Tac Toe',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: kText,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Klasszikus stratégiai játék',
          style: TextStyle(fontSize: 14, color: kTextSoft),
        ),
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = kBorder
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final s = size.width / 3;
    canvas.drawLine(Offset(s, 4), Offset(s, size.height - 4), p);
    canvas.drawLine(Offset(s * 2, 4), Offset(s * 2, size.height - 4), p);
    canvas.drawLine(Offset(4, s), Offset(size.width - 4, s), p);
    canvas.drawLine(Offset(4, s * 2), Offset(size.width - 4, s * 2), p);
    // X at 0,0
    final xp = Paint()
      ..color = kX
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s * 0.2, s * 0.2), Offset(s * 0.8, s * 0.8), xp);
    canvas.drawLine(Offset(s * 0.8, s * 0.2), Offset(s * 0.2, s * 0.8), xp);
    // O at 1,1
    canvas.drawCircle(
      Offset(s * 1.5, s * 1.5),
      s * 0.3,
      Paint()
        ..color = kO
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // X at 2,2
    canvas.drawLine(Offset(s * 2.2, s * 2.2), Offset(s * 2.8, s * 2.8), xp);
    canvas.drawLine(Offset(s * 2.8, s * 2.2), Offset(s * 2.2, s * 2.8), xp);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: kTextSoft,
      ),
    ),
  );
}

class _SegmentedPicker<T> extends StatelessWidget {
  final List<T> options;
  final List<String> labels;
  final List<IconData> icons;
  final T selected;
  final void Function(T) onSelect;

  const _SegmentedPicker({
    required this.options,
    required this.labels,
    required this.icons,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final sel = options[i] == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(options[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: sel ? kAccent : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icons[i],
                      size: 20,
                      color: sel ? Colors.white : kTextSoft,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : kTextSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DifficultyPicker extends StatelessWidget {
  final Difficulty selected;
  final void Function(Difficulty) onSelect;

  const _DifficultyPicker({required this.selected, required this.onSelect});

  static const _items = [
    (Difficulty.easy, '😌', 'Könnyű', 'Véletlenszerű lépések'),
    (Difficulty.medium, '🤔', 'Közepes', 'Blokkol és nyerni próbál'),
    (Difficulty.hard, '🤖', 'Nehéz', 'Verhetetlen Minimax AI'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _items.map((item) {
        final (diff, emoji, label, desc) = item;
        final sel = selected == diff;
        return GestureDetector(
          onTap: () => onSelect(diff),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: sel ? kAccent : kSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: sel ? kAccent : kBorder,
                width: sel ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: sel ? Colors.white : kText,
                        ),
                      ),
                      Text(
                        desc,
                        style: TextStyle(
                          fontSize: 11,
                          color: sel
                              ? Colors.white.withValues(alpha: 0.7)
                              : kTextSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                if (sel)
                  const Icon(Icons.check_circle, color: Colors.white, size: 20),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── GAME SCREEN ──────────────────────────────────────────────────────────────
class GameScreen extends StatefulWidget {
  final GameMode mode;
  final Difficulty difficulty;

  const GameScreen({super.key, required this.mode, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  List<Player?> _board = List.filled(9, null);
  Player _current = Player.x;
  GameResult _result = const GameResult(GameStatus.playing);
  bool _aiThinking = false;
  int _scoreX = 0;
  int _scoreO = 0;
  int _scoreDraw = 0;

  late AnimationController _cellAnimController;
  late List<AnimationController> _cellControllers;
  late List<Animation<double>> _cellAnims;

  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _cellControllers = List.generate(
      9,
      (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 300),
      ),
    );
    _cellAnims = _cellControllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.elasticOut))
        .toList();
    _cellAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    for (final c in _cellControllers) {
      c.dispose();
    }
    _cellAnimController.dispose();
    super.dispose();
  }

  // ─── GAME LOGIC ─────────────────────────────────────────────────────────────

  void _tap(int index) {
    if (_board[index] != null) return;
    if (_result.status != GameStatus.playing) return;
    if (_aiThinking) return;
    // In PvC, only X can tap
    if (widget.mode == GameMode.pvc && _current == Player.o) return;

    _place(index);

    if (widget.mode == GameMode.pvc && _result.status == GameStatus.playing) {
      _triggerAI();
    }
  }

  void _place(int index) {
    setState(() {
      _board[index] = _current;
      _cellControllers[index].forward(from: 0);
      _result = _checkResult(_board);

      if (_result.status == GameStatus.playing) {
        _current = _current == Player.x ? Player.o : Player.x;
      } else {
        _updateScore();
      }
    });
  }

  void _updateScore() {
    if (_result.status == GameStatus.xWins) _scoreX++;
    if (_result.status == GameStatus.oWins) _scoreO++;
    if (_result.status == GameStatus.draw) _scoreDraw++;
  }

  void _triggerAI() {
    setState(() => _aiThinking = true);
    final delay = widget.difficulty == Difficulty.easy ? 400 : 600;
    Future.delayed(Duration(milliseconds: delay), () {
      if (!mounted) return;
      final move = _getAIMove();
      if (move != -1) _place(move);
      setState(() => _aiThinking = false);
    });
  }

  int _getAIMove() {
    switch (widget.difficulty) {
      case Difficulty.easy:
        return _randomMove();
      case Difficulty.medium:
        return _mediumMove();
      case Difficulty.hard:
        return _minimaxMove();
    }
  }

  int _randomMove() {
    final empty = _emptyIndices(_board);
    if (empty.isEmpty) return -1;
    return empty[_random.nextInt(empty.length)];
  }

  int _mediumMove() {
    // 1. Win if possible
    final win = _findWinningMove(_board, Player.o);
    if (win != -1) return win;
    // 2. Block X from winning
    final block = _findWinningMove(_board, Player.x);
    if (block != -1) return block;
    // 3. Take center
    if (_board[4] == null) return 4;
    // 4. Random
    return _randomMove();
  }

  int _minimaxMove() {
    int bestScore = -999;
    int bestMove = -1;
    for (int i = 0; i < 9; i++) {
      if (_board[i] == null) {
        final b = List<Player?>.from(_board);
        b[i] = Player.o;
        final score = _minimax(b, false, 0);
        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }
    return bestMove;
  }

  int _minimax(List<Player?> board, bool isMaximizing, int depth) {
    final result = _checkResult(board);
    if (result.status == GameStatus.oWins) return 10 - depth;
    if (result.status == GameStatus.xWins) return depth - 10;
    if (result.status == GameStatus.draw) return 0;

    if (isMaximizing) {
      int best = -999;
      for (int i = 0; i < 9; i++) {
        if (board[i] == null) {
          board[i] = Player.o;
          best = max(best, _minimax(board, false, depth + 1));
          board[i] = null;
        }
      }
      return best;
    } else {
      int best = 999;
      for (int i = 0; i < 9; i++) {
        if (board[i] == null) {
          board[i] = Player.x;
          best = min(best, _minimax(board, true, depth + 1));
          board[i] = null;
        }
      }
      return best;
    }
  }

  int _findWinningMove(List<Player?> board, Player player) {
    for (int i = 0; i < 9; i++) {
      if (board[i] == null) {
        final b = List<Player?>.from(board);
        b[i] = player;
        if (_checkResult(b).status != GameStatus.playing &&
            _checkResult(b).status != GameStatus.draw) {
          return i;
        }
      }
    }
    return -1;
  }

  List<int> _emptyIndices(List<Player?> board) => [
    for (int i = 0; i < 9; i++)
      if (board[i] == null) i,
  ];

  static const _lines = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // cols
    [0, 4, 8], [2, 4, 6], // diags
  ];

  GameResult _checkResult(List<Player?> board) {
    for (final line in _lines) {
      final a = board[line[0]], b = board[line[1]], c = board[line[2]];
      if (a != null && a == b && b == c) {
        return GameResult(
          a == Player.x ? GameStatus.xWins : GameStatus.oWins,
          line,
        );
      }
    }
    if (board.every((c) => c != null)) return const GameResult(GameStatus.draw);
    return const GameResult(GameStatus.playing);
  }

  void _resetBoard() {
    setState(() {
      _board = List.filled(9, null);
      _current = Player.x;
      _result = const GameResult(GameStatus.playing);
      _aiThinking = false;
      for (final c in _cellControllers) {
        c.reset();
      }
    });
  }

  void _goToMenu() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, a, __) => const MenuScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  // ─── BUILD ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTopBar(),
                  const SizedBox(height: 24),
                  _buildScoreboard(),
                  const SizedBox(height: 28),
                  _buildStatusBar(),
                  const SizedBox(height: 20),
                  _buildBoard(),
                  const SizedBox(height: 28),
                  _buildBottomButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final modeLabel = widget.mode == GameMode.pvp
        ? 'Játékos vs Játékos'
        : 'Játékos vs Gép';
    final diffLabel = widget.mode == GameMode.pvc
        ? ' · ${['Könnyű', 'Közepes', 'Nehéz'][widget.difficulty.index]}'
        : '';

    return Row(
      children: [
        IconButton(
          onPressed: _goToMenu,
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          color: kText,
          style: IconButton.styleFrom(
            backgroundColor: kSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: kBorder),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '$modeLabel$diffLabel',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: kText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreboard() {
    final labelX = widget.mode == GameMode.pvp ? 'Játékos X' : 'Te (X)';
    final labelO = widget.mode == GameMode.pvp ? 'Játékos O' : 'Gép (O)';

    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          _ScoreCell(
            label: labelX,
            score: _scoreX,
            color: kX,
            active:
                _result.status == GameStatus.playing && _current == Player.x,
          ),
          Container(width: 1, height: 60, color: kBorder),
          _ScoreCell(
            label: 'Döntetlen',
            score: _scoreDraw,
            color: kTextSoft,
            active: false,
          ),
          Container(width: 1, height: 60, color: kBorder),
          _ScoreCell(
            label: labelO,
            score: _scoreO,
            color: kO,
            active:
                _result.status == GameStatus.playing && _current == Player.o,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    String text;
    Color color;
    IconData? icon;

    switch (_result.status) {
      case GameStatus.playing:
        if (_aiThinking) {
          text = 'Gép gondolkodik...';
          color = kTextSoft;
          icon = Icons.psychology;
        } else {
          final isX = _current == Player.x;
          text = widget.mode == GameMode.pvc
              ? (isX ? 'A te köröd' : 'Gép következik')
              : '${isX ? "X" : "O"} játékos következik';
          color = isX ? kX : kO;
          icon = Icons.radio_button_unchecked;
        }
        break;
      case GameStatus.xWins:
        text = widget.mode == GameMode.pvc ? '🎉 Nyertél!' : 'X játékos nyert!';
        color = kX;
        icon = Icons.emoji_events;
        break;
      case GameStatus.oWins:
        text = widget.mode == GameMode.pvc
            ? '🤖 A gép nyert!'
            : 'O játékos nyert!';
        color = kO;
        icon = widget.mode == GameMode.pvc
            ? Icons.smart_toy
            : Icons.emoji_events;
        break;
      case GameStatus.draw:
        text = 'Döntetlen!';
        color = kTextSoft;
        icon = Icons.handshake;
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(text),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kBorder, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: 9,
            itemBuilder: (_, i) => _buildCell(i),
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int index) {
    final player = _board[index];
    final isWinCell = _result.winLine.contains(index);
    final canTap =
        player == null &&
        _result.status == GameStatus.playing &&
        !_aiThinking &&
        !(widget.mode == GameMode.pvc && _current == Player.o);

    return GestureDetector(
      onTap: () => _tap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isWinCell ? kWinHighlight : kBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isWinCell
                ? kO.withValues(alpha: 0.4)
                : canTap
                ? kBorder
                : kBorder.withValues(alpha: 0.5),
          ),
        ),
        child: player == null
            ? (canTap ? _HoverCell(player: _current) : const SizedBox())
            : ScaleTransition(
                scale: _cellAnims[index],
                child: Center(
                  child: player == Player.x
                      ? _XMark(size: 36)
                      : _OMark(size: 36),
                ),
              ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _resetBoard,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Új kör'),
            style: OutlinedButton.styleFrom(
              foregroundColor: kText,
              side: const BorderSide(color: kBorder, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _scoreX = 0;
                _scoreO = 0;
                _scoreDraw = 0;
              });
              _resetBoard();
            },
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Reset'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── SCORE CELL ───────────────────────────────────────────────────────────────
class _ScoreCell extends StatelessWidget {
  final String label;
  final int score;
  final Color color;
  final bool active;

  const _ScoreCell({
    required this.label,
    required this.score,
    required this.color,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.06) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              '$score',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: kTextSoft),
              textAlign: TextAlign.center,
            ),
            if (active)
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 20,
                height: 3,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── HOVER CELL ───────────────────────────────────────────────────────────────
class _HoverCell extends StatefulWidget {
  final Player player;
  const _HoverCell({required this.player});

  @override
  State<_HoverCell> createState() => _HoverCellState();
}

class _HoverCellState extends State<_HoverCell> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedOpacity(
        opacity: _hovering ? 0.25 : 0,
        duration: const Duration(milliseconds: 150),
        child: Center(
          child: widget.player == Player.x
              ? _XMark(size: 36)
              : _OMark(size: 36),
        ),
      ),
    );
  }
}

// ─── X AND O MARKS ────────────────────────────────────────────────────────────
class _XMark extends StatelessWidget {
  final double size;
  const _XMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _XPainter());
  }
}

class _XPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kX
      ..strokeWidth = size.width * 0.14
      ..strokeCap = StrokeCap.round;
    final pad = size.width * 0.15;
    canvas.drawLine(
      Offset(pad, pad),
      Offset(size.width - pad, size.height - pad),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - pad, pad),
      Offset(pad, size.height - pad),
      paint,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _OMark extends StatelessWidget {
  final double size;
  const _OMark({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _OPainter());
  }
}

class _OPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kO
      ..strokeWidth = size.width * 0.14
      ..style = PaintingStyle.stroke;
    final pad = size.width * 0.12;
    canvas.drawOval(
      Rect.fromLTWH(pad, pad, size.width - pad * 2, size.height - pad * 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
