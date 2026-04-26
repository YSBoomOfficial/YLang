//
//  Literal.swift
//  YLang
//
//  Created by Yash Shah on 03/06/2025.
//

import Foundation

public enum Literal: Hashable, Sendable {
    case integer(Int)
    case double(Double)
    case character(Character)
    case string(String)
    
    var value: String {
        switch self {
            case .integer(let value): String(value)
            case .double(let value): String(value)
            case .character(let value): "'\(value)'"
            case .string(let value): "\"\(value)\""
        }
    }
    
    static let doubleQuote = #"""#
    static let singleQuote = "'"
}
