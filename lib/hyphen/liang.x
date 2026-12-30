; # x-lib-hyphen -- Liang's hyphenation for x-lang
;
; ## lib/hyphen/liang.x -- where a word may break
;
; @author [Jon Ruttan](jonruttan@gmail.com)
; @copyright 2026 Jon Ruttan
; @license MIT No Attribution (MIT-0)
;
; Franklin Liang's method, the one TeX uses (Word Hy-phen-a-tion by
; Com-put-er, 1983; The TeXbook, appendix H).  A pattern is letters with a
; digit between each two and at each end, as in "hy3ph" or ".in1"; a digit
; left out is 0, and "." is the edge of a word.  A word is searched for
; every pattern that is anywhere in it.  Each place between two letters
; takes the largest digit any pattern puts there, and the word may break
; where that digit is odd.  An exception is a word with its breaks given,
; and a word that is one is not searched.
;
; A word here is a list of whole numbers, one for each letter, and what a
; number stands for is the caller's: TeX gives its \lccode values.  The
; edge of a word is 0, so no letter is 0.  A place is counted in letters
; before it: 2 is between the second letter and the third.
;
; The functions that end in "-text" read words as bytes, for patterns and
; words in ASCII: A to Z are folded to a to z, and every other byte is
; itself.
(module hyphen/liang)

(import x/type/dict)
(import x/core/doors int+ int- int% int< int= char->int str-byte-ref str-byte-len str-byte-sub)

; The edge of a word in a pattern.
(def hyphen-edge 0)

; A table is (PATTERNS . EXCEPTIONS), each a tree of letters: a node is
; (NEXT . OWN), NEXT a dictionary from a letter to the node after it and
; OWN one that keeps, at 0, what the letters to here are given.
(def %node (fn (_) (pair (Dict make) (Dict make))))
(def %own (fn (_ node) ((rest node) get 0)))
(def %own! (fn (_ node x) ((rest node) set! 0 x)))

; A table with no patterns and no exceptions.
(def hyphen-make (fn (_) (pair (%node) (%node))))

; The node for CODES below ROOT, made when it is not there.
(def %node!
  (fn (_ root codes)
    ((fn (self node l)
       (if (null? l) node
           ((fn (_ next)
              (if (null? next) ((fn (_ made) ((first node) set! (first l) made) (self made (rest l))) (%node))
                  (self next (rest l))))
            ((first node) get (first l)))))
     root codes)))

