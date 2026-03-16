package;

import sys.io.File;
import sys.io.FileOutput;

class Uci {
    public var onUci:Void->Void;
    public var onIsReady:Void->Void;
    public var onNewGame:Void->Void;
    public var onPosition:String->Array<String>->Void;
    public var onGo:Array<String>->Void;

    private static var log:FileOutput;

    public function new() {
        // Create or overwrite engine_log.txt in the same folder
        log = File.write("engine_log.txt", false);
    }

    public function loop() {
        while (true) {
            try {
                var line = Sys.stdin().readLine();
                if (line == null) break;
                
                log.writeString("RECEIVE: " + line + "\n");
                log.flush();

                var tokens = line.split(" ");
                if (tokens.length == 0) continue;
                var cmd = tokens.shift();

                switch (cmd) {
                    case "uci": if (onUci != null) onUci();
                    case "isready": if (onIsReady != null) onIsReady();
                    case "ucinewgame": if (onNewGame != null) onNewGame();
                    case "position": 
                        var type = tokens.shift();
                        if (onPosition != null) onPosition(type, tokens);
                    case "go": 
                        if (onGo != null) onGo(tokens); // Pass the parameters (depth, wtime, etc.)
                    case "quit": 
                        log.close();
                        Sys.exit(0);
                }
            } catch (e:haxe.io.Eof) {
                break;
            } catch (e:Dynamic) {
                log.writeString("ERROR: " + Std.string(e) + "\n");
                continue; 
            }
        }
    }

    public static function send(msg:String) {
        log.writeString("SEND: " + msg + "\n");
        log.flush();
        Sys.println(msg);
        Sys.stdout().flush();
    }
}