module AST

data Program
  = program(Module m)
  ;

data Module
  = \module(str name, list[Import] imports, list[Declaration] decls)
  ;

data Import
  = importDecl(str name)
  ;

data Declaration
  = spaceDecl(SpaceDecl space)
  | operatorDecl(OperatorDecl operator)
  | varDecl(VarDecl vars)
  | ruleDecl(RuleDecl rule)
  | expressionDecl(ExpressionDecl expression)
  ;

data SpaceDecl
  = noParent(str name)
  | withParent(str name, str parent)
  ;

data OperatorDecl
  = noAttrs(str name, Type head, list[SigTail] tail)
  | withAttrs(str name, Type head, list[SigTail] tail, Attributes attrs)
  ;

data Type
  = tp(str name)
  ;

data SigTail
  = sigTail(Type next)
  ;

data Attributes
  = attrs(list[AttrItem] items)
  ;

data AttrItem
  = noVal(str key)
  | withVal(str key, AttrValue val)
  ;

data AttrValue
  = avId(str name)
  | avEmpty()
  | avTrue()
  | avFalse()
  ;

data VarDecl
  = varDecl(Binder head, list[BinderTail] tail)
  ;

data BinderTail
  = binderTail(Binder next)
  ;

data Binder
  = binder(str name, Type typ)
  ;

data RuleDecl
  = ruleDecl(Term lhs, Term rhs)
  ;

data ExpressionDecl
  = exprDecl(Formula body)
  ;

data Term
  = term(list[TermAtom] atoms)
  ;

data TermAtom
  = idAtom(str name)
  | parenAtom(Term inner)
  ;

data Formula
  = bicond(Formula lhs, Formula rhs)
  | impl(Formula lhs, Formula rhs)
  | disj(Formula lhs, Formula rhs)
  | conj(Formula lhs, Formula rhs)
  | neg(Formula f)
  | quant(Quantifier q)
  | \rel(RelExpr r)
  | paren(Formula inner)
  ;

data Quantifier
  = forallQ(str var, str space, Formula body)
  | existsQ(str var, str space, Formula body)
  ;

data RelExpr
  = relOp(ArithExpr lhs, RelOp op, ArithExpr rhs)
  | plain(ArithExpr e)
  ;

data RelOp
  = lt()
  | gt()
  | le()
  | ge()
  | ne()
  | eq()
  ;

data ArithExpr
  = add(ArithExpr lhs, ArithExpr rhs)
  | sub(ArithExpr lhs, ArithExpr rhs)
  | mul(ArithExpr lhs, ArithExpr rhs)
  | divi(ArithExpr lhs, ArithExpr rhs)
  | modu(ArithExpr lhs, ArithExpr rhs)
  | pow(ArithExpr base, ArithExpr exp)
  | uNeg(ArithExpr e)
  | lit(Literal v)
  | term(Term t)
  | paren(ArithExpr inner)
  ;

data Literal
  = litTrue()
  | litFalse()
  | litEmpty()
  | litInt(int intVal)
  | litFloat(real floatVal)
  ;
