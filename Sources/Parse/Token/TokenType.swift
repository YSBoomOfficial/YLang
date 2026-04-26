//
//  TokenType.swift
//  YLang
//
//  Created by Yash Shah on 01/06/2025.
//

public enum TokenType: Hashable, Sendable {
    case keyword(Keyword)
    case identifier(String)
    
    case `operator`(Operator)
    case parenthesis(Parenthesis)
    case punctuation(Punctuation)
    case arrow
    case literal(Literal)
    
    case comment(String, isBlockComment: Bool)
    case whitespace(String)
    case endOfFile
    
    public var text: String {
        switch self {
            case .keyword(let kw): kw.rawValue
            case .identifier(let ident): ident
                
            case .`operator`(let op): op.rawValue
            case .parenthesis(let paren): paren.rawValue
            case .punctuation(let punc): punc.rawValue
            case .arrow: "->"
            case .literal(let literal): literal.value
                
            case .comment(let text, let isBlock): if isBlock { "/*\(text)*/" } else { "//\(text)" }
            case .whitespace(let text): text
            case .endOfFile: "EOF"
        }
    }
    
    static let operators = Operator.allCases.map { Character($0.rawValue) }
    static let punctuation = Punctuation.allCases.map { Character($0.rawValue) }
    static let parenthesis = Parenthesis.allCases.map { Character($0.rawValue) }
}

extension TokenType {
    var isIdentifier: Bool {
        switch self {
            case .identifier: true
            default: false
        }
    }
    
    var isLiteral: Bool {
        switch self {
            case .keyword(let kw): kw == .true || kw == .false
            case .literal: true
            default: false
        }
    }
    
    var isWhitespace: Bool {
        switch self {
            case .whitespace: true
            default: false
        }
    }
    
    var isSkippable: Bool {
        switch self {
            case .whitespace, .comment: true
            default: false
        }
    }
    
    // MARK: AdditionPrecedence
    var hasAdditionPrecedence: Bool {
        switch self {
            case .operator(.plus), .operator(.minus): true
            default: false
        }
    }
    
    // MARK: MultiplicationPrecedence
    var hasMultiplicationPrecedence: Bool {
        switch self {
            case .operator(.multiply), .operator(.divide), .operator(.modulus): true
            default: false
        }
    }
}
