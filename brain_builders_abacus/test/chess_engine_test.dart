import 'package:flutter_test/flutter_test.dart';
import 'package:brain_builders_abacus/services/chess_engine.dart';

void main() {
  group('ChessEngine Tests', () {
    test('Initial Board Setup', () {
      final engine = ChessEngine();
      expect(engine.currentTurn, PieceColor.white);
      expect(engine.pieceAt(7, 4)?.type, PieceType.king);
      expect(engine.pieceAt(7, 4)?.color, PieceColor.white);
      expect(engine.pieceAt(0, 4)?.type, PieceType.king);
      expect(engine.pieceAt(0, 4)?.color, PieceColor.black);
      expect(engine.getLegalMoves(PieceColor.white).length, 20); // 16 pawn moves + 4 knight moves
    });

    test('Pawn Initial Move and Pawn Asset Paths', () {
      final engine = ChessEngine();
      final moves = engine.getLegalMoves(PieceColor.white);
      final e2e4 = moves.firstWhere(
        (m) => m.from == const Position(6, 4) && m.to == const Position(4, 4),
      );
      engine.makeMove(e2e4);
      expect(engine.pieceAt(6, 4), isNull);
      expect(engine.pieceAt(4, 4)?.type, PieceType.pawn);
      expect(engine.pieceAt(4, 4)?.color, PieceColor.white);
      expect(engine.pieceAt(4, 4)?.assetPath, 'assets/chess piece/8.png');
      expect(engine.currentTurn, PieceColor.black);
    });

    test('AI Move Generation', () {
      final engine = ChessEngine();
      final aiMoveEasy = engine.getAIMove(PieceColor.black, AIDifficulty.easy);
      expect(aiMoveEasy, isNotNull);

      final aiMoveMedium = engine.getAIMove(PieceColor.black, AIDifficulty.medium);
      expect(aiMoveMedium, isNotNull);

      final aiMoveHard = engine.getAIMove(PieceColor.black, AIDifficulty.hard);
      expect(aiMoveHard, isNotNull);
    });
  });
}
