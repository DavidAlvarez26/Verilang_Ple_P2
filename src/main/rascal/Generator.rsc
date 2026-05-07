module Generator

import IO;
import List;
import AST;
import Implode;
import Checker;

public void runExample() {
  run(|project://verilang/instance/example.vl|);
}

public void main(list[str] args) {
  loc input = size(args) > 0 ? |file:///<args[0]>| : |project://verilang/instance/example.vl|;
  run(input);
}

public void run(loc input) {
  Program program = load(input);
  println(renderProgram(program));

  errors = check(program);
  if (isEmpty(errors)) {
    println("VeriLang program accepted.");
  } else {
    println("VeriLang program rejected:");
    for (err <- errors) {
      println("- <err>");
    }
  }
}
