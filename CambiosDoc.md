# Cambios de la gramática del Proyecto 1 al Proyecto 2

David Felipe Alvarez Rodriguez
202410841

## Descripción general

Para hacer el proyecto 2 reutilicé la gramática del proyecto 1 mio, pero antes corregí varios problemas que hacían que el lenguaje no funcionara bien en Rascal.

## Problemas que venían del proyecto 1

Los errores principales eran estos:

1. No había una regla `layout`.
2. Faltaban algunas restricciones para evitar ambigüedades en tokens.
3. La precedencia de operadores estaba definida con reglas auxiliares en vez de usar prioridades de Rascal.
4. Los identificadores no excluían bien todas las palabras reservadas.
5. Faltaban etiquetas necesarias para trabajar mejor con el AST.

## Cambios realizados

### 1. Se agregó `layout`

Se agregó una regla `layout` para que Rascal pudiera ignorar espacios, saltos de línea y comentarios.

También se agregaron comentarios de una línea y de bloque:

- `// comentario`
- `/* comentario */`

## 2. Se ajustaron reglas léxicas

Se corrigieron reglas como enteros, flotantes y operadores relacionales para evitar conflictos al leer el texto.

Por ejemplo:

- distinguir bien entre enteros y flotantes,
- evitar problemas entre `<`, `<=`, `<>`,
- evitar conflictos entre `=`, `=>`, `->`.

## 3. Se corrigió la precedencia de operadores

En el proyecto 1 la precedencia lógica y aritmética estaba separada en varias reglas auxiliares.
En el proyecto 2 eso se reorganizó usando prioridades de Rascal, que es la forma correcta.

Con eso quedaron mejor definidas expresiones como:

- `and`
- `or`
- `neg`
- `=>`
- `≡`
- `+`, `-`, `*`, `/`, `%`, `**`

## 4. Se organizaron mejor las palabras reservadas

Se puso una lista de keywords para que no se puedan usar como identificadores.

Por ejemplo, palabras como:

- `defmodule`
- `defspace`
- `defoperator`
- `defexpression`
- `forall`
- `exists`
- `and`
- `or`
- `neg`

ya no pueden confundirse con nombres definidos por el usuario.

## 5. Se añadieron etiquetas para el AST

Se agregaron labels en varias producciones para que la gramática quedara más fácil de usar al momento de construir el árbol abstracto.

Esto ayudó a conectar mejor:

- la sintaxis concreta,
- el parser,
- y el AST.

## 6. Se hicieron pequeños ajustes para que Rascal lo aceptara mejor

Al pasar del proyecto 1 al proyecto 2 también hice unos cambios pequeños de estructura para que la gramática cargara bien en Rascal y no diera errores o ambigüedades innecesarias.

Por ejemplo:

- se reorganizaron algunas listas,
- se simplificaron partes de firmas y variables,


## Nota final

No usé la solución de otro grupo.
Los cambios se hicieron sobre mi propia entrega del proyecto 1, corrigiendo los errores para que el proyecto 2 funcionara bien en Rascal.
