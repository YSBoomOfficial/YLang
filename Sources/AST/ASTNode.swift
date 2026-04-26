//
//  ExprASTNode.swift
//  YLang
//
//  Created by Yash Shah on 05/06/2025.
//

import Foundation

// MARK: Base types
class Expr {}

class SingleValueExpr<T>: Expr {
    let value: T
    init(value: T) {
        self.value = value
    }
}

// MARK: Composed Expr & Decl types

class BinaryExpr: Expr {
    let lhs: Expr
    let op: Operator
    let rhs: Expr

    init(
        lhs: Expr,
        op: Operator,
        rhs: Expr
    ) {
        self.lhs = lhs
        self.op = op
        self.rhs = rhs
    }
}

enum LiteralExpr {
    class String: SingleValueExpr<String> {}
    class Character: SingleValueExpr<Character> {}
    class Integer: SingleValueExpr<Int> {}
    class Doule: SingleValueExpr<Double> {}
}

class IdentifierDecl: SingleValueExpr<String> {}

class TypeDecl: SingleValueExpr<String> {}

class VariableBinding: Expr {
    let isMutable: Bool // let (immutable) or var (mutable)
    let identifier: IdentifierDecl
    let typeAnnotation: TypeDecl? // optional type annotaiotn
    let value: Expr

    init(
        isMutable: Bool,
        identifier: String,
        typeAnnotation: String? = nil,
        value: Expr
    ) {
        self.isMutable = isMutable
        self.identifier = .init(value: identifier)
        self.typeAnnotation = if let typeAnnotation { .init(value: typeAnnotation) } else { nil }
        self.value = value
    }
}

class FunctionDecl: Expr {
    let identifier: IdentifierDecl
    let params: [(key: IdentifierDecl, value: Expr)]
    let returnType: TypeDecl
    let body: Expr

    init(
        identifier: String,
        params: [(key: IdentifierDecl, value: Expr)],
        returnType: String,
        body: Expr
    ) {
        self.identifier = .init(value: identifier)
        self.params = params
        self.returnType = .init(value: identifier)
        self.body = body
    }
}

class FunctionCallExpr: Expr {
    let callee: IdentifierDecl
    let params: [(key: IdentifierDecl?, value: Expr)]

    init(
        callee: IdentifierDecl,
        params: [(key: IdentifierDecl?, value: Expr)]
    ) {
        self.callee = callee
        self.params = params
    }
}
