//
//  Parser.swift
//  YLang
//
//  Created by Yash Shah on 02/06/2025.
//

// MARK: Recursive Decent Parser
class Parser {
    fileprivate let tokeniser: Tokeniser
    
    init(tokeniser: Tokeniser) {
        self.tokeniser = tokeniser
        
        if tokeniser.current.isSkippable {
            advanceToken()
        }
    }
    
    func parse() {
        // parse whole file (till EOF token)
        while tokeniser.current != .endOfFile {
            parseTokens()
        }
    }
    
    private func parseTokens() {
        switch tokeniser.current {
            case .keyword(let kw): switch kw {
                case .let, .var: parseVariableBinding()
                case .fn: parseFunctionExpr()
                case .for: parseForLoop()
                case .if: parseIfBlock()
                default: advanceToken()
            }
            case .identifier: parseFunctionCallExpr()
            default: advanceToken()
        }
    }
}

// MARK: Parse variables and expressions
private extension Parser {
    // parses an expression expression in the from
    // <expr>
    // <literal> { <operator> <expr> }
    func parseExpr() {
        let openGrouping = matchIfExists(tokenType: .parenthesis(.leftParen))
        // lhs
        if !matchIfExists(predicate: \.isIdentifier) {
            match(predicate: \.isLiteral)
        }
        
        // match any binary/ infix operators
        let opExists = matchIfExists { token in
            if case .operator(let op) = token {
                op.isBinaryOperator
            } else {
                false
            }
        }
        
        guard opExists else { return }
        // if a binary operator exists, recursively parse rhs as rhs could also be a binary <expr>
        parseExpr()
        
        if openGrouping {
            match(tokenType: .parenthesis(.rightParen))
        }
    }

    // parse a variable binding in the form
    // let/var <identifier>: <identifier> = <expr>
    func parseVariableBinding() {
        match { $0 == .keyword(.let) || $0 == .keyword(.var) }
        match(predicate: \.isIdentifier)
        if matchIfExists(tokenType: .punctuation(.colon)) {
            match(predicate: \.isIdentifier)
        }
        match(tokenType: .operator(.equals))
        parseExpr()
    }
}

// MARK: Parse conditionals
private extension Parser {
    // parse a conditional expression in the form
    // if <expr> { <block> }
    func parseIfBlock() {
        match(tokenType: .keyword(.if))
        parseExpr()
        
        parseBlock()
        
        if tokeniser.current == .keyword(.else) {
            // parse `else` or `else if` block
            parseElseBlock()
        }
    }
    
    // parse a conditional expression in the form
    // else if <expr> { <block> }
    // else { <block> }
    func parseElseBlock() {
        match(tokenType: .keyword(.else))
        guard tokeniser.current != .keyword(.if) else {
            // parse `else if` block
            parseIfBlock()
            return
        }
        
        parseBlock()
    }
}

// MARK: Parse for loop
private extension Parser {
    // parse a for loop in the form
    // for <identifier> in <identifier> { <block-body> }
    func parseForLoop() {
        match(tokenType: .keyword(.for))
        match(predicate: \.isIdentifier)
        match(tokenType: .keyword(.in))
        match(predicate: \.isIdentifier)
        parseBlock()
    }
}

// MARK: Parse Functions Declaration
private extension Parser {
    // parse a function declaration and body in the form
    // func <identifier>(<parameter-list>): <identifier> { <block> }
    func parseFunctionExpr() {
        parseFunctionDeclaration()
        parseBlock()
    }
    
    // parse a function declaration in the form
    // func <identifier>(<parameter-list>): <identifier>
    func parseFunctionDeclaration() {
        match(tokenType: .keyword(.fn))
        match(predicate: \.isIdentifier)
        parseFunctionDeclarationParameterListExpr()
        // parse optional return type annotation
        if matchIfExists(tokenType: .arrow) {
            match(predicate: \.isIdentifier)
        }
    }
    
    // parse a function parameter list in the form
    // <parameter-list>:
    // ()
    // (<identifier>: <identifier>)
    // (<identifier>: <identifier>, <identifier>: <identifier>)
    func parseFunctionDeclarationParameterListExpr() {
        match(tokenType: .parenthesis(.leftParen))
        // early exist if param list is empty
        guard !matchIfExists(tokenType: .parenthesis(.rightParen)) else { return }
        
        // early exist if param list is empty
        while tokeniser.current != .parenthesis(.rightParen) {
            // (<identifier>: <identifier>, ...)
            // (key1: Type1, ...)
            match(predicate: \.isIdentifier)
            match(tokenType: .punctuation(.colon))
            match(predicate: \.isIdentifier)

            // match the list delimiter if it exists (which it always should except for the optional trailing comma)
            let matchedComma = matchIfExists(tokenType: .punctuation(.comma))
            // match the end of the parameter list and exit
            if matchIfExists(tokenType: .parenthesis(.rightParen)) { return }
            // the line below only runs if commas are omitted entirely
            // e.g.: (ke1: Type1 key2: Type2)
            // this would crash in the case above as no comma is present after Type1
            if !matchedComma { match(tokenType: .punctuation(.comma)) }
        }
    }
}

