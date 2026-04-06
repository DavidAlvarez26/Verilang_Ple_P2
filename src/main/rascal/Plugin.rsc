module Plugin

import ParseTree;
import util::Reflective;
import util::LanguageServer;
import Syntax;

PathConfig pcfg = getProjectPathConfig(|project://verilang|);
Language verilangLang = language(pcfg, "VeriLang", "alu", "Plugin", "contribs");

set[LanguageService] contribs() = {
  parser(start[Program] (str src, loc origin) {
    return parse(#start[Program], src, origin);
  })
};

void main() {
  main([]);
}

void main(list[str] _) {
  registerLanguage(verilangLang);
}
