//
//  Parenthesis.swift
//  YLang
//
//  Created by Yash Shah on 03/06/2025.
//

import Foundation

public enum Parenthesis: String, Hashable, Sendable, CaseIterable {
    case leftAngle = "<"
    case rightAngle = ">"

    case leftParen = "("
    case rightParen = ")"

    case leftSquare = "["
    case rightSquare = "]"
    
    case leftBrace = "{"
    case rightBrace = "}"
}
