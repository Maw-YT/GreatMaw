package;

/**
 * Generates only legal moves: for each pseudo-legal move we test on a board copy
 * that the side's king is not in check after the move.
 */
class MoveLogic {
    static var ROOK_DIRS = [[0, 1], [0, -1], [1, 0], [-1, 0]];
    static var BISHOP_DIRS = [[1, 1], [1, -1], [-1, 1], [-1, -1]];
    static var KNIGHT_OFFSETS = [[-2, -1], [-2, 1], [-1, -2], [-1, 2], [1, -2], [1, 2], [2, -1], [2, 1]];
    static var KING_OFFSETS = [[-1, -1], [-1, 0], [-1, 1], [0, -1], [0, 1], [1, -1], [1, 0], [1, 1]];

    /** Returns true if square (r,c) is attacked by the given side on this board. */
    public static function isAttacked(b:Board, r:Int, c:Int, byWhite:Bool):Bool {
        var p = byWhite ? 1 : -1;
        for (i in 0...8)
            for (j in 0...8) {
                var piece = b.get(i, j);
                if (piece == 0) continue;
                if ((byWhite && piece < 0) || (!byWhite && piece > 0)) continue;
                var abs = Std.int(Math.abs(piece));
                switch (abs) {
                    case 1: // pawn attacks diagonally only
                        var dr = byWhite ? -1 : 1;
                        if (i + dr == r && (j - 1 == c || j + 1 == c)) return true;
                    case 2: // knight
                        for (d in KNIGHT_OFFSETS) if (i + d[0] == r && j + d[1] == c) return true;
                    case 6: // king
                        var kingDist = Math.max(Math.abs(i - r), Math.abs(j - c));
                        if (kingDist == 1) return true;
                    case 3: // bishop
                        for (d in BISHOP_DIRS) if (rayHits(b.pieces, i, j, d[0], d[1], r, c)) return true;
                    case 4: // rook
                        for (d in ROOK_DIRS) if (rayHits(b.pieces, i, j, d[0], d[1], r, c)) return true;
                    case 5: // queen
                        for (d in ROOK_DIRS) if (rayHits(b.pieces, i, j, d[0], d[1], r, c)) return true;
                        for (d in BISHOP_DIRS) if (rayHits(b.pieces, i, j, d[0], d[1], r, c)) return true;
                    default:
                }
            }
        return false;
    }

    static function rayHits(board:Array<Array<Int>>, sr:Int, sc:Int, dr:Int, dc:Int, tr:Int, tc:Int):Bool {
        var r = sr + dr; var c = sc + dc;
        while (r >= 0 && r < 8 && c >= 0 && c < 8) {
            if (r == tr && c == tc) return true;
            if (board[r][c] != 0) return false;
            r += dr; c += dc;
        }
        return false;
    }

    /** Find king position for the side to move. Returns {r, c} or null. */
    static function findKing(b:Board, white:Bool):{r:Int, c:Int} {
        var k = white ? 6 : -6;
        for (r in 0...8) for (c in 0...8) if (b.get(r, c) == k) return {r: r, c: c};
        return null;
    }

    /** Is the move legal? (Makes a copy, applies move, checks our king not in check.) */
    static function isLegal(b:Board, fr:Int, fc:Int, tr:Int, tc:Int):Bool {
        var copy = b.copy();
        var piece = copy.get(fr, fc);
        var isKing = Std.int(Math.abs(piece)) == 6;
        copy.set(tr, tc, piece);
        copy.set(fr, fc, 0);
        var king = findKing(copy, b.whiteToMove);
        if (king == null) return false;
        
        // If we moved the king, check the new square directly
        if (isKing) {
            king.r = tr;
            king.c = tc;
        }
        
        return !isAttacked(copy, king.r, king.c, !b.whiteToMove);
    }

