//
//  MatchersTest.swift
//  YLang
//
//  Created by Yash Shah on 03/06/2025.
//

import Testing
@testable import YLang

struct MatchersTest {
    @Test(arguments: ["\n", "\r" ,"\t", " "])
    func isWhiteSpaceSuccess(_ char: Character) {
        #expect(Matchers.isWhitespace(char))
    }
    
    @Test(arguments: ["a", "B", "1", "@", "#", "["])
    func isWhiteSpaceFailure(_ char: Character) {
        #expect(!Matchers.isWhitespace(char))
    }
    
    @Test(arguments: [#"""#, "'"])
    func isAnyQuoteSuccess(_ char: Character) {
        #expect(Matchers.isAnyQuote(char))
    }
    
    @Test(arguments: ["a", "B", "1", "@", "#", "["])
    func isAnyQuoteFailure(_ char: Character) {
        #expect(!Matchers.isAnyQuote(char))
    }
    
    @Test(arguments: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"])
    func isNumberSuccess(_ char: Character) {
        #expect(Matchers.isNumber(char))
    }
    
    @Test(arguments: ["a", "B", "@", "#", "[", "."])
    func isNumberFailure(_ char: Character) {
        #expect(!Matchers.isNumber(char))
    }
    
    @Test(arguments: ["(", ")", "[", "]", "{", "}", "<", ">"])
    func isAnyBraceSuccess(_ char: Character) {
        #expect(Matchers.isAnyBrace(char))
    }
    
    @Test(arguments: ["a", "B", "1", "@", "#", "."])
    func isAnyBraceFailure(_ char: Character) {
        #expect(!Matchers.isAnyBrace(char))
    }
    
    @Test(arguments: ["+", "-", "*", "/", "%", "="])
    func isOperatorSuccess(_ char: Character) {
        #expect(Matchers.isOperator(char))
    }
    
    @Test(arguments: ["a", "B", "1", "@", "#", ")", "."])
    func isOperatorFailure(_ char: Character) {
        #expect(!Matchers.isOperator(char))
    }
    
    @Test(arguments: [".", ",", ":"])
    func isPunctuationSuccess(_ char: Character) {
        #expect(Matchers.isPunctuation(char))
    }
    
    @Test(arguments: ["a", "B", "1", "@", "#", ")"])
    func isPunctuationFailure(_ char: Character) {
        #expect(!Matchers.isPunctuation(char))
    }
    
    @Test(arguments: TestConstants.validIdentifierChars)
    func isIdentifierSuccess(_ char: Character) {
        #expect(Matchers.isIdentifier(char))
    }
    
    @Test(arguments: ["1", "@", "#", ")", "."])
    func isIdentifierFailure(_ char: Character) {
        #expect(!Matchers.isIdentifier(char))
    }
}
