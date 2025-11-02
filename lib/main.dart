import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MemoryPulseXDeluxe());

class MemoryPulseXDeluxe extends StatelessWidget {
  const MemoryPulseXDeluxe({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Memory Pulse X: Deluxe",
      theme: ThemeData.dark(useMaterial3: true),
      home: const MainMenu(),
    );
  }
}

/// ---------------- GLOBAL SETTINGS ----------------
class GameSettings {
  static double speed = 1.0;
  static Color accent = Colors.purpleAccent;
  static String theme = "Neon";
}

/// ---------------- ANIMATED BACKGROUND ----------------
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Color> gradientColors;

  @override
  void initState() {
    super.initState();
    gradientColors = [
      Colors.black,
      GameSettings.accent.withOpacity(0.3),
      Colors.black,
    ];
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                gradientColors[0],
                gradientColors[1].withOpacity(
                  0.4 + 0.4 * sin(_controller.value * 2 * pi),
                ),
                gradientColors[2],
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

/// ---------------- MAIN MENU ----------------
class MainMenu extends StatefulWidget {
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> with TickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  void _goTo(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: Tween(begin: 0.9, end: 1.1).animate(
                    CurvedAnimation(parent: _anim, curve: Curves.easeInOut),
                  ),
                  child: const Text(
                    "⚡ MEMORY PULSE X ⚡",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(blurRadius: 30, color: Colors.purpleAccent),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 70),
                _menuButton("▶ PLAY", () => _goTo(const DifficultyMenu())),
                _menuButton(
                  "🏆 LEADERBOARD",
                  () => _goTo(const LeaderboardPage()),
                ),
                _menuButton(
                  "🔥 DAILY CHALLENGE",
                  () => _goTo(const DailyChallengePage()),
                ),
                _menuButton("⚙ SETTINGS", () => _goTo(const SettingsPage())),
                _menuButton("ℹ ABOUT", () => _goTo(const AboutPage())),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuButton(String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: GameSettings.accent,
          padding: const EdgeInsets.symmetric(horizontal: 70, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        onPressed: onTap,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}

/// ---------------- DIFFICULTY MENU ----------------
class DifficultyMenu extends StatelessWidget {
  const DifficultyMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Select Difficulty"),
          backgroundColor: Colors.transparent,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _diffBtn(context, "EASY", false),
              _diffBtn(context, "HARD", true),
              _diffBtn(context, "INSANE 🔥", true, insane: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _diffBtn(
    BuildContext context,
    String text,
    bool hard, {
    bool insane = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:
              insane ? Colors.redAccent : GameSettings.accent.withOpacity(0.9),
          padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (_) => MemoryPulseGame(hardMode: hard, insaneMode: insane),
            ),
          );
        },
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}

/// ---------------- SETTINGS PAGE ----------------
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  double speed = GameSettings.speed;
  Color accent = GameSettings.accent;

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Settings"),
          backgroundColor: Colors.transparent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                "⚡ Game Speed",
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
              Slider(
                value: speed,
                onChanged: (v) => setState(() => speed = v),
                min: 0.5,
                max: 2.0,
                divisions: 3,
                label:
                    speed == 1
                        ? "Normal"
                        : speed < 1
                        ? "Slow"
                        : "Fast",
              ),
              const SizedBox(height: 25),
              const Text(
                "🎨 Accent Color",
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: [
                  _colorBtn(Colors.purpleAccent),
                  _colorBtn(Colors.blueAccent),
                  _colorBtn(Colors.greenAccent),
                  _colorBtn(Colors.redAccent),
                  _colorBtn(Colors.amberAccent),
                ],
              ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: GameSettings.accent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 18,
                  ),
                ),
                onPressed: () {
                  GameSettings.speed = speed;
                  GameSettings.accent = accent;
                  Navigator.pop(context);
                },
                child: const Text(
                  "SAVE",
                  style: TextStyle(color: Colors.black, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorBtn(Color c) => GestureDetector(
    onTap: () => setState(() => accent = c),
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(
          color: accent == c ? Colors.white : Colors.transparent,
          width: 2,
        ),
      ),
    ),
  );
}

/// ---------------- LEADERBOARD PAGE ----------------
class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  List<int> scores = [];

  @override
  void initState() {
    super.initState();
    _loadScores();
  }

  Future<void> _loadScores() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('leaderboard') ?? [];
    setState(() => scores = data.map(int.parse).toList());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("🏆 Leaderboard"),
          backgroundColor: Colors.transparent,
        ),
        body:
            scores.isEmpty
                ? const Center(
                  child: Text(
                    "No scores yet.",
                    style: TextStyle(color: Colors.white54, fontSize: 18),
                  ),
                )
                : ListView.builder(
                  itemCount: scores.length,
                  itemBuilder:
                      (_, i) => ListTile(
                        leading: Text(
                          "#${i + 1}",
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 20,
                          ),
                        ),
                        title: Text(
                          "Score: ${scores[i]}",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 18,
                          ),
                        ),
                      ),
                ),
      ),
    );
  }
}