    static function addIfLegal(b:Board, fr:Int, fc:Int, tr:Int, tc:Int, promo:Null<String>, out:Array<String>) {
        if (tr < 0 || tr > 7 || tc < 0 || tc > 7) return;
        var piece = b.get(fr, fc);
        var dest = b.get(tr, tc);
        var white = piece > 0;
        if (dest != 0 && (dest > 0) == white) return; // can't capture own piece
        if (!isLegal(b, fr, fc, tr, tc)) return;
        var uci = Board.toSquare(fr, fc) + Board.toSquare(tr, tc);
        if (promo != null) uci += promo;
        out.push(uci);
    }

    /** Generate all legal moves for the side to move. */
    public static function getLegalMoves(b:Board):Array<String> {
        var white = b.whiteToMove;
        var out:Array<String> = [];
        for (r in 0...8)
            for (c in 0...8) {
                var p = b.get(r, c);
                if (p == 0) continue;
                if ((white && p < 0) || (!white && p > 0)) continue;
                var abs = Std.int(Math.abs(p));
                switch (abs) {
                    case 1: genPawn(b, r, c, white, out);
                    case 2: genKnight(b, r, c, out);
                    case 6: genKing(b, r, c, out);
                    case 3: genSlider(b, r, c, BISHOP_DIRS, out);
                    case 4: genSlider(b, r, c, ROOK_DIRS, out);
                    case 5:
                        genSlider(b, r, c, ROOK_DIRS, out);
                        genSlider(b, r, c, BISHOP_DIRS, out);
                    default:
                }
            }
        return out;
    }

    static function genPawn(b:Board, r:Int, c:Int, white:Bool, out:Array<String>) {
        var step = white ? -1 : 1;
        var startRank = white ? 6 : 1;
        var promoRank = white ? 0 : 7;

        // Push one (check bounds first)
        var tr = r + step;
        if (tr >= 0 && tr < 8 && b.get(tr, c) == 0) {
            if (tr == promoRank) {
                for (promo in ["q", "r", "b", "n"]) addIfLegal(b, r, c, tr, c, promo, out);
            } else {
                addIfLegal(b, r, c, tr, c, null, out);
            }
            // Push two from start
            if (r == startRank) {
                var tr2 = r + step * 2;
                if (tr2 >= 0 && tr2 < 8 && b.get(tr2, c) == 0)
                    addIfLegal(b, r, c, tr2, c, null, out);
            }
        }
        // Captures (diagonal only when enemy or en-passant; we don't implement en-passant so require enemy)
        for (dc in [-1, 1]) {
            var tc = c + dc;
            if (tc < 0 || tc > 7) continue;
            var tr = r + step;
            if (tr < 0 || tr > 7) continue;
            var dest = b.get(tr, tc);
            if (dest == 0) continue;
            if ((dest > 0) == white) continue; // own piece
            if (tr == promoRank) {
                for (promo in ["q", "r", "b", "n"]) addIfLegal(b, r, c, tr, tc, promo, out);
            } else {
                addIfLegal(b, r, c, tr, tc, null, out);
            }
        }
    }

    static function genKnight(b:Board, r:Int, c:Int, out:Array<String>) {
        for (d in KNIGHT_OFFSETS) addIfLegal(b, r, c, r + d[0], c + d[1], null, out);
    }

    static function genKing(b:Board, r:Int, c:Int, out:Array<String>) {
        for (d in KING_OFFSETS) addIfLegal(b, r, c, r + d[0], c + d[1], null, out);
    }

    static function genSlider(b:Board, r:Int, c:Int, dirs:Array<Array<Int>>, out:Array<String>) {
        for (d in dirs) {
            var nr = r + d[0]; var nc = c + d[1];
            while (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
                addIfLegal(b, r, c, nr, nc, null, out);
                if (b.get(nr, nc) != 0) break;
                nr += d[0]; nc += d[1];
            }
        }
    }

    /** Pick one random legal move, or "none" if none. */
    public static function pickRandomLegalMove(b:Board):String {
        var moves = getLegalMoves(b);
        if (moves.length == 0) return "none";
        return moves[Std.random(moves.length)];
    }
}


