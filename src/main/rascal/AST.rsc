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
  | valueDecl(ValueDecl valDecl)
  | dataDecl(DataDecl dataDefinition)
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
  = tp(TypeName name)
  ;

data TypeName
  = userType(str name)
  | intType()
  | boolType()
  | charType()
  | stringType()
  | realType()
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
  | avEmptyAscii()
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

data ValueDecl
  = valueDecl(str name, Type typ, Literal val)
  ;

data DataDecl
  = dataDecl(str name, Type typ, DataValue val)
  ;

data DataValue
  = setValue(DataElement head, list[DataElementTail] tail)
  | listValue(DataElement head, list[DataElementTail] tail)
  ;

data DataElementTail
  = dataElementTail(DataElement next)
  ;

data DataElement
  = elementRef(str name)
  | elementLiteral(Literal val)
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
  | litEmptyAscii()
  | litInt(int intVal)
  | litFloat(real floatVal)
  | litChar(str charVal)
  | litString(str stringVal)
  ;
