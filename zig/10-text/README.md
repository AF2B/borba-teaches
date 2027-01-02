<!-- Written by `make build`. Change lesson.txt instead. -->

# Text is a row of bytes

## ▶ [Open the animated lesson](https://af2b.github.io/borba-teaches/#zig-10)

[Em português](https://af2b.github.io/borba-teaches/pt-BR/#zig-10)

There is no special type for text in Zig. There is `[]const u8`, a slice of bytes. They almost always form letters in UTF-8, and that is where the surprise is.

`episode10.zig` is the code of the lesson. `lesson.txt` and `lesson.pt-BR.txt` are the sources of the page, written for the generator of the site.