/// ---------------- DAILY CHALLENGE PAGE ----------------
class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({super.key});

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage> {
  String todayKey = DateTime.now().toString().substring(0, 10);
  bool completed = false;

  @override
  void initState() {
    super.initState();
    _checkChallenge();
  }

  Future<void> _checkChallenge() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => completed = prefs.getBool("daily_$todayKey") ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("🔥 Daily Challenge"),
          backgroundColor: Colors.transparent,
        ),
        body: Center(
          child:
              completed
                  ? const Text(
                    "✅ You already completed today's challenge!",
                    style: TextStyle(color: Colors.greenAccent, fontSize: 18),
                  )
                  : ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => MemoryPulseGame(
                                hardMode: true,
                                dailyMode: true,
                              ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 60,
                        vertical: 20,
                      ),
                    ),
                    child: const Text(
                      "START CHALLENGE",
                      style: TextStyle(color: Colors.black, fontSize: 18),
                    ),
                  ),
        ),
      ),
    );
  }
}

/// ---------------- ABOUT PAGE ----------------
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("About"),
          backgroundColor: Colors.transparent,
        ),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            "💡 Memory Pulse X: Deluxe Edition\n\n"
            "Train your mind, boost focus, and test your limits.\n\n"
            "• Offline & No Ads\n"
            "• Smooth Neon Effects\n"
            "• Leaderboard + Daily Challenge\n\n"
            "Developed entirely in Flutter with love ❤️",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
// ========================== GAME LOGIC =============================

class MemoryPulseGame extends StatefulWidget {
  final bool hardMode;
  final bool insaneMode;
  final bool dailyMode;

  const MemoryPulseGame({
    super.key,
    required this.hardMode,
    this.insaneMode = false,
    this.dailyMode = false,
  });

  @override
  State<MemoryPulseGame> createState() => _MemoryPulseGameState();
}

