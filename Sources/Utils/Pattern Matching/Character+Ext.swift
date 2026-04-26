//
//  Character+Ext.swift
//  YLang
//
//  Created by Yash Shah on 02/06/2025.
//

func ~=(
    pattern: (Character) -> (Bool),
    value: Character
) -> Bool {
    pattern(value)
}

func ==(lhs: Character, rhs: String) -> Bool {
    String(lhs) == rhs
}
