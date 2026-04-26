//
//  Keyword.swift
//  YLang
//
//  Created by Yash Shah on 01/06/2025.
//

public enum Keyword: String, Hashable, Sendable, CaseIterable {
    // MARK: Variable
    case `let` = "let"
    case `var` = "var"

    // MARK: Control Flow
    case `if` = "if"
    case `else` = "else"
    case `return` = "return"
    case `break` = "break"
    case `continue` = "continue"

    // MARK: Boolean
    case `true` = "true"
    case `false` = "false"

    // MARK: Function
    case fn = "fn"

    // MARK: Loop
    case `for` = "for"
    case `in` = "in"
}
