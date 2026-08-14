import 'dart:math';

enum PieceColor { white, black }

enum PieceType { pawn, knight, bishop, rook, queen, king }

enum AIDifficulty { easy, medium, hard }

class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  bool get isValid => row >= 0 && row < 8 && col >= 0 && col < 8;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Position &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          col == other.col;

  @override
  int get hashCode => row.hashCode ^ col.hashCode;

  @override
  String toString() => '($row, $col)';
}

class ChessPiece {
  final PieceType type;
  final PieceColor color;

  const ChessPiece({required this.type, required this.color});

  String get assetPath {
    if (color == PieceColor.black) {
      switch (type) {
        case PieceType.bishop:
          return 'assets/chess piece/1.png';
        case PieceType.knight:
          return 'assets/chess piece/2.png';
        case PieceType.rook:
          return 'assets/chess piece/3.png';
        case PieceType.pawn:
          return 'assets/chess piece/4.png';
        case PieceType.king:
          return 'assets/chess piece/5.png';
        case PieceType.queen:
          return 'assets/chess piece/6.png';
      }
    } else {
      switch (type) {
        case PieceType.queen:
          return 'assets/chess piece/7.png';
        case PieceType.pawn:
          return 'assets/chess piece/8.png';
        case PieceType.king:
          return 'assets/chess piece/9.png';
        case PieceType.rook:
          return 'assets/chess piece/10.png';
        case PieceType.knight:
          return 'assets/chess piece/11.png';
        case PieceType.bishop:
          return 'assets/chess piece/12.png';
      }
    }
  }

  ChessPiece copyWith({PieceType? type, PieceColor? color}) {
    return ChessPiece(
      type: type ?? this.type,
      color: color ?? this.color,
    );
  }

  @override
  String toString() => '${color == PieceColor.white ? 'W' : 'B'}${type.name[0].toUpperCase()}';
}

class Move {
  final Position from;
  final Position to;
  final ChessPiece pieceMoved;
  final ChessPiece? pieceCaptured;
  final PieceType? promotion;
  final bool isCastling;
  final bool isEnPassant;
  final Position? capturedSquare;

  // Saved state for undo
  final bool prevWCK;
  final bool prevWCQ;
  final bool prevBCK;
  final bool prevBCQ;
  final Position? prevEnPassantTarget;

