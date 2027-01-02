<!-- Written by `make build`. Change lesson.txt instead. -->

# Quem chama decide de onde vem

## ▶ [Abrir a aula animada](https://af2b.github.io/borba-teaches/#zig-18)

Em Zig, nenhuma função pega memória às escondidas. Se ela precisa, pede um `Allocator` a quem chamou. A mesma função pode usar o heap, um array na pilha ou uma arena, sem mudar uma linha.

`episode18.zig` é o código da aula. `lesson.txt` é a fonte da página, escrita para o gerador do site.
