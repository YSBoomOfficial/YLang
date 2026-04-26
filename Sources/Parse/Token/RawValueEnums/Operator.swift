//
//  Operator.swift
//  YLang
//
//  Created by Yash Shah on 03/06/2025.
//

import Foundation

public enum Operator: String, Hashable, Sendable, CaseIterable {
    case plus = "+"
    case minus = "-"
    case multiply = "*"
    case divide = "/"
    case modulus = "%"
    case equals = "="
    
    var isBinaryOperator: Bool {
        switch self {
            case .plus, .minus, .multiply, .divide, .modulus: true
            default: false
        }
    }
    
}
