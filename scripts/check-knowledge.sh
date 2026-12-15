#!/usr/bin/env bash
# Check knowledge/ cards: required frontmatter, id matches file name,
# allowed values, and INDEX.md lists exactly the cards that exist.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
K="$ROOT/knowledge"
fail=0
err() { echo "knowledge: $*" >&2; fail=1; }

field() { awk -v f="$2" 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 { if (index($0, f": ")==1) { print substr($0, length(f)+3); exit } }' "$1"; }

cards=()
while IFS= read -r -d '' card; do
  rel="${card#"$K"/}"
  cards+=("$rel")
  dom="${rel%%/*}"
  name="$(basename "$card" .md)"
  [ "$(head -1 "$card")" = "---" ] || { err "$rel: no frontmatter"; continue; }
  for f in id type domain title source source_url read_on status; do
    [ -n "$(field "$card" "$f")" ] || err "$rel: missing $f"
  done
  [ "$(field "$card" id)" = "$name" ] || err "$rel: id does not match file name"
  [ "$(field "$card" domain)" = "$dom" ] || err "$rel: domain does not match folder"
  case "$(field "$card" status)" in draft|checked|approved|superseded) ;; *) err "$rel: bad status" ;; esac
  case "$(field "$card" type)" in
    rule) [ -n "$(field "$card" valid_from)" ] || err "$rel: rule needs valid_from" ;;
    practice)
      case "$(field "$card" grade)" in A|B|C|D) ;; *) err "$rel: practice needs grade A-D" ;; esac
      case "$(field "$card" track)" in meta|future) ;; *) err "$rel: practice needs track meta or future" ;; esac
      [ -n "$(field "$card" signals)" ] || err "$rel: practice needs signals" ;;
    *) err "$rel: type must be rule or practice" ;;
  esac
  grep -qF "($rel)" "$K/INDEX.md" || err "$rel: not listed in INDEX.md"
done < <(find "$K" -mindepth 2 -name '*.md' -not -path "$K/_template/*" -print0 | sort -z)

while IFS= read -r link; do
  [ -f "$K/$link" ] || err "INDEX.md links to missing card $link"
done < <(grep -oE '\]\([^)]+\.md\)' "$K/INDEX.md" | sed -E 's/^\]\((.*)\)$/\1/')

words="$(wc -w < "$K/INDEX.md")"
[ "$words" -le 11000 ] || err "INDEX.md is $words words; keep it under about 15,000 tokens"

[ "$fail" -eq 0 ] && echo "knowledge: ${#cards[@]} cards OK"
exit "$fail"
