# x-lib-hyphen

Hyphenation for [x-lang](https://github.com/jonruttan/x-lang) by Franklin
Liang's method, the one TeX uses: patterns and exceptions in, the places
a word may break out.

x-lib-hyphen holds the bundle `hyphen`. It is a library: it has modules
and no entry, so there is nothing to start with `x -l`. A program imports
what it uses.

## The method

A pattern is letters with a digit between each two and at each end, as in
`hy3ph` or `.in1`. A digit left out is 0, and `.` is the edge of a word.
A word is searched for every pattern that is anywhere in it. Each place
between two letters takes the largest digit any pattern puts there, and
the word may break where that digit is odd. An exception is a word with
its breaks given, and a word that is one is not searched.

## `hyphen/liang`

```x
(import hyphen/liang hyphen-make hyphen-patterns-text! hyphen-show-text)

(def h (hyphen-make))
(hyphen-patterns-text! h "hy3ph he2n hena4 hen5at 1na n2at 1tio 2io o2n")
(hyphen-show-text h "hyphenation" 2 3)   ; "hy-phen-ation"
```

A word is a list of whole numbers, one for each letter, and what a number
stands for is the caller's. The edge of a word is `hyphen-edge`, 0, so no
letter is 0. A place is counted in letters before it: 2 is between the
second letter and the third.

| Function | What it does |
|---|---|
| `(hyphen-make)` | A table with no patterns and no exceptions |
| `(hyphen-pattern! H CODES DIGITS)` | Adds a pattern: its letters, and one more digit than letters. `#t` when it is new |
| `(hyphen-exception! H CODES PLACES)` | Adds a word that breaks at PLACES and nowhere else |
| `(hyphen-word H CODES LEFT RIGHT)` | The places the word may break, each with at least LEFT letters before it and RIGHT after |

The functions that end in `-text` read words as bytes, for patterns and
words in ASCII. A to Z are folded to a to z, and every other byte is
itself.

| Function | What it does |
|---|---|
| `(hyphen-patterns-text! H TEXT)` | Adds the patterns written in TEXT, white space between them. `%` begins a comment that runs to the end of its line |
| `(hyphen-exceptions-text! H TEXT)` | Adds the words written in TEXT, `-` at each place one may break |
| `(hyphen-word-text H WORD LEFT RIGHT)` | The places the string WORD may break |
| `(hyphen-show-text H WORD LEFT RIGHT)` | WORD with `-` at each place it may break |

TEXT is a string, or a region `(BUFFER START LENGTH)` as `x/codec/bytes`
makes one.

## Patterns

The library has no patterns of its own. `resources/hyphen.tex` is plain
TeX's patterns and exceptions for English, by Donald E. Knuth, unchanged
as its first lines require; the suite reads it, and so can a program.

## Tests

    make check

`tests/fixtures/hyphens.txt` is how TeX itself hyphenates each word of
`tests/fixtures/words.txt`. `tests/fixtures/mk.sh` remakes it; that needs
a TeX installation and is run by hand, and the suite needs none.

## Licence

MIT No Attribution. See `LICENSE`. The file under `resources/` is its
author's.
