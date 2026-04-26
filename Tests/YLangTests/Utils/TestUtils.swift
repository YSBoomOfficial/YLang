//
//  TestUtils.swift
//  YLang
//
//  Created by Yash Shah on 04/06/2025.
//

import Testing
@testable import YLang

enum TestConstants {
    static let validIdentifierChars = "_abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ".map(Character.init)
    static let validNumericChars = "1234567890".map(Character.init)
    static let validSymbolChars = ".,:;()[]+-*/%^<>!="
}

func makeTokeniser(for code: String) -> Tokeniser {
    Tokeniser(code: CharStream(string: code))
}

func expectTokenisation(
    of code: String,
    toBe tokenType: TokenType,
    fileID: String = #fileID,
    filePath: String = #filePath,
    line: Int = #line,
    column: Int = #column
) {
    let tokeniser = makeTokeniser(for: code)
    #expect(
        tokeniser.current == tokenType,
        "Expected \(tokeniser.current) to be \(tokenType)",
        sourceLocation: .init(
            fileID: fileID,
            filePath: filePath,
            line: line,
            column: column
        )
    )
}
