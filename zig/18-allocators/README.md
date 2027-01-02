<!-- Written by `make build`. Change lesson.txt instead. -->

# The caller decides where it comes from

## ▶ [Open the animated lesson](https://af2b.github.io/borba-teaches/#zig-18)

[Em português](https://af2b.github.io/borba-teaches/pt-BR/#zig-18)

In Zig, no function takes memory in secret. If it needs some, it asks the caller for an `Allocator`. The same function can use the heap, an array on the stack or an arena, without changing one line.

`episode18.zig` is the code of the lesson. `lesson.txt` and `lesson.pt-BR.txt` are the sources of the page, written for the generator of the site.
