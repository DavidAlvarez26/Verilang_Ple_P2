module Checker

import AST;
import List;
import Set;

extend analysis::typepal::TypePal;

data AType
  = veriType(str name)
  | veriUnknown()
  ;

str prettyAType(veriType(str name)) = name;
str prettyAType(veriUnknown()) = "unknown";

public str renderProgram(Program p) {
  list[Declaration] decls = declarations(p);
  return "module <moduleName(p)>: <size(decls)> declarations";
}

public list[str] check(Program p) {
  list[Declaration] decls = declarations(p);
  set[str] types = collectTypes(decls);
  map[str, str] symbols = collectSymbols(decls);
  list[str] errors = [];

  errors += checkTypesExist(decls, types);
  errors += checkValues(decls);
  errors += checkDataStructures(decls, symbols);
  errors += checkExpressions(decls, types, symbols);

  return errors;
}

list[Declaration] declarations(program(\module(str _, list[Import] _, list[Declaration] decls))) = decls;
str moduleName(program(\module(str name, list[Import] _, list[Declaration] _))) = name;

set[str] collectTypes(list[Declaration] decls) {
  set[str] result = {"Int", "Bool", "Char", "String", "Real"};
  for (Declaration d <- decls) {
    switch (d) {
      case spaceDecl(noParent(str name)): result += name;
      case spaceDecl(withParent(str name, str _)): result += name;
      default: ;
    }
  }
  return result;
}

map[str, str] collectSymbols(list[Declaration] decls) {
  map[str, str] result = ();
  for (Declaration d <- decls) {
    switch (d) {
      case valueDecl(valueDecl(str name, Type typ, Literal _)): result[name] = typeName(typ);
      case operatorDecl(OperatorDecl op): result[operatorName(op)] = operatorResultType(op);
      case varDecl(varDecl(Binder head, list[BinderTail] tail)): {
        if (binder(str name, Type typ) := head) {
          result[name] = typeName(typ);
        }
        for (BinderTail bt <- tail) {
          if (binderTail(binder(str name, Type typ)) := bt) {
            result[name] = typeName(typ);
          }
        }
      }
      default: ;
    }
  }
  return result;
}

list[str] checkTypesExist(list[Declaration] decls, set[str] types) {
  list[str] errors = [];
  for (Declaration d <- decls) {
    for (str tp <- typesUsedBy(d)) {
      if (tp notin types) {
        errors += "Type `<tp>` is used but not defined.";
      }
    }
  }
  return errors;
}

list[str] checkValues(list[Declaration] decls) {
  list[str] errors = [];
  for (valueDecl(valueDecl(str name, Type typ, Literal lit)) <- decls) {
    str expected = typeName(typ);
    str actual = literalType(lit);
    if (actual != "" && expected != actual) {
      errors += "Value `<name>` is declared as `<expected>` but has literal type `<actual>`.";
    }
  }
  return errors;
}

list[str] checkDataStructures(list[Declaration] decls, map[str, str] symbols) {
  list[str] errors = [];
  for (dataDecl(dataDecl(str name, Type typ, DataValue val)) <- decls) {
    str expected = typeName(typ);
    for (DataElement element <- dataElements(val)) {
      str actual = dataElementType(element, symbols);
      if (actual == "") {
        errors += "Data structure `<name>` contains an element that is not defined.";
      } else if (actual != expected) {
        errors += "Data structure `<name>` expects `<expected>` elements but found `<actual>`.";
      }
    }
  }
  return errors;
}

list[str] checkExpressions(list[Declaration] decls, set[str] types, map[str, str] symbols) {
  list[str] errors = [];
  for (expressionDecl(exprDecl(Formula body)) <- decls) {
    errors += checkFormula(body, types, symbols);
  }
  return errors;
}

list[str] checkFormula(conj(Formula lhs, Formula rhs), set[str] types, map[str, str] symbols)
  = checkFormula(lhs, types, symbols) + checkFormula(rhs, types, symbols);
list[str] checkFormula(disj(Formula lhs, Formula rhs), set[str] types, map[str, str] symbols)
  = checkFormula(lhs, types, symbols) + checkFormula(rhs, types, symbols);
list[str] checkFormula(impl(Formula lhs, Formula rhs), set[str] types, map[str, str] symbols)
  = checkFormula(lhs, types, symbols) + checkFormula(rhs, types, symbols);
list[str] checkFormula(bicond(Formula lhs, Formula rhs), set[str] types, map[str, str] symbols)
  = checkFormula(lhs, types, symbols) + checkFormula(rhs, types, symbols);
list[str] checkFormula(neg(Formula f), set[str] types, map[str, str] symbols)
  = checkFormula(f, types, symbols);
list[str] checkFormula(paren(Formula f), set[str] types, map[str, str] symbols)
  = checkFormula(f, types, symbols);
list[str] checkFormula(quant(forallQ(str _, str space, Formula body)), set[str] types, map[str, str] symbols)
  = (space in types ? [] : ["Quantifier uses undefined space `<space>`."]) + checkFormula(body, types, symbols);
list[str] checkFormula(quant(existsQ(str _, str space, Formula body)), set[str] types, map[str, str] symbols)
  = (space in types ? [] : ["Quantifier uses undefined space `<space>`."]) + checkFormula(body, types, symbols);
