//
//  TokenType+Ext.swift
//  YLang
//
//  Created by Yash Shah on 02/06/2025.
//

func ~=(
    pattern: (TokenType) -> Bool,
    value: TokenType
) -> Bool {
    return pattern(value)
}
