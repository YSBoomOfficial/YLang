//
//  Matchers.swift
//  YLang
//
//  Created by Yash Shah on 02/06/2025.
//

enum Matchers {
    static func isWhitespace(_ char: Character) -> Bool {
        char == "\n" || char == "\r" || char == "\t" || char == " "
    }
    
    static func isAnyQuote(_ char: Character) -> Bool {
        char == "'" || char == #"""#
    }
    
    static func isNumber(_ char: Character) -> Bool {
        "0"..."9" ~= char
    }
    
    static func isAnyBrace(_ char: Character) -> Bool {
        TokenType.parenthesis.contains(char)
    }
    
    static func isOperator(_ char: Character) -> Bool {
        TokenType.operators.contains(char)
    }
    
    static func isPunctuation(_ char: Character) -> Bool {
        TokenType.punctuation.contains(char)
    }
    
    static func isIdentifier(_ char: Character) -> Bool {
        switch char {
            case "a"..."z": true
            case "A"..."Z": true
            case "_": true
            default: false
        }
    }
}
