//
//  CharStream.swift
//  YLang
//
//  Created by Yash Shah on 02/06/2025.
//

// https://github.com/apbendi/bitsy-swift/blob/master/bitsy-swift/CharStream.swift

struct CharStream: ExpressibleByStringLiteral {
    fileprivate let string: String
    fileprivate var index: String.Index

    init(string: String) {
        self.string = string
        self.index = self.string.startIndex
    }
    
    init(stringLiteral value: StringLiteralType) {
        self.init(string: value)
    }
    
    init(unicodeScalarLiteral value: String) {
        self.init(string: value)
    }
    
    init(extendedGraphemeClusterLiteral value: String) {
        self.init(string: value)
    }
    
    var hasMore: Bool { index != string.endIndex }
    
    var previous: Character = " "

    var current: Character { string[index] }
    
    mutating func advance() {
        guard hasMore else { return }
        previous = current
        index = string.index(after: index)
    }
    
    func peek() -> Character? {
        guard hasMore else { return nil }
        let nextIdx = string.index(after: index)
        guard nextIdx != string.endIndex else { return nil }
        return string[nextIdx]
    }
}
