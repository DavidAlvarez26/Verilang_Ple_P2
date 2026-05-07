module Syntax

layout Layout = WhitespaceOrComment* !>> [\ \t\n\r];

lexical WhitespaceOrComment
  = [\ \t\n\r]
  | @category="Comment" "//" ![\n]* $
  | @category="Comment" "/*" (![*] | [*] !>> [/])* "*/"
  ;

keyword Keywords
  = "defmodule" | "using"         | "defspace"      | "defrule"
  | "defoperator"                 | "defexpression" | "defvar"
  | "defvalue"  | "defdata"
  | "forall"    | "exists"        | "end"           | "defer"
  | "and"       | "or"            | "neg"           | "in"
  | "true"      | "false"         | "empty"         | "Int"           | "Bool"
  | "Char"      | "String"        | "Real"
  ;

lexical Id
  = ([a-zA-Z] [a-zA-Z0-9\-]* !>> [a-zA-Z0-9\-]) \ Keywords;

lexical IntLit
  = ([0-9] [0-9]* !>> [0-9]);

lexical FloatLit
  = ([0-9] [0-9]* "." [0-9] [0-9]* !>> [0-9]);

lexical CharLit
  = "\'" ![\'\n\r] "\'";

lexical StringLit
  = "\"" ![\"\n\r]* "\"";

start syntax Program
  = program: Module m
  ;

syntax Module
  = \module: "defmodule" Id name
             Import*     imports
             Declaration* decls
             "end"
  ;

syntax Import
  = importDecl: "using" Id name
  ;

syntax Declaration
  = spaceDecl: SpaceDecl decl
  | operatorDecl: OperatorDecl decl
  | varDecl: VarDecl decl
  | valueDecl: ValueDecl decl
  | dataDecl: DataDecl decl
  | ruleDecl: RuleDecl decl
  | expressionDecl: ExpressionDecl decl
  ;

syntax SpaceDecl
  = noParent: "defspace" Id name                "end"
  | withParent: "defspace" Id name "\<" Id parent "end"
  ;

syntax OperatorDecl
  = noAttrs: "defoperator" Id name ":" Type head SigTail* tail "end"
  | withAttrs: "defoperator" Id name ":" Type head SigTail* tail Attributes attrs "end"
  ;

syntax Type
  = tp: TypeName name
  ;

syntax TypeName
  = userType: Id name
  | intType: "Int"
  | boolType: "Bool"
  | charType: "Char"
  | stringType: "String"
  | realType: "Real"
  ;

syntax SigTail
  = sigTail: "-\>" Type next
  ;

syntax Attributes
  = attrs: "[" AttrItem+ items "]"
  ;

syntax AttrItem
  = noVal: Id key
  | withVal: Id key ":" AttrValue val
  ;

syntax AttrValue
  = avId: Id name
  | avEmpty: "∅"
  | avEmptyAscii: "empty"
  | avTrue: "true"
  | avFalse: "false"
  ;

syntax VarDecl
  = varDecl: "defvar" Binder head BinderTail* tail "end"
  ;

syntax BinderTail
  = binderTail: "," Binder next
  ;

syntax Binder
  = binder: Id name ":" Type typ
  ;

syntax ValueDecl
  = valueDecl: "defvalue" Id name ":" Type typ "=" Literal val "end"
  ;

syntax DataDecl
  = dataDecl: "defdata" Id name ":" Type typ "=" DataValue val "end"
  ;

syntax DataValue
  = setValue: "{" DataElement head DataElementTail* tail "}"
  | listValue: "[" DataElement head DataElementTail* tail "]"
  ;

syntax DataElementTail
  = dataElementTail: "," DataElement next
  ;

syntax DataElement
  = elementRef: Id name
  | elementLiteral: Literal val
  ;

syntax RuleDecl
  = ruleDecl: "defrule" "(" Term lhs ")" "-\>" "(" Term rhs ")" "end"
  ;

syntax ExpressionDecl
  = exprDecl: "defexpression" Formula body "end"
  ;

syntax Term
  = term: TermAtom+ atoms
  ;

syntax TermAtom
  = idAtom: Id name
  | parenAtom: "(" Term inner ")"
  ;

syntax Formula
  = left bicond: Formula lhs "≡"   Formula rhs
  > left impl:   Formula lhs "=\>" Formula rhs
  > left disj:   Formula lhs "or" Formula rhs
  > left conj:   Formula lhs "and" Formula rhs
  > neg:         "neg" Formula f
  | quant: Quantifier q
  | \rel:  RelExpr r
  | paren: "(" Formula inner ")"
  ;

syntax Quantifier
  = forallQ: "forall" Id var "in" Id space "." Formula body
  | existsQ: "exists" Id var "in" Id space "." Formula body
  ;

syntax RelExpr
  = relOp: ArithExpr lhs RelOp op ArithExpr rhs
  | plain: ArithExpr e
  ;

syntax RelOp
  = lt: "\<" !>> [=\>]
  | gt: "\>" !>> [=]
  | le: "\<="
  | ge: "\>="
  | ne: "\<\>"
  | eq: "=" !>> [=\>]
  ;

syntax ArithExpr
  = left  add:  ArithExpr lhs "+"          ArithExpr rhs
  | left  sub:  ArithExpr lhs "-" !>> [\>] ArithExpr rhs
  > left  mul:  ArithExpr lhs "*" !>> [*]  ArithExpr rhs
  | left  divi: ArithExpr lhs "/"          ArithExpr rhs
  | left  modu: ArithExpr lhs "%"          ArithExpr rhs
  > right pow:  ArithExpr base "**"        ArithExpr exp
  > uNeg:       "-" !>> [\>]               ArithExpr e
  | lit:        Literal v
  | term:       Term t
  | paren:      "(" ArithExpr inner ")"
  ;

syntax Literal
  = @category="constant.language" litTrue:  "true"
  | @category="constant.language" litFalse: "false"
  | @category="constant.language" litEmpty: "∅"
  | @category="constant.language" litEmptyAscii: "empty"
  | @category="constant.numeric"  litInt:   IntLit n
  | @category="constant.numeric"  litFloat: FloatLit n
  | @category="constant.character" litChar:  CharLit c
  | @category="constant.character" litString: StringLit s
  ;