; The node for CODES below ROOT, or nil.
(def %find
  (fn (_ root codes)
    ((fn (self node l)
       (match ((null? node) ()) ((null? l) node) (#t (self ((first node) get (first l)) (rest l)))))
     root codes)))

; The table H has the pattern whose letters are CODES, the edge of a word
; among them as hyphen-edge, and whose digits are DIGITS, one more of them
; than of letters.  #t when the pattern is new, #f when the table had one
; with these letters, which this one replaces.
(def hyphen-pattern!
  (fn (_ h codes digits)
    ((fn (_ node) ((fn (_ new?) (%own! node digits) new?) (null? (%own node)))) (%node! (first h) codes))))

; The table H has the word CODES as an exception that may break at
; PLACES, in rising order, and nowhere else.
(def hyphen-exception! (fn (_ h codes places) (%own! (%node! (rest h) codes) (list places))))

; Where the patterns below ROOT let the word CODES break, in rising order.
(def %places
  (fn (_ root codes)
    ; The largest digit at each place.
    (def most (Dict make))
    (def note!
      (fn (self digits place)
        (unless (null? digits)
          (do (when (int< 0 place)
                ((fn (_ had) (when (if (null? had) #t (int< had (first digits))) (most set! place (first digits))))
                 (most get place)))
              (self (rest digits) (int+ place 1))))))
    ; Every pattern that begins at each letter of the word, an edge at
    ; both its ends.
    (def count
      ((fn (self word from)
         (if (null? word) (int- from 2)
             (do ((fn (walk node l)
                    (unless (null? node)
                      (do ((fn (_ digits) (unless (null? digits) (note! digits (int- from 1)))) (%own node))
                          (unless (null? l) (walk ((first node) get (first l)) (rest l))))))
                  ((first root) get (first word)) (rest word))
                 (self (rest word) (int+ from 1)))))
       (pair hyphen-edge (List append codes (list hyphen-edge))) 0))
    ((fn (self place found)
       (if (int< place 1) found
           (self (int- place 1)
                 ((fn (_ digit) (if (if (null? digit) #f (int= 1 (int% digit 2))) (pair place found) found))
                  (most get place)))))
     (int- count 1) ())))

; Where the word CODES may break by the table H: a list of places, in
; rising order, each with at least LEFT letters before it and RIGHT after.
(def hyphen-word
  (fn (_ h codes left right)
    (def count ((fn (self l k) (if (null? l) k (self (rest l) (int+ k 1)))) codes 0))
    ((fn (self places)
       (match ((null? places) ())
              ((if (int< (first places) left) #t (int< (int- count right) (first places))) (self (rest places)))
              (#t (pair (first places) (self (rest places))))))
     ((fn (_ exception) (if (if (null? exception) #t (null? (%own exception))) (%places (first h) codes) (first (%own exception))))
      (%find (rest h) codes)))))

; --- words as bytes ----------------------------------------------------------

; TEXT as a region (BUFFER START LENGTH): a string is all of itself.
(def %region (fn (_ text) (if (str? text) (list text 0 (str-byte-len text)) text)))

(def %fold (fn (_ c) (if (if (int< 64 c) (int< c 91) #f) (int+ c 32) c)))

; Each word of TEXT, the bytes between white space, is given to WORD! as
; a list of its bytes.  % begins a comment that runs to the end of its
; line, as in the files patterns are published in.
(def %each-word
  (fn (_ text word!)
    ((fn (_ buffer start end)
       ((fn (self i word comment?)
          (def flush! (fn (_) (unless (null? word) (word! (List reverse word)))))
          (if (int< i end)
              ((fn (_ c)
                 (match (comment? (self (int+ i 1) () (not (int= c 10))))
                        ((int= c 37) (do (flush!) (self (int+ i 1) () #t)))
                        ((int< c 33) (do (flush!) (self (int+ i 1) () #f)))
                        (#t (self (int+ i 1) (pair c word) #f))))
               (char->int (str-byte-ref buffer i)))
              (flush!)))
        start () #f))
     (first (%region text)) (first (rest (%region text)))
     (int+ (first (rest (%region text))) (first (rest (rest (%region text))))))))

; The table H has the patterns written in TEXT, a string or a region
; (BUFFER START LENGTH), with white space between them: letters, digits,
; and "." for the edge of a word.
(def hyphen-patterns-text!
  (fn (_ h text)
    (%each-word text
      (fn (_ bytes)
        ((fn (self l codes digits digit)
           (match ((null? l) (hyphen-pattern! h (List reverse codes) (List reverse (pair digit digits))))
                  ((if (int< 47 (first l)) (int< (first l) 58) #f) (self (rest l) codes digits (int- (first l) 48)))
                  (#t (self (rest l) (pair (if (int= (first l) 46) hyphen-edge (%fold (first l))) codes)
                            (pair digit digits) 0))))
         bytes () () 0)))))

; The letters of a word written with "-" at its breaks, and the breaks:
; (CODES . PLACES).
(def %hyphenated
  (fn (_ bytes)
    ((fn (self l codes places count)
       (match ((null? l) (pair (List reverse codes) (List reverse places)))
              ((int= (first l) 45) (self (rest l) codes (pair count places) count))
              (#t (self (rest l) (pair (%fold (first l)) codes) places (int+ count 1)))))
     bytes () () 0)))

; The table H has the exceptions written in TEXT, words with "-" at each
; place they may break and white space between them.
(def hyphen-exceptions-text!
  (fn (_ h text)
    (%each-word text
      (fn (_ bytes) ((fn (_ word) (hyphen-exception! h (first word) (rest word))) (%hyphenated bytes))))))

; The bytes of the string WORD, folded.
(def %codes
  (fn (_ word)
    ((fn (self i l) (if (int< i 0) l (self (int- i 1) (pair (%fold (char->int (str-byte-ref word i))) l))))
     (int- (str-byte-len word) 1) ())))

; Where the string WORD may break, as hyphen-word answers.
(def hyphen-word-text (fn (_ h word left right) (hyphen-word h (%codes word) left right)))

; The string WORD with "-" at each place it may break.
(def hyphen-show-text
  (fn (_ h word left right)
    ((fn (self places from parts)
       (if (null? places) (Str8 join "-" (List reverse (pair (str-byte-sub word from (int- (str-byte-len word) from)) parts)))
           (self (rest places) (first places) (pair (str-byte-sub word from (int- (first places) from)) parts))))
     (hyphen-word-text h word left right) 0 ())))

(provide hyphen/liang hyphen-edge hyphen-make hyphen-pattern! hyphen-exception! hyphen-word
         hyphen-patterns-text! hyphen-exceptions-text! hyphen-word-text hyphen-show-text)
