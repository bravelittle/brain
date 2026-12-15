# Knowledge

What the brain knows about the world outside code: laws, rules and graded best practices, written as short cards. The reader agents write cards from official sources, a checker model compares each card with its source, and a person approves it through a pull request. The assistant reads `INDEX.md` first, opens a card when it needs the rule, and reads the source article only when the card is not enough.

Procedures (how to get a drone permit, how to file a VAT return) are not cards. They are skills in `skills/`, and they link to the cards they rely on.

## Layout

| Path | What goes there |
| --- | --- |
| `INDEX.md` | One line per card, grouped by domain. The assistant reads it at the start of every question, so it stays under about 15,000 tokens. |
| `<domain>/<card-id>.md` | One card per rule or practice. |
| `_template/rule.md`, `_template/practice.md` | Copy one of these to start a card. |

Domains: `drone`, `tax-vat`, `payroll-labour`, `company-law`, `accounting`, `e-documents`, `best-practices`. A new domain needs a heading in `INDEX.md`; its folder is created with its first card.

## Card format

A card is a markdown file with YAML frontmatter and a short body. One card holds one rule: if an article says two separate things, write two cards.

### Frontmatter

| Field | Required | Meaning |
| --- | --- | --- |
| `id` | yes | Same as the file name without `.md`, e.g. `drone-zakon-vazdusni-saobracaj-a142`. Lowercase, digits and hyphens. |
| `type` | yes | `rule` (from a law, regulation or official guidance) or `practice` (a best practice from the reader's graded search). |
| `domain` | yes | The folder the card lives in. |
| `title` | yes | The rule in a few plain words. This is the line that goes in `INDEX.md`. |
| `source` | yes | For a rule: the law or regulation, its official gazette reference and the article, e.g. `Zakon o vazdušnom saobraćaju (Sl. glasnik RS 73/2010 ...), čl. 142`. For a practice: the project, guide or post. |
| `source_url` | yes | Where the reader read it. Official sources first. |
| `read_on` | yes | Date the reader read the source, `YYYY-MM-DD`. |
| `valid_from` | rules | Date the rule applies from. |
| `valid_until` | no | Date the rule stops applying, when known (a law that is replaced on a set date). |
| `status` | yes | `draft` (written by the reader), `checked` (the checker model agrees with the source), `approved` (a person merged it), `superseded` (kept for history; name the new card in `superseded_by`). |
| `checked_by` | no | Model or person that compared the card with its source. |
| `superseded_by` | no | `id` of the card that replaces this one. |
| `related` | no | List of other card ids. |
| `grade` | practices | Acceptance grade, `A` (widely accepted, maintained, working) to `D` (weak or stale signals). |
| `signals` | practices | The evidence behind the grade: GitHub stars, open and merged pull requests, last release, reviews, the author's standing. |
| `track` | practices | `meta` (current best practice) or `future` (a new idea to look at and test). |

### Body

1. **Rule** (or **Practice**): what it says, in plain words, in two to five sentences. Numbers, deadlines and amounts exactly as the source gives them.
2. **Source text**: the exact wording of the article or passage, quoted, in the source language. Rules only.
3. **Applies when**: who and what it covers, and any exceptions.
4. **Notes**: anything the checker or a person flagged. Leave out if empty.

Keep a card under about 300 words. If it needs more, it is probably two cards.

## Rules for writing cards

- Only official sources for rules: the official gazette, the regulator's own site (for drones, the Civil Aviation Directorate at cad.gov.rs), the tax administration. Not commercial law databases whose terms forbid automated reading.
- Never guess a number, date or article. If the source is unclear, leave the card as `draft` and say so in Notes.
- A changed law gets a new card. Mark the old one `superseded` and point it at the new one; do not rewrite history.
- Every card must have a line in `INDEX.md`, and every line in `INDEX.md` must point to a card. `scripts/check-knowledge.sh` checks both, and the frontmatter, in CI.
