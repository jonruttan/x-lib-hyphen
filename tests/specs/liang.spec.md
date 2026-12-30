# Patterns and exceptions
# @weight 1

A pattern puts a digit at each place between its letters and at its
ends. A word takes, at each place, the largest digit of every pattern
found in it, and may break where that is odd.

## patterns

### the patterns of Liang's own example find hy-phen-ation

The nine patterns that are in "hyphenation" put 3 after "hy" and 5 after
"hyphen", and an even digit or none everywhere else.

```x
(def h (hyphen-make))
(hyphen-patterns-text! h "hy3ph he2n hena4 hen5at 1na n2at 1tio 2io o2n")
(write (list (hyphen-show-text h "hyphenation" 1 1) (hyphen-word-text h "hyphenation" 1 1)))
```
---
    ("hy-phen-ation" (2 6))

### a break keeps its distance from the ends of the word

```x
(def h (hyphen-make))
(hyphen-patterns-text! h "hy3ph he2n hena4 hen5at 1na n2at 1tio 2io o2n")
(write (list (hyphen-show-text h "hyphenation" 3 1) (hyphen-show-text h "hyphenation" 1 6)
             (hyphen-show-text h "hyphenation" 3 6)))
```
---
    ("hyphen-ation" "hy-phenation" "hyphenation")

### a full stop in a pattern is the edge of the word

".in1" is "in" at the start of a word and nowhere else, and a word does
not break after its last letter.

```x
(def h (hyphen-make))
(hyphen-patterns-text! h ".in1")
(write (list (hyphen-show-text h "inn" 1 1) (hyphen-show-text h "pinn" 1 1) (hyphen-show-text h "in" 1 1)))
```
---
    ("in-n" "pinn" "in")

### capitals are folded, and a comment runs to the end of its line

```x
(def h (hyphen-make))
(hyphen-patterns-text! h "A1B % c1d\n e1f")
(write (list (hyphen-show-text h "aB" 1 1) (hyphen-show-text h "cd" 1 1) (hyphen-show-text h "ef" 1 1)))
```
---
    ("a-B" "cd" "e-f")

### a pattern given twice is told from one that is new

```x
(def h (hyphen-make))
(write (list (hyphen-pattern! h (list 1 2) (list 0 1 0)) (hyphen-pattern! h (list 1 2) (list 0 0 0))
             (hyphen-pattern! h (list 2 1) (list 0 1 0))))
```
---
    (#t #f #t)

### a word is a list of numbers, whatever they stand for

The pattern is letter 7 then letter 9 with a 1 between them, and the edge
of a word then letter 9 with a 1 after it.

```x
(def h (hyphen-make))
(hyphen-pattern! h (list 7 9) (list 0 1 0))
(hyphen-pattern! h (list hyphen-edge 9) (list 0 0 1))
(write (list (hyphen-word h (list 7 9 7 9) 1 1) (hyphen-word h (list 9 7 9 9) 1 1) (hyphen-word h (list 5 5) 1 1)))
```
---
    ((1 3) (1 2) ())

## exceptions

### a word that is an exception breaks where it says, and the patterns are not asked

```x
(def h (hyphen-make))
(hyphen-patterns-text! h "hy3ph he2n hena4 hen5at 1na n2at 1tio 2io o2n")
(hyphen-exceptions-text! h "hyphen-a-tion Phen")
(write (list (hyphen-show-text h "hyphenation" 1 1) (hyphen-show-text h "hyphenation" 1 5)
             (hyphen-show-text h "phen" 1 1) (hyphen-show-text h "hyphenations" 1 1)))
```
---
    ("hyphen-a-tion" "hyphen-ation" "phen" "hy-phen-ations")
