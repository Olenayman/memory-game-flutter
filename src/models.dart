class LevelConfig {
  final int index;
  final String name;
  final int columns;
  final int rows;

  const LevelConfig({
    required this.index,
    required this.name,
    required this.columns,
    required this.rows,
  });
}

const List<LevelConfig> gameLevels = [
  LevelConfig(index: 1, name: 'Easy (3x4)', columns: 3, rows: 4),
  LevelConfig(index: 2, name: 'Medium (4x4)', columns: 4, rows: 4),
  LevelConfig(index: 3, name: 'Hard (4x5)', columns: 4, rows: 5),
];
