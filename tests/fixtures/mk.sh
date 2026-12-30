#!/bin/sh
# tests/fixtures/mk.sh -- how Knuth's TeX hyphenates the fixture's words
#
# Usage: sh tests/fixtures/mk.sh
#
# Gives each word of words.txt to plain TeX's \showhyphens and keeps what
# TeX's log shows for it, a line a word, in hyphens.txt: what the suite
# holds the library to.  TeX reads its own plain.tex and hyphen.tex, the
# patterns that are in resources/hyphen.tex here, and breaks a word no
# nearer its ends than plain's \lefthyphenmin and \righthyphenmin, 2 and
# 3.  It needs a TeX installation and is run by hand; the suite needs
# none.
set -e

here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

{
	echo '\input plain'
	while read -r word; do
		echo "\\showhyphens{$word}"
	done < "$here/words.txt"
	echo '\end'
} > "$work/words.tex"
(cd "$work" && tex -ini -interaction=batchmode words.tex >/dev/null) || true
sed -n 's/^\[\] \\tenrm //p' "$work/words.log" > "$here/hyphens.txt"
wc -l < "$here/hyphens.txt"
