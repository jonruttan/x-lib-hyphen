; # x-lib-hyphen -- Liang's hyphenation for x-lang
;
; ## tests/harness.x -- what the spec harness adds to the dialect
;
; @author [Jon Ruttan](jonruttan@gmail.com)
; @copyright 2026 Jon Ruttan
; @license MIT No Attribution (MIT-0)
;
; The bundle kit's generator writes tests/lib/harness.gen.x: the dialect
; bundle.xon declares, the bundle's lib/ on the import path, then this file.
(import hyphen/liang hyphen-edge hyphen-make hyphen-pattern! hyphen-exception! hyphen-word
        hyphen-patterns-text! hyphen-exceptions-text! hyphen-word-text hyphen-show-text)
(import x/codec/bytes)
(import x/sys/file)
(import x/core/doors int+ int- str-byte-len)

; What is in the braces after \NAME in FILE, a region.
(def spec-braced
  (fn (_ file name)
    ((fn (_ from)
       ((fn (_ after) (Bytes sub after 0 (Bytes find after "}")))
        (Bytes sub file from (int- (Bytes length file) from))))
     (int+ (Bytes find file (Str8 append "\\" name "{")) (int+ 2 (str-byte-len name))))))

; A table with the patterns and exceptions of plain TeX's hyphen.tex.
(def spec-plain
  (fn (_)
    (def h (hyphen-make))
    (def file (Bytes of-file "resources/hyphen.tex"))
    (hyphen-patterns-text! h (spec-braced file "patterns"))
    (hyphen-exceptions-text! h (spec-braced file "hyphenation"))
    h))

; The lines of the file at PATH that have anything in them.
(def spec-lines
  (fn (_ path)
    ((fn (self l) (match ((null? l) ()) ((str=? (first l) "") (self (rest l))) (#t (pair (first l) (self (rest l))))))
     (Str8 split "\n" (File read-all path)))))