  Move({
    required this.from,
    required this.to,
    required this.pieceMoved,
    this.pieceCaptured,
    this.promotion,
    this.isCastling = false,
    this.isEnPassant = false,
    this.capturedSquare,
    this.prevWCK = true,
    this.prevWCQ = true,
    this.prevBCK = true,
    this.prevBCQ = true,
    this.prevEnPassantTarget,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Move &&
          runtimeType == other.runtimeType &&
          from == other.from &&
          to == other.to &&
          promotion == other.promotion;

  @override
  int get hashCode => from.hashCode ^ to.hashCode ^ (promotion?.hashCode ?? 0);
}

class ChessEngine {
  late List<List<ChessPiece?>> board;
  PieceColor currentTurn = PieceColor.white;

  bool whiteCanCastleKingside = true;
  bool whiteCanCastleQueenside = true;
  bool blackCanCastleKingside = true;
  bool blackCanCastleQueenside = true;

  Position? enPassantTarget;

  final List<Move> moveHistory = [];
  final List<ChessPiece> capturedWhitePieces = [];
  final List<ChessPiece> capturedBlackPieces = [];

  ChessEngine() {
    resetBoard();
  }

  void resetBoard() {
    board = List.generate(8, (_) => List.filled(8, null));
    currentTurn = PieceColor.white;
    whiteCanCastleKingside = true;
    whiteCanCastleQueenside = true;
    blackCanCastleKingside = true;
    blackCanCastleQueenside = true;
    enPassantTarget = null;
    moveHistory.clear();
    capturedWhitePieces.clear();
    capturedBlackPieces.clear();

    // Setup Black pieces (Row 0 & Row 1)
    board[0][0] = const ChessPiece(type: PieceType.rook, color: PieceColor.black);
    board[0][1] = const ChessPiece(type: PieceType.knight, color: PieceColor.black);
    board[0][2] = const ChessPiece(type: PieceType.bishop, color: PieceColor.black);
    board[0][3] = const ChessPiece(type: PieceType.queen, color: PieceColor.black);
    board[0][4] = const ChessPiece(type: PieceType.king, color: PieceColor.black);
    board[0][5] = const ChessPiece(type: PieceType.bishop, color: PieceColor.black);
    board[0][6] = const ChessPiece(type: PieceType.knight, color: PieceColor.black);
    board[0][7] = const ChessPiece(type: PieceType.rook, color: PieceColor.black);
    for (int col = 0; col < 8; col++) {
      board[1][col] = const ChessPiece(type: PieceType.pawn, color: PieceColor.black);
    }

    // Setup White pieces (Row 6 & Row 7)
    for (int col = 0; col < 8; col++) {
      board[6][col] = const ChessPiece(type: PieceType.pawn, color: PieceColor.white);
    }
    board[7][0] = const ChessPiece(type: PieceType.rook, color: PieceColor.white);
    board[7][1] = const ChessPiece(type: PieceType.knight, color: PieceColor.white);
    board[7][2] = const ChessPiece(type: PieceType.bishop, color: PieceColor.white);
    board[7][3] = const ChessPiece(type: PieceType.queen, color: PieceColor.white);
    board[7][4] = const ChessPiece(type: PieceType.king, color: PieceColor.white);
    board[7][5] = const ChessPiece(type: PieceType.bishop, color: PieceColor.white);
    board[7][6] = const ChessPiece(type: PieceType.knight, color: PieceColor.white);
    board[7][7] = const ChessPiece(type: PieceType.rook, color: PieceColor.white);
  }

  ChessPiece? pieceAt(int row, int col) {
    if (row < 0 || row >= 8 || col < 0 || col >= 8) return null;
    return board[row][col];
  }

  Position? findKing(PieceColor color) {
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p != null && p.type == PieceType.king && p.color == color) {
          return Position(r, c);
        }
      }
    }
    return null;
  }

  bool isSquareAttacked(Position pos, PieceColor attackerColor) {
    final r = pos.row;
    final c = pos.col;

    // 1. Attacked by Pawns
    int pawnDir = (attackerColor == PieceColor.white) ? 1 : -1;
    int attackerPawnRow = r + pawnDir;
    if (attackerPawnRow >= 0 && attackerPawnRow < 8) {
      for (int dc in [-1, 1]) {
        int ac = c + dc;
        if (ac >= 0 && ac < 8) {
          final p = board[attackerPawnRow][ac];
          if (p != null && p.color == attackerColor && p.type == PieceType.pawn) {
            return true;
          }
        }
      }
    }

    // 2. Attacked by Knights
    const knightOffsets = [
      Position(-2, -1), Position(-2, 1), Position(-1, -2), Position(-1, 2),
      Position(1, -2), Position(1, 2), Position(2, -1), Position(2, 1)
    ];
    for (final off in knightOffsets) {
      final nr = r + off.row;
      final nc = c + off.col;
      if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
        final p = board[nr][nc];
        if (p != null && p.color == attackerColor && p.type == PieceType.knight) {
          return true;
        }
      }
    }

    // 3. Attacked by King
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final kr = r + dr;
        final kc = c + dc;
        if (kr >= 0 && kr < 8 && kc >= 0 && kc < 8) {
          final p = board[kr][kc];
          if (p != null && p.color == attackerColor && p.type == PieceType.king) {
            return true;
          }
        }
      }
    }

    // 4. Attacked by Bishops / Queens (Diagonals)
    const diagDirs = [
      Position(-1, -1), Position(-1, 1), Position(1, -1), Position(1, 1)
    ];
    for (final d in diagDirs) {
      int cr = r + d.row;
      int cc = c + d.col;
      while (cr >= 0 && cr < 8 && cc >= 0 && cc < 8) {
        final p = board[cr][cc];
        if (p != null) {
          if (p.color == attackerColor && (p.type == PieceType.bishop || p.type == PieceType.queen)) {
            return true;
          }
          break;
        }
        cr += d.row;
        cc += d.col;
      }
    }

    // 5. Attacked by Rooks / Queens (Orthogonals)
    const orthoDirs = [
      Position(-1, 0), Position(1, 0), Position(0, -1), Position(0, 1)
    ];
    for (final d in orthoDirs) {
      int cr = r + d.row;
      int cc = c + d.col;
      while (cr >= 0 && cr < 8 && cc >= 0 && cc < 8) {
        final p = board[cr][cc];
        if (p != null) {
          if (p.color == attackerColor && (p.type == PieceType.rook || p.type == PieceType.queen)) {
            return true;
          }
          break;
        }
        cr += d.row;
        cc += d.col;
      }
    }

    return false;
  }

  bool isInCheck(PieceColor color) {
    final kingPos = findKing(color);
    if (kingPos == null) return false;
    final opponentColor = color == PieceColor.white ? PieceColor.black : PieceColor.white;
    return isSquareAttacked(kingPos, opponentColor);
  }

  List<Move> getPseudoLegalMoves(PieceColor color) {
    final List<Move> moves = [];
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final piece = board[r][c];
        if (piece != null && piece.color == color) {
          _generateMovesForPiece(Position(r, c), piece, moves);
        }
      }
    }
    return moves;
  }

  void _generateMovesForPiece(Position pos, ChessPiece piece, List<Move> moves) {
    final r = pos.row;
    final c = pos.col;

    switch (piece.type) {
      case PieceType.pawn:
        int forward = piece.color == PieceColor.white ? -1 : 1;
        int startRow = piece.color == PieceColor.white ? 6 : 1;
        int promoRow = piece.color == PieceColor.white ? 0 : 7;

        // 1 step forward
        int nr = r + forward;
        if (nr >= 0 && nr < 8 && board[nr][c] == null) {
          if (nr == promoRow) {
            for (final promo in [PieceType.queen, PieceType.rook, PieceType.bishop, PieceType.knight]) {
              moves.add(Move(from: pos, to: Position(nr, c), pieceMoved: piece, promotion: promo));
            }
          } else {
            moves.add(Move(from: pos, to: Position(nr, c), pieceMoved: piece));
            // 2 steps forward from start
            int nr2 = r + 2 * forward;
            if (r == startRow && board[nr2][c] == null) {
              moves.add(Move(from: pos, to: Position(nr2, c), pieceMoved: piece));
            }
          }
        }

        // Captures (Diagonal)
        for (int dc in [-1, 1]) {
          int nc = c + dc;
          if (nc >= 0 && nc < 8) {
            final target = board[nr][nc];
            if (target != null && target.color != piece.color) {
              if (nr == promoRow) {
                for (final promo in [PieceType.queen, PieceType.rook, PieceType.bishop, PieceType.knight]) {
                  moves.add(Move(from: pos, to: Position(nr, nc), pieceMoved: piece, pieceCaptured: target, promotion: promo));
                }
              } else {
                moves.add(Move(from: pos, to: Position(nr, nc), pieceMoved: piece, pieceCaptured: target));
              }
            } else if (enPassantTarget != null && enPassantTarget == Position(nr, nc)) {
              // En Passant capture
              final capturedPawn = board[r][nc];
              moves.add(Move(
                from: pos,
                to: Position(nr, nc),
                pieceMoved: piece,
                pieceCaptured: capturedPawn,
                isEnPassant: true,
                capturedSquare: Position(r, nc),
              ));
            }
          }
        }
        break;

      case PieceType.knight:
        const offsets = [
          Position(-2, -1), Position(-2, 1), Position(-1, -2), Position(-1, 2),
          Position(1, -2), Position(1, 2), Position(2, -1), Position(2, 1)
        ];
        for (final off in offsets) {
          int nr = r + off.row;
          int nc = c + off.col;
          if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
            final target = board[nr][nc];
            if (target == null || target.color != piece.color) {
              moves.add(Move(from: pos, to: Position(nr, nc), pieceMoved: piece, pieceCaptured: target));
            }
          }
        }
        break;

      case PieceType.bishop:
        _generateSlidingMoves(pos, piece, moves, [
          const Position(-1, -1), const Position(-1, 1),
          const Position(1, -1), const Position(1, 1)
        ]);
        break;

      case PieceType.rook:
        _generateSlidingMoves(pos, piece, moves, [
          const Position(-1, 0), const Position(1, 0),
          const Position(0, -1), const Position(0, 1)
        ]);
        break;

      case PieceType.queen:
        _generateSlidingMoves(pos, piece, moves, [
          const Position(-1, -1), const Position(-1, 1),
          const Position(1, -1), const Position(1, 1),
          const Position(-1, 0), const Position(1, 0),
          const Position(0, -1), const Position(0, 1)
        ]);
        break;

      case PieceType.king:
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            int nr = r + dr;
            int nc = c + dc;
            if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
              final target = board[nr][nc];
              if (target == null || target.color != piece.color) {
                moves.add(Move(from: pos, to: Position(nr, nc), pieceMoved: piece, pieceCaptured: target));
              }
            }
          }
        }

        // Castling
        final opponentColor = piece.color == PieceColor.white ? PieceColor.black : PieceColor.white;
        if (!isSquareAttacked(pos, opponentColor)) {
          if (piece.color == PieceColor.white && r == 7 && c == 4) {
            // White Kingside
            if (whiteCanCastleKingside && board[7][5] == null && board[7][6] == null) {
              if (!isSquareAttacked(const Position(7, 5), opponentColor) && !isSquareAttacked(const Position(7, 6), opponentColor)) {
                moves.add(Move(from: pos, to: const Position(7, 6), pieceMoved: piece, isCastling: true));
              }
            }
            // White Queenside
            if (whiteCanCastleQueenside && board[7][1] == null && board[7][2] == null && board[7][3] == null) {
              if (!isSquareAttacked(const Position(7, 3), opponentColor) && !isSquareAttacked(const Position(7, 2), opponentColor)) {
                moves.add(Move(from: pos, to: const Position(7, 2), pieceMoved: piece, isCastling: true));
              }
            }
          } else if (piece.color == PieceColor.black && r == 0 && c == 4) {
            // Black Kingside
            if (blackCanCastleKingside && board[0][5] == null && board[0][6] == null) {
              if (!isSquareAttacked(const Position(0, 5), opponentColor) && !isSquareAttacked(const Position(0, 6), opponentColor)) {
                moves.add(Move(from: pos, to: const Position(0, 6), pieceMoved: piece, isCastling: true));
              }
            }
            // Black Queenside
            if (blackCanCastleQueenside && board[0][1] == null && board[0][2] == null && board[0][3] == null) {
              if (!isSquareAttacked(const Position(0, 3), opponentColor) && !isSquareAttacked(const Position(0, 2), opponentColor)) {
                moves.add(Move(from: pos, to: const Position(0, 2), pieceMoved: piece, isCastling: true));
              }
            }
          }
        }
        break;
    }
  }

  void _generateSlidingMoves(Position pos, ChessPiece piece, List<Move> moves, List<Position> directions) {
    for (final d in directions) {
      int nr = pos.row + d.row;
      int nc = pos.col + d.col;
      while (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
        final target = board[nr][nc];
        if (target == null) {
          moves.add(Move(from: pos, to: Position(nr, nc), pieceMoved: piece));
        } else {
          if (target.color != piece.color) {
            moves.add(Move(from: pos, to: Position(nr, nc), pieceMoved: piece, pieceCaptured: target));
          }
          break;
        }
        nr += d.row;
        nc += d.col;
      }
    }
  }

  List<Move> getLegalMoves(PieceColor color) {
    final pseudoMoves = getPseudoLegalMoves(color);
    final List<Move> legalMoves = [];

    for (final move in pseudoMoves) {
      makeMove(move);
      if (!isInCheck(color)) {
        legalMoves.add(move);
      }
      undoMove();
    }
    return legalMoves;
  }

  void makeMove(Move move) {
    final fullMove = Move(
      from: move.from,
      to: move.to,
      pieceMoved: move.pieceMoved,
      pieceCaptured: move.pieceCaptured,
      promotion: move.promotion,
      isCastling: move.isCastling,
      isEnPassant: move.isEnPassant,
      capturedSquare: move.capturedSquare,
      prevWCK: whiteCanCastleKingside,
      prevWCQ: whiteCanCastleQueenside,
      prevBCK: blackCanCastleKingside,
      prevBCQ: blackCanCastleQueenside,
      prevEnPassantTarget: enPassantTarget,
    );

    board[move.from.row][move.from.col] = null;

    if (move.isEnPassant && move.capturedSquare != null) {
      board[move.capturedSquare!.row][move.capturedSquare!.col] = null;
    }

    ChessPiece finalPiece = move.pieceMoved;
    if (move.promotion != null) {
      finalPiece = ChessPiece(type: move.promotion!, color: move.pieceMoved.color);
    }
    board[move.to.row][move.to.col] = finalPiece;

    if (move.isCastling) {
      if (move.to == const Position(7, 6)) {
        board[7][7] = null;
        board[7][5] = const ChessPiece(type: PieceType.rook, color: PieceColor.white);
      } else if (move.to == const Position(7, 2)) {
        board[7][0] = null;
        board[7][3] = const ChessPiece(type: PieceType.rook, color: PieceColor.white);
      } else if (move.to == const Position(0, 6)) {
        board[0][7] = null;
        board[0][5] = const ChessPiece(type: PieceType.rook, color: PieceColor.black);
      } else if (move.to == const Position(0, 2)) {
        board[0][0] = null;
        board[0][3] = const ChessPiece(type: PieceType.rook, color: PieceColor.black);
      }
    }

    if (move.pieceCaptured != null) {
      if (move.pieceCaptured!.color == PieceColor.white) {
        capturedWhitePieces.add(move.pieceCaptured!);
      } else {
        capturedBlackPieces.add(move.pieceCaptured!);
      }
    }

    if (move.pieceMoved.type == PieceType.king) {
      if (move.pieceMoved.color == PieceColor.white) {
        whiteCanCastleKingside = false;
        whiteCanCastleQueenside = false;
      } else {
        blackCanCastleKingside = false;
        blackCanCastleQueenside = false;
      }
    } else if (move.pieceMoved.type == PieceType.rook) {
      if (move.from == const Position(7, 7)) whiteCanCastleKingside = false;
      if (move.from == const Position(7, 0)) whiteCanCastleQueenside = false;
      if (move.from == const Position(0, 7)) blackCanCastleKingside = false;
      if (move.from == const Position(0, 0)) blackCanCastleQueenside = false;
    }

    if (move.pieceMoved.type == PieceType.pawn && (move.from.row - move.to.row).abs() == 2) {
      enPassantTarget = Position((move.from.row + move.to.row) ~/ 2, move.from.col);
    } else {
      enPassantTarget = null;
    }

    currentTurn = currentTurn == PieceColor.white ? PieceColor.black : PieceColor.white;
    moveHistory.add(fullMove);
  }

  void undoMove() {
    if (moveHistory.isEmpty) return;
    final move = moveHistory.removeLast();

    currentTurn = move.pieceMoved.color;

    whiteCanCastleKingside = move.prevWCK;
    whiteCanCastleQueenside = move.prevWCQ;
    blackCanCastleKingside = move.prevBCK;
    blackCanCastleQueenside = move.prevBCQ;
    enPassantTarget = move.prevEnPassantTarget;

    board[move.from.row][move.from.col] = move.pieceMoved;
    board[move.to.row][move.to.col] = null;

    if (move.isEnPassant && move.capturedSquare != null) {
      board[move.capturedSquare!.row][move.capturedSquare!.col] = move.pieceCaptured;
    } else if (move.pieceCaptured != null) {
      board[move.to.row][move.to.col] = move.pieceCaptured;
    }

    if (move.pieceCaptured != null) {
      if (move.pieceCaptured!.color == PieceColor.white) {
        capturedWhitePieces.removeLast();
      } else {
        capturedBlackPieces.removeLast();
      }
    }

    if (move.isCastling) {
      if (move.to == const Position(7, 6)) {
        board[7][5] = null;
        board[7][7] = const ChessPiece(type: PieceType.rook, color: PieceColor.white);
      } else if (move.to == const Position(7, 2)) {
        board[7][3] = null;
        board[7][0] = const ChessPiece(type: PieceType.rook, color: PieceColor.white);
      } else if (move.to == const Position(0, 6)) {
        board[0][5] = null;
        board[0][7] = const ChessPiece(type: PieceType.rook, color: PieceColor.black);
      } else if (move.to == const Position(0, 2)) {
        board[0][3] = null;
        board[0][0] = const ChessPiece(type: PieceType.rook, color: PieceColor.black);
      }
    }
  }

  bool isCheckmate(PieceColor color) {
    if (!isInCheck(color)) return false;
    return getLegalMoves(color).isEmpty;
  }

  bool isStalemate(PieceColor color) {
    if (isInCheck(color)) return false;
    return getLegalMoves(color).isEmpty;
  }

  // AI Solver
  Move? getAIMove(PieceColor aiColor, AIDifficulty difficulty) {
    final legalMoves = getLegalMoves(aiColor);
    if (legalMoves.isEmpty) return null;

    if (difficulty == AIDifficulty.easy) {
      final captureMoves = legalMoves.where((m) => m.pieceCaptured != null).toList();
      final rand = Random();
      if (captureMoves.isNotEmpty && rand.nextDouble() < 0.5) {
        return captureMoves[rand.nextInt(captureMoves.length)];
      }
      return legalMoves[rand.nextInt(legalMoves.length)];
    }

    int depth = difficulty == AIDifficulty.medium ? 2 : 3;

    Move? bestMove;
    int bestScore = aiColor == PieceColor.white ? -999999 : 999999;
    int alpha = -999999;
    int beta = 999999;

    legalMoves.sort((a, b) {
      int scoreA = a.pieceCaptured != null ? _getPieceValue(a.pieceCaptured!.type) : 0;
      int scoreB = b.pieceCaptured != null ? _getPieceValue(b.pieceCaptured!.type) : 0;
      return scoreB.compareTo(scoreA);
    });

    for (final move in legalMoves) {
      makeMove(move);
      int eval = _minimax(depth - 1, alpha, beta, aiColor != PieceColor.white, aiColor);
      undoMove();

      if (aiColor == PieceColor.white) {
        if (eval > bestScore) {
          bestScore = eval;
          bestMove = move;
        }
        alpha = max(alpha, eval);
      } else {
        if (eval < bestScore) {
          bestScore = eval;
          bestMove = move;
        }
        beta = min(beta, eval);
      }

      if (beta <= alpha) break;
    }

    return bestMove ?? legalMoves.first;
  }

  int _minimax(int depth, int alpha, int beta, bool isMaximizing, PieceColor aiColor) {
    if (depth == 0) {
      return evaluateBoard();
    }

    final currentColor = isMaximizing ? PieceColor.white : PieceColor.black;
    final legalMoves = getLegalMoves(currentColor);

    if (legalMoves.isEmpty) {
      if (isInCheck(currentColor)) {
        return isMaximizing ? -90000 - depth : 90000 + depth;
      }
      return 0;
    }

    legalMoves.sort((a, b) {
      int scoreA = a.pieceCaptured != null ? _getPieceValue(a.pieceCaptured!.type) : 0;
      int scoreB = b.pieceCaptured != null ? _getPieceValue(b.pieceCaptured!.type) : 0;
      return scoreB.compareTo(scoreA);
    });

    if (isMaximizing) {
      int maxEval = -999999;
      for (final move in legalMoves) {
        makeMove(move);
        int eval = _minimax(depth - 1, alpha, beta, false, aiColor);
        undoMove();
        maxEval = max(maxEval, eval);
        alpha = max(alpha, eval);
        if (beta <= alpha) break;
      }
      return maxEval;
    } else {
      int minEval = 999999;
      for (final move in legalMoves) {
        makeMove(move);
        int eval = _minimax(depth - 1, alpha, beta, true, aiColor);
        undoMove();
        minEval = min(minEval, eval);
        beta = min(beta, eval);
        if (beta <= alpha) break;
      }
      return minEval;
    }
  }

  int evaluateBoard() {
    int total = 0;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p != null) {
          int val = _getPieceValue(p.type) + _getPositionalScore(p, r, c);
          if (p.color == PieceColor.white) {
            total += val;
          } else {
            total -= val;
          }
        }
      }
    }
    return total;
  }

  int _getPieceValue(PieceType type) {
    switch (type) {
      case PieceType.pawn:
        return 100;
      case PieceType.knight:
        return 320;
      case PieceType.bishop:
        return 330;
      case PieceType.rook:
        return 500;
      case PieceType.queen:
        return 900;
      case PieceType.king:
        return 20000;
    }
  }

  int _getPositionalScore(ChessPiece p, int r, int c) {
    int row = p.color == PieceColor.white ? r : 7 - r;

    switch (p.type) {
      case PieceType.pawn:
        return _pawnTable[row][c];
      case PieceType.knight:
        return _knightTable[row][c];
      case PieceType.bishop:
        return _bishopTable[row][c];
      case PieceType.rook:
        return _rookTable[row][c];
      case PieceType.queen:
        return _queenTable[row][c];
      case PieceType.king:
        return _kingTable[row][c];
    }
  }

  static const List<List<int>> _pawnTable = [
    [0,  0,  0,  0,  0,  0,  0,  0],
    [50, 50, 50, 50, 50, 50, 50, 50],
    [10, 10, 20, 30, 30, 20, 10, 10],
    [ 5,  5, 10, 25, 25, 10,  5,  5],
    [ 0,  0,  0, 20, 20,  0,  0,  0],
    [ 5, -5,-10,  0,  0,-10, -5,  5],
    [ 5, 10, 10,-20,-20, 10, 10,  5],
    [ 0,  0,  0,  0,  0,  0,  0,  0]
  ];

  static const List<List<int>> _knightTable = [
    [-50,-40,-30,-30,-30,-30,-40,-50],
    [-40,-20,  0,  0,  0,  0,-20,-40],
    [-30,  0, 10, 15, 15, 10,  0,-30],
    [-30,  5, 15, 20, 20, 15,  5,-30],
    [-30,  0, 15, 20, 20, 15,  0,-30],
    [-30,  5, 10, 15, 15, 10,  5,-30],
    [-40,-20,  0,  5,  5,  0,-20,-40],
    [-50,-40,-30,-30,-30,-30,-40,-50]
  ];

  static const List<List<int>> _bishopTable = [
    [-20,-10,-10,-10,-10,-10,-10,-20],
    [-10,  0,  0,  0,  0,  0,  0,-10],
    [-10,  0,  5, 10, 10,  5,  0,-10],
    [-10,  5,  5, 10, 10,  5,  5,-10],
    [-10,  0, 10, 10, 10, 10,  0,-10],
    [-10, 10, 10, 10, 10, 10, 10,-10],
    [-10,  5,  0,  0,  0,  0,  5,-10],
    [-20,-10,-10,-10,-10,-10,-10,-20]
  ];

  static const List<List<int>> _rookTable = [
    [ 0,  0,  0,  0,  0,  0,  0,  0],
    [ 5, 10, 10, 10, 10, 10, 10,  5],
    [-5,  0,  0,  0,  0,  0,  0, -5],
    [-5,  0,  0,  0,  0,  0,  0, -5],
    [-5,  0,  0,  0,  0,  0,  0, -5],
    [-5,  0,  0,  0,  0,  0,  0, -5],
    [-5,  0,  0,  0,  0,  0,  0, -5],
    [ 0,  0,  0,  5,  5,  0,  0,  0]
  ];

  static const List<List<int>> _queenTable = [
    [-20,-10,-10, -5, -5,-10,-10,-20],
    [-10,  0,  0,  0,  0,  0,  0,-10],
    [-10,  0,  5,  5,  5,  5,  0,-10],
    [ -5,  0,  5,  5,  5,  5,  0, -5],
    [  0,  0,  5,  5,  5,  5,  0, -5],
    [-10,  5,  5,  5,  5,  5,  0,-10],
    [-10,  0,  5,  0,  0,  0,  0,-10],
    [-20,-10,-10, -5, -5,-10,-10,-20]
  ];

  static const List<List<int>> _kingTable = [
    [-30,-40,-40,-50,-50,-40,-40,-30],
    [-30,-40,-40,-50,-50,-40,-40,-30],
    [-30,-40,-40,-50,-50,-40,-40,-30],
    [-30,-40,-40,-50,-50,-40,-40,-30],
    [-20,-30,-30,-40,-40,-30,-30,-20],
    [-10,-20,-20,-20,-20,-20,-20,-10],
    [ 20, 20,  0,  0,  0,  0, 20, 20],
    [ 20, 30, 10,  0,  0, 10, 30, 20]
  ];
}
