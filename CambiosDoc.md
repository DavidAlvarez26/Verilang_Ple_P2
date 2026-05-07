# Cambios realizados para el Proyecto 3

David Felipe Alvarez Rodriguez
202410841

## Descripcion general

Para el Proyecto 3 se partio de mi implementacion anterior de VeriLang en Rascal. No se uso la solucion de otro grupo. La entrega ahora incluye parser, AST actualizado, generador ejecutable por consola, integracion de TypePal y una revision semantica basica de tipos.

## Cambios principales

1. Se mantuvo y ajusto el parser de VeriLang para trabajar con archivos ".vl".
2. Se agrego "Generator.rsc", que carga un programa VeriLang, lo transforma al AST y muestra en consola si el programa es aceptado o rechazado.
3. Se instalo TypePal agregando la dependencias
4. Se agregaron anotaciones de tipo para valores de programa:
   - "Int"
   - "Bool"
   - "Char"
   - "String"
   - "Real"
5. Se agrego la declaracion "defvalue", por ejemplo:

defvalue answer : Int = 42 end
defvalue enabled : Bool = true end
defvalue initial : Char = 'A' end
defvalue label : String = "alu" end


6. Se agrego la declaracion "defdata", para estructuras de datos tipadas:

defdata naturals : Nat = {zero, n, m} end
defdata flags : Bool = [enabled, true, b] end


7. Se implemento "Checker.rsc" para validar:
   - que los tipos usados existan
   - que los literales de "defvalue" correspondan con su anotacion
   - que los elementos usados en "defdata" existan
   - que los elementos de una estructura tengan el tipo declarado
   - que los cuantificadores usen espacios definidos
   - que los terminos referencien simbolos definidos

8. Se agrego "instance/example.vl" como programa de prueba para el Proyecto 3.

## Notas tecnicas

El plugin IDE original ("Plugin.rsc") queda en el proyecto, pero fue excluido de la compilacion Maven porque las APIs "util::LanguageServer" y "util::Reflective" usadas por esa version no estan disponibles en el compilador Rascal que resuelve Maven. La funcionalidad pedida para el Proyecto 3 se concentra en parser, AST, TypePal/checker y generador.

## Verificacion

Se ejecuto:

import Generator;
runExample();

sobre:
instance/example.vl


Salida principal:


"module ArithmeticALU: 30 declarations VeriLang program accepted."

