# The patterns of plain TeX
# @weight 2

`resources/hyphen.tex` is plain TeX's patterns and exceptions for
English, as Knuth published them. `tests/fixtures/hyphens.txt` is how
TeX itself hyphenates each word of `tests/fixtures/words.txt`, read from
its log by `tests/fixtures/mk.sh`, with plain TeX's two letters before a
break and three after.

## words

### every word of the fixture breaks where TeX breaks it

Each word that does not is listed with what the library made of it.

```x
(def h (spec-plain))
(def wrong
  ((fn (self words wants)
     (match ((null? words) ())
            ((str=? (hyphen-show-text h (first words) 2 3) (first wants)) (self (rest words) (rest wants)))
            (#t (pair (list (first wants) (hyphen-show-text h (first words) 2 3)) (self (rest words) (rest wants))))))
   (spec-lines "tests/fixtures/words.txt") (spec-lines "tests/fixtures/hyphens.txt")))
(write (list ((fn (self l k) (if (null? l) k (self (rest l) (+ k 1)))) (spec-lines "tests/fixtures/hyphens.txt") 0) wrong))
```
---
    (46 ())
