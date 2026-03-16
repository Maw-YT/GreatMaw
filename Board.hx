package;

/**
 * Chess board state.
 * Rows: 0 = rank 8, 7 = rank 1. Cols: 0 = a, 7 = h.
 * Pieces: 1=pawn, 2=knight, 3=bishop, 4=rook, 5=queen, 6=king. Positive=white, negative=black.
 */
class Board {
    public var pieces:Array<Array<Int>>;
    public var whiteToMove:Bool = true;

    public function new() {
        pieces = [];
        setToStart();
    }

    public function setToStart() {
        pieces = [
            [-4, -2, -3, -5, -6, -3, -2, -4], // rank 8
            [-1, -1, -1, -1, -1, -1, -1, -1],
            [ 0,  0,  0,  0,  0,  0,  0,  0],
            [ 0,  0,  0,  0,  0,  0,  0,  0],
            [ 0,  0,  0,  0,  0,  0,  0,  0],
            [ 0,  0,  0,  0,  0,  0,  0,  0],
            [ 1,  1,  1,  1,  1,  1,  1,  1],
            [ 4,  2,  3,  5,  6,  3,  2,  4]  // rank 1
        ];
        whiteToMove = true;
    }

    /** Apply a UCI move (e.g. "e2e4"). Does not flip turn; caller does that for position parsing. */
    public function applyUciMove(uci:String) {
        if (uci.length < 4) return;
        var fr = 8 - Std.parseInt(uci.charAt(1));
        var fc = uci.charCodeAt(0) - "a".code;
        var tr = 8 - Std.parseInt(uci.charAt(3));
        var tc = uci.charCodeAt(2) - "a".code;
        if (fr < 0 || fr > 7 || fc < 0 || fc > 7 || tr < 0 || tr > 7 || tc < 0 || tc > 7) return;
        pieces[tr][tc] = pieces[fr][fc];
        pieces[fr][fc] = 0;
        // Promotion (e.g. e7e8q)
        if (uci.length >= 5) {
            var promo = uci.charAt(4).toLowerCase();
            var q = whiteToMove ? 5 : -5;
            if (promo == "q") pieces[tr][tc] = q;
            else if (promo == "r") pieces[tr][tc] = whiteToMove ? 4 : -4;
            else if (promo == "b") pieces[tr][tc] = whiteToMove ? 3 : -3;
            else if (promo == "n") pieces[tr][tc] = whiteToMove ? 2 : -2;
        }
    }

    /** Deep copy for legality checks. */
    public function copy():Board {
        var b = new Board();
        b.pieces = [for (row in pieces) row.copy()];
        b.whiteToMove = whiteToMove;
        return b;
    }

    public function get(r:Int, c:Int):Int return (r >= 0 && r < 8 && c >= 0 && c < 8) ? pieces[r][c] : 0;
    public function set(r:Int, c:Int, v:Int) { if (r >= 0 && r < 8 && c >= 0 && c < 8) pieces[r][c] = v; }

    /** Row/col to UCI square (e.g. 0,4 -> "e8"). */
    public static function toSquare(r:Int, c:Int):String {
        return String.fromCharCode("a".code + c) + (8 - r);
    }
}
