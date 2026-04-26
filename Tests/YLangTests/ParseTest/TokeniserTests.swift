//
//  TokeniserTests.swift
//  YLang
//
//  Created by Yash Shah on 03/06/2025.
//

import Testing
@testable import YLang

struct TokeniserTests {
    
    @Test
    func tokeniseEOF() {
        expectTokenisation(of: "", toBe: .endOfFile)
    }
    
    @Test(arguments: [" ", "\t", "\n", "\r"])
    func tokeniseWhitespace(space: String) {
        expectTokenisation(of: space, toBe: .whitespace(space))
    }
    
    @Test(arguments: [
        "this is a comment",
        "this is a /* comment*",
        #"this is *\a comment"#
    ])
    func tokeniseSingleLineComments(content: String) {
        expectTokenisation(
            of: "//\(content)",
            toBe: .comment(content, isBlockComment: false)
        )
        expectTokenisation(
            of: "/*\(content)*/",
            toBe: .comment(content, isBlockComment: true)
        )
    }
    
    @Test(arguments: [
        "this is a comment",
        "this is a comment*",
        "this is a// comment*",
        #"this is *\a comment"#,
    ])
    func tokeniseMultiLineComments(content: String) {
        let singleSUT =  makeTokeniser(for: "//\(content)\n//\(content)")
        #expect(singleSUT.current == .comment(content, isBlockComment: false))
        while singleSUT.current.isWhitespace { singleSUT.advance() }
        #expect(singleSUT.current == .comment(content, isBlockComment: false))
        
        expectTokenisation(
            of: "/*\(content)\n\(content)*/",
            toBe: .comment("\(content)\n\(content)", isBlockComment: true)
        )
    }
    
    @Test(arguments: TestConstants.validIdentifierChars + TestConstants.validNumericChars + TestConstants.validSymbolChars)
    func tokeniseCharacterLiteral(char: Character) {
        expectTokenisation(
            of: "'\(char)'",
            toBe: .literal(.character(char))
        )
    }
    
    @Test(arguments: ["", " ", "hello world", "test\ntest2"])
    func tokeniseStringLiteral(str: String) {
        expectTokenisation(
            of: "\"\(str)\"",
            toBe: .literal(.string(str))
        )
    }
    
    @Test(arguments: [0, -1, 12345, 1234567890123456789, -23])
    func tokeniseInteger(num: Int) {
        expectTokenisation(
            of: "\(num)",
            toBe: .literal(.integer(num))
        )
    }
    
    @Test(arguments: [0.9, -1.92, 123.45, 12345678901234.567890, -23.9438530])
    func tokeniseFloat(num: Double) {
        expectTokenisation(
            of: "\(num)",
            toBe: .literal(.double(num))
        )
    }
    
    @Test(arguments: Operator.allCases)
    func tokeniseOperator(op: Operator) {
        expectTokenisation(of: op.rawValue, toBe: .operator(op))
    }
    
    @Test(arguments: Parenthesis.allCases)
    func tokeniseParenthesis(paren: Parenthesis) {
        expectTokenisation(of: paren.rawValue, toBe: .parenthesis(paren))
    }
    
    @Test(arguments: Punctuation.allCases)
    func tokenisePunctuation(punc: Punctuation) {
        expectTokenisation(of: punc.rawValue, toBe: .punctuation(punc))
    }
    
    @Test(arguments: Keyword.allCases)
    func tokeniseKeywords(keywords: Keyword) {
        expectTokenisation(of: keywords.rawValue, toBe: .keyword(keywords))
    }
    
    @Test(arguments: [
        "a", "ab", "abc123", "_a", "a_", "_a_", "a123", "a123b",
        "myvar", "mylet", "notTrue", "isFalse", "doreturn",
        "true123", "false123", "true_", "letvarreturn"
    ])
    func tokeniseIdentifier(ident: String) {
        expectTokenisation(
            of: ident,
            toBe: .identifier(ident)
        )
    }
}
