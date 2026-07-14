import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'models.dart';
import 'progress_service.dart';
import 'game.dart';

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  const ResponsiveContainer({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: child,
      ),
    );
  }
}

class StartScreen extends StatelessWidget {
  const StartScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width < 600;

    List<Widget> children = [
      const Text(
        'Memory Game',
        style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
      if (isNarrow) const SizedBox(height: 40) else const SizedBox(width: 60),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          textStyle: const TextStyle(fontSize: 24),
        ),
        onPressed: () => Navigator.pushNamed(context, '/levels'),
        child: const Text('Play'),
      ),
    ];

    return Scaffold(
      body: ResponsiveContainer(
        child: isNarrow
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: children,
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: children,
              ),
      ),
    );
  }
}

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({Key? key}) : super(key: key);

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select a Level')),
      body: ResponsiveContainer(
        child: ListView.builder(
          itemCount: gameLevels.length,
          itemBuilder: (context, index) {
            final level = gameLevels[index];
            final isCompleted = ProgressService.isLevelCompleted(level.index);

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                title: Text(level.name, style: const TextStyle(fontSize: 24)),
                trailing: isCompleted
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Completed ', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                          Icon(Icons.check_circle, color: Colors.green),
                        ],
                      )
                    : null,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => GameScreen(level: level)),
                  );
                  setState(() {});
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  final LevelConfig level;
  const GameScreen({Key? key, required this.level}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late MemoryGame _game;
  int moves = 0;
  int time = 0;

  @override
  void initState() {
    super.initState();
    _game = MemoryGame(
      columns: widget.level.columns,
      rows: widget.level.rows,
      onLevelComplete: _handleLevelComplete,
      onStateUpdate: (m, t) {
        if (mounted) setState(() { moves = m; time = t; });
      },
    );
  }

  void _handleLevelComplete(int finalMoves, int finalTime) async {
    await ProgressService.completeLevel(widget.level.index);
    if (!mounted) return;
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          level: widget.level,
          moves: finalMoves,
          time: finalTime,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.level.name} - Moves: $moves - Time: ${time}s'),
      ),
      backgroundColor: Colors.black87,
      body: ResponsiveContainer(
        child: GameWidget(game: _game),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  final LevelConfig level;
  final int moves;
  final int time;

  const ResultScreen({
    Key? key,
    required this.level,
    required this.moves,
    required this.time,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveContainer(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Level Complete!', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 20),
            Text('Level: ${level.name}', style: const TextStyle(fontSize: 24)),
            Text('Moves: $moves', style: const TextStyle(fontSize: 24)),
            Text('Time: $time seconds', style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text('Back to Levels', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => GameScreen(level: level)),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text('Play Again', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