// MARK: Parse Functions Call
private extension Parser {
    
    func parseFunctionCallExpr() {
        match(predicate: \.isIdentifier)
        functionCallParameterListExpr()
    }
    
    // parse a function parameter list in the form
    // <parameter-list>:
    // <identifier>()
    // <identifier>(<identifier> = <expr>)
    // <identifier>(<expr>)
    // <identifier>(<identifier> = <expr>, <identifier> = <expr>)
    // <identifier>(<expr>, <identifier> = <expr>)
    func functionCallParameterListExpr() {
        match(tokenType: .parenthesis(.leftParen))
        // early exist if param list is empty
        guard !matchIfExists(tokenType: .parenthesis(.rightParen)) else { return }
        
        // loop till the end of the param list
        while tokeniser.current != .parenthesis(.rightParen) {
            if matchIfExists(predicate: \.isIdentifier) {
                // if an <identifier> was found
                if matchIfExists(tokenType: .operator(.equals)) {
                    if !matchIfExists(predicate: \.isIdentifier) {
                        // = sign was found but no <identifier> was found, try parse it as an <expr>
                        // print(str = "hello")
                        parseExpr()
                    }
                    
                    // = sign was found and <identifier> was found
                    // treat first <identifier> as param name and second <identifier> as param value
                    // print(str = text)
                    // we consumed identifier already
                }
                
                // = sign was not found so treat it as an <identifier> (e.g: could be a variable)
                // print(text)
                // we consumed identifier already
            } else {
                // if no <identifier> was found, try parse it as an <expr>
                // print("hello")
                parseExpr()
            }
            
            // match the list delimiter if it exists (which it always should except for the optional trailing comma)
            let matchedComma = matchIfExists(tokenType: .punctuation(.comma))
            // match the end of the parameter list and exit
            if matchIfExists(tokenType: .parenthesis(.rightParen)) { return }
            // the line below only runs if commas are omitted entirely
            // e.g.: (ke1 = Type1 key2 = Type2)
            // this would crash in the case above as no comma is present after Type1
            if !matchedComma { match(tokenType: .punctuation(.comma)) }
        }
    }
}

// MARK: Parse blocks
private extension Parser {
    // parse a block of code surrounded by <block> = `{ <code> }`
    // used for function body, if, else if, else
    func parseBlock() {
        match(tokenType: .parenthesis(.leftBrace))
        // early exist if block is empty
        guard !matchIfExists(tokenType: .parenthesis(.rightBrace)) else { return }
        
        // loop while the block isn't closed
        while tokeniser.current != .parenthesis(.rightBrace) {
            // if we reached the end of the file before seeing a closing brace, break out of the loop (not return)
            // this will always fail as there is no } after EOF, this prevents unclosed blocks 
            if tokeniser.current == .endOfFile { break }
            // parse the tokens inside the current block
            parseTokens()
        }
        match(tokenType: .parenthesis(.rightBrace))
    }
}

// MARK: Parser Util
private extension Parser {
    // only call matchAnyIdentifier() if the current type is an identifier
    @discardableResult
    func matchIdentifierIfExists() -> Bool {
        if tokeniser.current.isIdentifier {
            match(predicate: \.isIdentifier)
            return true
        } else {
            return false
        }
    }

    // MARK: Token Matching Utils
    // only call advanceToken() if it matches the given type else no-op
    @discardableResult
    func matchIfExists(tokenType type: TokenType) -> Bool {
        guard tokeniser.current == type else { return false }
        match(tokenType: type)
        return true
    }
    
    // only call advanceToken() if it given predicate evaluates to true else no-op
    @discardableResult
    func matchIfExists(predicate: (TokenType) -> Bool) -> Bool {
        guard predicate(tokeniser.current) else { return false }
        match(predicate: predicate)
        return true
    }
    
    // call advanceToken() if it matches the given type else fatalError
    func match(tokenType: TokenType) {
        guard tokeniser.current == tokenType else {
            fatalError("Expecting \(tokenType) but received \(tokeniser.current)")
        }
        advanceToken()
    }
    
    // call advanceToken() if it given predicate evaluates to true else fatalError
    func match(predicate: (TokenType) -> Bool) {
        guard predicate(tokeniser.current) else {
            fatalError("Expecting `predicate(currentToken)` to return true, but received \(tokeniser.current)")
        }
        advanceToken()
    }
    
    // MARK: Consume Token
    // consume the current token till we reach a non-skippable token
    func advanceToken() {
        tokeniser.advance()
        while tokeniser.current.isSkippable { tokeniser.advance() }
    }
}
