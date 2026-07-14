import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class MemoryCard extends PositionComponent with TapCallbacks {
  final int cardId;
  final void Function(MemoryCard) onTapped;
  bool isFlipped = false;
  bool isMatched = false;

  late final Paint _frontPaint;
  late final Paint _backPaint;
  late final TextPaint _textPaint;

  MemoryCard({
    required this.cardId,
    required this.onTapped,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    _frontPaint = Paint()..color = Colors.white;
    _backPaint = Paint()..color = Colors.blueAccent;
    _textPaint = TextPaint(
      style: const TextStyle(fontSize: 48, color: Colors.black, fontWeight: FontWeight.bold),
    );
  }

  @override
  void render(Canvas canvas) {
    final rect = size.toRect();
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
    
    if (isFlipped || isMatched) {
      canvas.drawRRect(rrect, _frontPaint);
      _textPaint.render(
        canvas,
        '$cardId',
        Vector2(size.x / 2, size.y / 2),
        anchor: Anchor.center,
      );
    } else {
      canvas.drawRRect(rrect, _backPaint);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    onTapped(this);
  }

  void flip() => isFlipped = true;
  void unflip() => isFlipped = false;
  void match() => isMatched = true;
}

class MemoryGame extends FlameGame {
  final int columns;
  final int rows;
  final void Function(int moves, int time) onLevelComplete;
  final void Function(int moves, int time) onStateUpdate;

  int moves = 0;
  double _elapsedTime = 0;
  List<MemoryCard> revealedCards = [];
  int matchedPairs = 0;
  bool isChecking = false;
  bool isGameOver = false;

  MemoryGame({
    required this.columns,
    required this.rows,
    required this.onLevelComplete,
    required this.onStateUpdate,
  }) : super(camera: CameraComponent.withFixedResolution(width: 800, height: 800));

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.center;

    List<int> values = [];
    int totalPairs = (columns * rows) ~/ 2;
    for (int i = 1; i <= totalPairs; i++) {
      values.add(i);
      values.add(i);
    }
    values.shuffle();

    double cardWidth = 120;
    double cardHeight = 160;
    double spacing = 20;

    double boardWidth = columns * cardWidth + (columns - 1) * spacing;
    double boardHeight = rows * cardHeight + (rows - 1) * spacing;

    double startX = -boardWidth / 2 + cardWidth / 2;
    double startY = -boardHeight / 2 + cardHeight / 2;

    int idx = 0;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < columns; c++) {
        if (idx >= values.length) break;
        final card = MemoryCard(
          cardId: values[idx],
          onTapped: _handleCardTapped,
          position: Vector2(startX + c * (cardWidth + spacing), startY + r * (cardHeight + spacing)),
          size: Vector2(cardWidth, cardHeight),
        );
        world.add(card);
        idx++;
      }
    }
  }

  void _handleCardTapped(MemoryCard card) {
    if (isChecking || card.isFlipped || card.isMatched || isGameOver) return;

    card.flip();
    revealedCards.add(card);

    if (revealedCards.length == 2) {
      moves++;
      onStateUpdate(moves, _elapsedTime.toInt());
      isChecking = true;

      Future.delayed(const Duration(milliseconds: 800), () {
        if (revealedCards[0].cardId == revealedCards[1].cardId) {
          revealedCards[0].match();
          revealedCards[1].match();
          matchedPairs++;

          int totalPairs = (columns * rows) ~/ 2;
          if (matchedPairs == totalPairs) {
            isGameOver = true;
            onLevelComplete(moves, _elapsedTime.toInt());
          }
        } else {
          revealedCards[0].unflip();
          revealedCards[1].unflip();
        }
        revealedCards.clear();
        isChecking = false;
      });
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isGameOver) {
      int previousSeconds = _elapsedTime.toInt();
      _elapsedTime += dt;
      int currentSeconds = _elapsedTime.toInt();
      if (currentSeconds != previousSeconds) {
        onStateUpdate(moves, currentSeconds);
      }
    }
  }
}
