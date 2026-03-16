package;

class Main {
    static function main() {
        var board = new Board();
        var uci = new Uci();

        uci.onUci = function() {
            Uci.send("id name GreatMaw");
            Uci.send("id author Maw");
            Uci.send("uciok");
        };

        uci.onIsReady = function() {
            Uci.send("readyok");
        };

        uci.onPosition = function(type:String, moves:Array<String>) {
            board.setToStart();
            var i = 0;
            while (i < moves.length && moves[i] != "moves") i++;
            i++; // skip "moves"
            while (i < moves.length) {
                board.applyUciMove(moves[i]);
                board.whiteToMove = !board.whiteToMove;
                i++;
            }
        };

        uci.onGo = function(args:Array<String>) {
            var move = MoveLogic.pickRandomLegalMove(board);
            Uci.send("info depth 1 score cp 0 nodes 1");
            Sys.sleep(0.3); // wait a bit to simulate thinking
            Uci.send("bestmove " + move);
        };

        uci.loop();
    }
}
