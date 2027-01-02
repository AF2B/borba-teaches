<!-- Written by `make build`. Change lesson.txt instead. -->

# Texto é uma fila de bytes

## ▶ [Abrir a aula animada](https://af2b.github.io/borba-teaches/#zig-10)

Não existe um tipo especial para texto em Zig. Existe `[]const u8`, uma slice de bytes. Quase sempre eles formam letras em UTF-8, e é aí que mora a surpresa.

`episode10.zig` é o código da aula. `lesson.txt` é a fonte da página, escrita para o gerador do site.
