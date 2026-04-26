//
//  Tokeniser.swift
//  YLang
//
//  Created by Yash Shah on 02/06/2025.
//

class Tokeniser {
    private var codeStream: CharStream
    private(set) internal var current = TokenType.whitespace("")
    
    init(code: CharStream) {
        codeStream = code
        advance()
    }
    
    func advance() {
        current = takeNext()
        
        if case .whitespace = current {} else {
            print(current)
        }
    }
    
    func takeNext() -> TokenType {
        guard codeStream.hasMore else { return .endOfFile }
        
        return switch codeStream.current {
            case Matchers.isWhitespace: .whitespace(take(while: Matchers.isWhitespace))
            case Matchers.isIdentifier: takeIdentifier()
            case Matchers.isNumber: takeNumeric()
            case Matchers.isOperator: takeOperator()
            case Matchers.isPunctuation: takePunctuation()
            case Matchers.isAnyBrace: takeAnyBrace()
            case Matchers.isAnyQuote: takeAnyQuote()
            default: fatalError("Illegal Character: \"\(codeStream.current)\"")
        }
    }
}
// MARK: Non-trivial Tokenisation cases
private extension Tokeniser {
    func takeIdentifier() -> TokenType {
        // first half of identifier (only letters)
        let identPrefix = take(while: Matchers.isIdentifier)
        
        // the identPrefix could be a keyword or an identifier
        // true123 should be lexed as a single identifier
        // true 123 should be lexed as a .keyword(.true) and .literal(.integer("123"))
        guard codeStream.hasMore && !Matchers.isWhitespace(codeStream.current) else {
            return if let kw = Keyword(rawValue: identPrefix) {
                .keyword(kw)
            } else {
                .identifier(identPrefix)
            }
        }
        
        // if there's no space after the previous match, we match all alphanumeric characters
        // this is so that as `foo2` and `foo2bar` count as valid identifiers
        let identSuffix = take { Matchers.isIdentifier($0) || Matchers.isNumber($0) }
        
        return .identifier(identPrefix + identSuffix)
        
    }
    
    func takeOperator() -> TokenType {
        let char = takeOne()
        
        if codeStream.hasMore {
            if let token = handleOperatorEdgeCases(for: char) { return token }
        }
        
        // All other Binary Operators
        guard let op = Operator(rawValue: char) else {
            fatalError("Illegal Operator: \(char)")
        }
        
        return .operator(op)
    }

    func handleOperatorEdgeCases(for char: String) -> TokenType? {
        // negative number (-1)
        if char == Operator.minus.rawValue,
           Matchers.isNumber(codeStream.current) {
            return takeNumeric(isNegative: true)
        }
        
        // arrow (->)
        if char == Operator.minus.rawValue,
           codeStream.current == ">" {
            _ = takeOne()
            return .arrow
        }
        
        // block comments `/* ... */`
        if char == Operator.divide.rawValue,
           codeStream.current == Operator.multiply.rawValue {
            return takeBlockComment()
        }
        
        // single line comments `// ...`
        if char == Operator.divide.rawValue,
           codeStream.current == Operator.divide.rawValue {
            return takeSingleLineComment()
        }
        
        return nil
    }
    
    func takeNumeric(isNegative: Bool = false) -> TokenType {
        // tokenise the whole part of the number
        let positiveWhole = take(while: Matchers.isNumber)
        // apply the sign, if called from previously tokenising a `-` (minus) operator
        let whole = isNegative ? "-" + positiveWhole : positiveWhole
        
        if codeStream.hasMore && codeStream.current == "." {
            // found decimal point
            _ = takeOne() // consume the decimal point
            
            // take the remaining numbers after the decimal point same way we did to match the whole part above
            let fractional = take(while: Matchers.isNumber)
            
            // combine whole whole and fractional part
            return .literal(.double(
                Double(whole + "." + fractional)!
            ))
        } else {
            // no decimal point found, return as an int
            return .literal(.integer(
                Int(whole)!
            ))
        }
    }
}

// MARK: Trivial Tokenisation cases
private extension Tokeniser {
    func takeAnyBrace() -> TokenType {
        let char = takeOne()
        guard let paren = Parenthesis(rawValue: char) else {
            fatalError("Unexpected Paren String: \(char)")
        }
        return .parenthesis(paren)
    }
    
    func takePunctuation() -> TokenType {
        let char = takeOne()
        guard let punc = Punctuation(rawValue: String(char)) else {
            fatalError("Illegal Punctuation: \(char)")
        }
        return .punctuation(punc)
    }
}

// MARK: String and Character Literal Tokenisation
private extension Tokeniser {
    func takeAnyQuote() -> TokenType {
        let quote = takeOne()
        return switch quote {
            case Literal.doubleQuote: takeStringLiteral()
            case Literal.singleQuote: takeCharLiteral()
            default: fatalError("Illegal Quote: \(quote)")
        }
    }
    
    func takeStringLiteral() -> TokenType {
        let str = take {
            if $0 == Literal.doubleQuote {
                codeStream.previous == #"\"#
            } else { true }
        }
        
        _ = takeOne()
        
        return .literal(.string(str))
    }
    
    func takeCharLiteral() -> TokenType {
        let char = takeOne()
        
        guard codeStream.hasMore, codeStream.current == "'" else {
            fatalError("'\(char)\(codeStream.current)' is not a valid Character Literal")
        }
        _ = takeOne()
        
        return .literal(.character(Character(char)))
    }
}

// MARK: Comment Tokenisation
private extension Tokeniser {
    func takeBlockComment() -> TokenType {
        _ = takeOne() // take the * from /* (the / was already matched in takeOperator())

        let comment = take {
            !($0 == "*" && codeStream.peek() == "/")
        }
        
        _ = takeOne()
        
        return .comment(String(comment), isBlockComment: true)
    }
    
    func takeSingleLineComment() -> TokenType {
        _ = takeOne()
        let comment = take { $0 != "\n" }
        return .comment(String(comment), isBlockComment: false)
    }
}

// MARK: Tokeniser Util methods
private extension Tokeniser {
    func takeOne() -> String {
        let charString = String(codeStream.current)
        codeStream.advance()
        return charString
    }
    
    func take(while matches: (Character) -> Bool) -> String {
        var taken = ""
        while codeStream.hasMore && matches(codeStream.current) {
            taken += takeOne()
        }
        return taken
    }
}