list[str] checkFormula(\rel(relOp(ArithExpr lhs, RelOp _, ArithExpr rhs)), set[str] types, map[str, str] symbols)
  = checkArith(lhs, symbols) + checkArith(rhs, symbols);
list[str] checkFormula(\rel(plain(ArithExpr e)), set[str] _, map[str, str] symbols)
  = checkArith(e, symbols);

list[str] checkArith(lit(Literal _), map[str, str] _) = [];
list[str] checkArith(paren(ArithExpr e), map[str, str] symbols) = checkArith(e, symbols);
list[str] checkArith(uNeg(ArithExpr e), map[str, str] symbols) = checkArith(e, symbols);
list[str] checkArith(add(ArithExpr lhs, ArithExpr rhs), map[str, str] symbols) = checkArith(lhs, symbols) + checkArith(rhs, symbols);
list[str] checkArith(sub(ArithExpr lhs, ArithExpr rhs), map[str, str] symbols) = checkArith(lhs, symbols) + checkArith(rhs, symbols);
list[str] checkArith(mul(ArithExpr lhs, ArithExpr rhs), map[str, str] symbols) = checkArith(lhs, symbols) + checkArith(rhs, symbols);
list[str] checkArith(divi(ArithExpr lhs, ArithExpr rhs), map[str, str] symbols) = checkArith(lhs, symbols) + checkArith(rhs, symbols);
list[str] checkArith(modu(ArithExpr lhs, ArithExpr rhs), map[str, str] symbols) = checkArith(lhs, symbols) + checkArith(rhs, symbols);
list[str] checkArith(pow(ArithExpr lhs, ArithExpr rhs), map[str, str] symbols) = checkArith(lhs, symbols) + checkArith(rhs, symbols);
list[str] checkArith(term(Term t), map[str, str] symbols) = checkTerm(t, symbols);

list[str] checkTerm(term(list[TermAtom] atoms), map[str, str] symbols) {
  list[str] errors = [];
  for (TermAtom atom <- atoms) {
    switch (atom) {
      case idAtom(str name): {
        if (name notin symbols) {
          errors += "Term uses undefined symbol `<name>`.";
        }
      }
      case parenAtom(Term inner): errors += checkTerm(inner, symbols);
    }
  }
  return errors;
}

list[str] typesUsedBy(spaceDecl(withParent(str _, str parent))) = [parent];
list[str] typesUsedBy(operatorDecl(noAttrs(str _, Type head, list[SigTail] tail)))
  = [typeName(head)] + [typeName(next) | sigTail(Type next) <- tail];
list[str] typesUsedBy(operatorDecl(withAttrs(str _, Type head, list[SigTail] tail, Attributes _)))
  = [typeName(head)] + [typeName(next) | sigTail(Type next) <- tail];
list[str] typesUsedBy(valueDecl(valueDecl(str _, Type typ, Literal _))) = [typeName(typ)];
list[str] typesUsedBy(dataDecl(dataDecl(str _, Type typ, DataValue _))) = [typeName(typ)];
list[str] typesUsedBy(varDecl(varDecl(Binder head, list[BinderTail] tail))) {
  list[str] result = [];
  if (binder(str _, Type typ) := head) {
    result += typeName(typ);
  }
  for (binderTail(binder(str _, Type typ)) <- tail) {
    result += typeName(typ);
  }
  return result;
}
default list[str] typesUsedBy(Declaration _) = [];

list[DataElement] dataElements(setValue(DataElement head, list[DataElementTail] tail)) {
  list[DataElement] result = [head];
  for (dataElementTail(DataElement next) <- tail) {
    result += next;
  }
  return result;
}

list[DataElement] dataElements(listValue(DataElement head, list[DataElementTail] tail)) {
  list[DataElement] result = [head];
  for (dataElementTail(DataElement next) <- tail) {
    result += next;
  }
  return result;
}

str dataElementType(elementLiteral(Literal lit), map[str, str] _) = literalType(lit);
str dataElementType(elementRef(str name), map[str, str] symbols) = symbols[name] ? "";

str literalType(litTrue()) = "Bool";
str literalType(litFalse()) = "Bool";
str literalType(litEmpty()) = "";
str literalType(litEmptyAscii()) = "";
str literalType(litInt(int _)) = "Int";
str literalType(litFloat(real _)) = "Real";
str literalType(litChar(str _)) = "Char";
str literalType(litString(str _)) = "String";

str operatorName(noAttrs(str name, Type _, list[SigTail] _)) = name;
str operatorName(withAttrs(str name, Type _, list[SigTail] _, Attributes _)) = name;

str operatorResultType(noAttrs(str _, Type head, list[SigTail] tail)) = resultType(head, tail);
str operatorResultType(withAttrs(str _, Type head, list[SigTail] tail, Attributes _)) = resultType(head, tail);

str resultType(Type head, []) = typeName(head);
str resultType(Type _, list[SigTail] tail) {
  str result = "";
  for (sigTail(Type next) <- tail) {
    result = typeName(next);
  }
  return result;
}

str typeName(tp(userType(str name))) = name;
str typeName(tp(intType())) = "Int";
str typeName(tp(boolType())) = "Bool";
str typeName(tp(charType())) = "Char";
str typeName(tp(stringType())) = "String";
str typeName(tp(realType())) = "Real";
