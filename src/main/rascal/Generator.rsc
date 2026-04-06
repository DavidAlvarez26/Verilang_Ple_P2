module Generator

import IO;
import AST;
import Implode;

public void main() {
  main([]);
}

public void main(list[str] _) {
  Program program = load(|project://verilang/instance/example.alu|);
  println(program);
}
