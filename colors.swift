import ArgumentParser
import Cocoa

struct Parser {
    let file: String
    var start: String.Index
    var nxt: String.Index
    var line: Int = 0
    
    init(file: String) {
        self.file = file
        self.start = file.startIndex
        self.nxt = file.startIndex
    }
    
    mutating func parseNextColor() -> (name: String, color: String)? {
        var name: String?
        
        while let c = next() {
            switch (c) {
            case ";":
                while let x = next(), x != "\n" {}
                line += 1
                
            case "\n":
                line += 1
                
            case " ", "\r", "\t":
                continue
                
            case "a"..."z", "A"..."Z":
                start = file.index(before: nxt)
                if name != nil {
                    print("Expected hex string after color name at line: \(line), idx: \(nxt)")
                    return nil
                }
                while nxt < file.endIndex, file[nxt].isLetter || file[nxt].isNumber {
                    nxt = file.index(after: nxt)
                }
                name = String(file[start..<nxt])
                
            case "#":
                start = nxt
                guard let name else {
                    print("Expected name before color hex at line: \(line), idx: \(nxt)")
                    return nil
                }
                while nxt < file.endIndex, file[nxt].isHexDigit {
                    nxt = file.index(after: nxt)
                }
                let len = file.distance(from: start, to: nxt)
                if len != 6 && len != 8 {
                    print("Expected valid rgb or rgba hex string at line: \(line), idx: \(nxt)")
                    return nil
                }
                let hex = String(file[start..<nxt])
                return (name, hex)
                
            default:
                print("unrecognized character")
                return nil
            }
        }
        return nil
    }
    
    mutating func next() -> Character? {
        guard nxt < file.endIndex else {return nil}
        defer { nxt = file.index(after: nxt) }
        return file[nxt]
    }
}

func parseHexColor(_ hexString: String) -> NSColor? {
    var rgbaValue: UInt64 = 0
    guard Scanner(string: hexString).scanHexInt64(&rgbaValue) else {
        return nil
    }
    
    let red, green, blue, alpha: CGFloat
    
    if hexString.count == 6 {
        red = CGFloat((rgbaValue >> 16) & 0xFF) / 255.0
        green = CGFloat((rgbaValue >> 8) & 0xFF) / 255.0
        blue = CGFloat(rgbaValue & 0xFF) / 255.0
        alpha = 1.0
    } else if hexString.count == 8 {
        red = CGFloat((rgbaValue >> 24) & 0xFF) / 255.0
        green = CGFloat((rgbaValue >> 16) & 0xFF) / 255.0
        blue = CGFloat((rgbaValue >> 8) & 0xFF) / 255.0
        alpha = CGFloat(rgbaValue & 0xFF) / 255.0
    } else {
        return nil
    }
    
    return NSColor(calibratedRed: red, green: green, blue: blue, alpha: alpha)
}

@main
struct Colors: ParsableCommand {
    @Option(name: .shortAndLong, help: "Output file path for the .clr file")
    var name: String = "Colors"
    
    @Argument(help: "A file containing hex color values, one per line (e.g., NameOfColor #00AAFF)")
    var file: String
    
    @Flag(name: .shortAndLong, help: "Whether to print verbose output.")
    var verbose: Bool = false
    
    mutating func run() throws {
        let contents = try String(contentsOfFile: file, encoding: .utf8)
        var p = Parser(file: contents)
        let colorList = NSColorList(name: name)
        
        while let nextColor = p.parseNextColor() {
            guard let color = parseHexColor(nextColor.color) else {
                print("Invalid hex color, skipping")
                continue
            }
            if (verbose) { print("color: \(nextColor.name), hex: \(nextColor.color), value: \(color))") }
            colorList.setColor(color, forKey: nextColor.name)
        }
        
        let url = URL(fileURLWithPath: name + ".clr")
        do { try colorList.write(to: url) } catch {
            print("Error: Failed to write color list - \(error.localizedDescription)")
            throw ExitCode.failure
        }
    }
}
