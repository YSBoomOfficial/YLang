//
//  CharStreamTest.swift
//  YLang
//
//  Created by Yash Shah on 04/06/2025.
//

import Testing
@testable import YLang

struct CharStreamTest {
    @Test
    func emptyCharStream() {
        let sut = CharStream(string: "")
        #expect(!sut.hasMore)
        #expect(sut.peek() == nil)
    }
    
    @Test
    func charStream() {
        var sut: CharStream = "123"
        #expect(sut.hasMore)
        #expect(sut.current == "1")
        #expect(sut.peek() == "2")
        
        sut.advance()
        
        #expect(sut.hasMore)
        #expect(sut.previous == "1")
        #expect(sut.current == "2")
        #expect(sut.peek() == "3")
        
        sut.advance()
        
        #expect(sut.hasMore)
        #expect(sut.previous == "2")
        #expect(sut.current == "3")
        #expect(sut.peek() == nil)
        
        sut.advance()
        
        #expect(!sut.hasMore)
        #expect(sut.previous == "3")
        #expect(sut.peek() == nil)
    }
}