class _MemoryPulseGameState extends State<MemoryPulseGame>
    with TickerProviderStateMixin {
  final Random random = Random();
  List<int> sequence = [];
  List<int> playerInput = [];
  bool showing = false;
  int activeIndex = -1;
  int level = 1;
  int score = 0;
  int highScore = 0;
  int combo = 0;
  bool gameOver = false;
  String message = "Eslab qol!";
  double progress = 0;
  late int gridCount;

  late AnimationController waveAnim;
  late SharedPreferences prefs;

  @override
  void initState() {
    super.initState();
    gridCount = widget.insaneMode ? 16 : (widget.hardMode ? 12 : 9);
    waveAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _initPrefs();
    _loadGame();
    Future.delayed(const Duration(milliseconds: 500), () => _startGame());
  }

  Future<void> _initPrefs() async {
    prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt("highScoreDeluxe") ?? 0;
    setState(() {});
  }

  // ------------------- SAVE & RESUME -------------------
  Future<void> _loadGame() async {
    final saved = prefs.getStringList("savedGame");
    if (saved != null && saved.isNotEmpty) {
      sequence = saved.map(int.parse).toList();
      score = prefs.getInt("savedScore") ?? 0;
      level = prefs.getInt("savedLevel") ?? 1;
    }
  }

  Future<void> _saveGame() async {
    await prefs.setStringList(
      "savedGame",
      sequence.map((e) => e.toString()).toList(),
    );
    await prefs.setInt("savedScore", score);
    await prefs.setInt("savedLevel", level);
  }

  // ------------------- GAME START -------------------
  Future<void> _startGame() async {
    setState(() {
      playerInput.clear();
      showing = true;
      message = "Eslab qol!";
      gameOver = false;
    });
    sequence.add(random.nextInt(gridCount));
    await _showSequence();
  }

  Future<void> _showSequence() async {
    showing = true;
    playerInput.clear();
    for (int i = 0; i < sequence.length; i++) {
      await _highlight(sequence[i]);
    }
    showing = false;
    setState(() => message = "Endi sen navbating!");
  }

  Future<void> _highlight(int i) async {
    setState(() => activeIndex = i);
    await Future.delayed(
      Duration(milliseconds: (350 / GameSettings.speed).round()),
    );
    setState(() => activeIndex = -1);
    await Future.delayed(
      Duration(milliseconds: (150 / GameSettings.speed).round()),
    );
  }

  // ------------------- HANDLE PLAYER TAP -------------------
  void _handleTap(int index) {
    if (showing || gameOver) return;
    HapticFeedback.lightImpact();
    playerInput.add(index);
    int pos = playerInput.length - 1;

    // xato bo‘lsa
    if (playerInput[pos] != sequence[pos]) {
      setState(() {
        gameOver = true;
        message = "❌ Xato!";
      });
      _saveHighScore();
      Future.delayed(const Duration(milliseconds: 1000), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => GameOverScreen(score: score, highScore: highScore),
          ),
        );
      });
      return;
    }

    // to‘g‘ri ketmoqda
    if (pos == sequence.length - 1) {
      combo++;
      int bonus = (combo >= 3) ? 2 : 1;
      int gained = level * 20 * bonus;
      setState(() {
        score += gained;
        level++;
        message =
            combo >= 3 ? "🔥 Combo x$combo +$gained!" : "✅ Zo‘r! +$gained";
      });
      _saveGame();
      Future.delayed(const Duration(milliseconds: 700), () {
        sequence.add(random.nextInt(gridCount));
        _showSequence();
      });
    } else {
      setState(() => progress = playerInput.length / sequence.length);
    }
  }

  Future<void> _saveHighScore() async {
    if (score > highScore) {
      highScore = score;
      await prefs.setInt("highScoreDeluxe", score);

      // leaderboard update
      List<String> data = prefs.getStringList("leaderboard") ?? [];
      data.add(score.toString());
      data.sort((a, b) => int.parse(b).compareTo(int.parse(a)));
      if (data.length > 10) data = data.sublist(0, 10);
      await prefs.setStringList("leaderboard", data);

      // daily challenge clear
      if (widget.dailyMode) {
        String key = "daily_${DateTime.now().toString().substring(0, 10)}";
        prefs.setBool(key, true);
      }
    }
  }

  @override
  void dispose() {
    waveAnim.dispose();
    super.dispose();
  }

  // ------------------- UI -------------------
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: waveAnim,
      builder: (_, __) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              // BACKGROUND EFFECT
              Positioned.fill(
                child: CustomPaint(
                  painter: _WavePainter(
                    waveAnim.value,
                    GameSettings.accent.withOpacity(0.5),
                  ),
                ),
              ),

              SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      "⚡ MEMORY PULSE X ⚡",
                      style: TextStyle(
                        fontSize: 22,
                        color: GameSettings.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Level: $level | Score: $score | Combo: x$combo",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: LinearProgressIndicator(
                        value: progress,
                        color: GameSettings.accent,
                        backgroundColor: Colors.white24,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(25),
                        itemCount: gridCount,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              widget.insaneMode ? 4 : (widget.hardMode ? 4 : 3),
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                        ),
                        itemBuilder: (context, i) {
                          bool active = i == activeIndex;
                          return GestureDetector(
                            onTap: () => _handleTap(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color:
                                    active
                                        ? GameSettings.accent
                                        : GameSettings.accent.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  if (active)
                                    BoxShadow(
                                      color: GameSettings.accent,
                                      blurRadius: 30,
                                      spreadRadius: 6,
                                    ),
                                ],
                              ),
                              child: Center(
                                child: AnimatedScale(
                                  scale: active ? 1.2 : 1.0,
                                  duration: const Duration(milliseconds: 200),
                                  child: Text(
                                    active ? "★" : "",
                                    style: const TextStyle(
                                      fontSize: 28,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Text(
                      message,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ------------------- BACKGROUND PAINTER -------------------
class _WavePainter extends CustomPainter {
  final double t;
  final Color color;

  _WavePainter(this.t, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    for (int i = 0; i < 3; i++) {
      final path = Path();
      for (double x = 0; x <= size.width; x++) {
        double y = size.height / 2 + sin((x / 60) + (t * 2 * pi) + i) * 40;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, paint..color = color.withOpacity(0.3 + i * 0.2));
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}

// ------------------- GAME OVER SCREEN -------------------
class GameOverScreen extends StatelessWidget {
  final int score;
  final int highScore;

  const GameOverScreen({
    super.key,
    required this.score,
    required this.highScore,
  });

  @override
  Widget build(BuildContext context) {
    bool record = score > highScore;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "💀 GAME OVER 💀",
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(blurRadius: 20, color: Colors.redAccent)],
              ),
            ),
            const SizedBox(height: 25),
            Text(
              "Your Score: $score",
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
            Text(
              "High Score: $highScore",
              style: const TextStyle(color: Colors.amber, fontSize: 18),
            ),
            if (record)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  "🎉 NEW RECORD!",
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
              ),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: GameSettings.accent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 18,
                ),
              ),
              onPressed:
                  () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const MainMenu()),
                  ),
              child: const Text(
                "BACK TO MENU",
                style: TextStyle(color: Colors.black, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
