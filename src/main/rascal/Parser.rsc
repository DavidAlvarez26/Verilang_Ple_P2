module Parser

import ParseTree;
import Syntax;

public start[Program] parseProgram(str src, loc origin)
  = parse(#start[Program], src, origin);

public start[Program] parseProgram(loc origin)
  = parse(#start[Program], origin);

public start[Program] parseFile(loc file)
  = parseProgram(file);

public start[Program] parseString(str src, loc origin)
  = parseProgram(src, origin);
