# consultologist-package-format

The normative specifications for the Consultologist workflow **package format**,
published as a versioned registry.

A package declares `"specVersion": N`. The engine accepts a fixed set of those
numbers and refuses the rest. This repo is where both facts live: the documents
that define each format, and `spec-versions.json`, the machine-readable set the
engine accepts.

| File | Defines |
| --- | --- |
| `spec-versions.json` | which `specVersion` values the engine accepts, and the document defining each |
| `package-format-v5.md` | derivedFrom fork lineage, data collections, one node kind with forEach, the result contract, per-item provenance |
| `package-format-v6.md` | multiple collections, aggregator nodes, one assembled document |
| `package-format-v7.md` | declared inputs and the result set — multiple deliverables |
| `package-format-v8.md` | typed inputs with values, and deliverables conditional on them |
| `package-format-v9.md` | structured inputs (number, object, array), fans over caller data, the widened condition grammar, several documents per slot, and package metadata — title, description, required tags |
| `package-format-v10.md` | the classifying node and the boundary it decides at, expression conditions (and/or/not, grouping, arithmetic, `node:`), and structure nested to any depth |
| `package-format-v11.md` | package-owned macros with their closed placeholder grammar, the signed deliverable (the block is the profile’s), and the reproducible claim |
| `package-format-v12.md` | the chosen macro (optional + default), the placed macro, the embedded signature token, the conditional macro, the check that gates a deliverable, and the template node — the rendering executor |
| `package-format-v13.md` | declarable content: the transcript slot and the form slot (`expectedContent`) |
| `package-format-v14.md` | the union type — a slot that accepts one of several |
| `package-format-v15.md` | plain-text prompts: the `raw` toggle |
| `package-format-v16.md` | image inputs: the `image` channel |
| `package-format-v17.md` | ambient notes: the `ambient-note` channel |
| `package-format-v18.md` | node condition gates: `when` on a node |
| `package-format-v19.md` | per-fan-item macro placement: `forItem` |
| `package-format-v20.md` | inline macro slots: `slot` and the `[[slot:<id>]]` marker |
| `package-format-v21.md` | schema references: `schemaRefs` |
| `package-format-v22.md` | custom output schemas: `customSchemas` |
| `package-format-v23.md` | node macros — a macro placed on a node |
| `package-format-v24.md` | per-item node macros |
| `package-format-v25.md` | the template is the source of truth: object reads with closed member sets, derived edges, formats, snippets and macros, `deliverables` — a full grammar |
| `package-format-v26.md` | the manifest is a program: flow nodes (`for`, `if`, `case`), gates keyed `if`, a deliverable's `sources[]` and `deliverable.<id>.content`, the prompt by path, the JSON header on texts and folders of one shape, the renderer pipe on the node — a full grammar |
| `package-format-v27.md` | a flow node inside a `for`: an `if` or `case` in a loop's body, decided once per item over the item, the inputs and the loop's earlier body nodes, the loop returning it, one level — a full grammar |
| `package-format-v28.md` | a file name is its id: no `prompt` on a node (each prompt is `prompts/<id>.md`), `macros` and `snippets` as lists of ids, a folder's `index.json` an object `{ label?, items }`, a flow node's display-only `description`; stray files a warning — a full grammar |
| `package-format-v29.md` | a count the run discovers: a `for` over a field path under a node's value its format types as an array, its count settled when that node completes; a folder item's `if` reading a scalar node's value, the item kept and skipped by condition; record storage 10 — a full grammar |
| `package-format-v30.md` | nesting, repeating and computing: a `for`, `while`, `if` or `case` inside a `for` or a `while` to any depth, item paths and one count per loop instance; a `while` bounded by `max` (1–10) with its check, `until` and `checkFirst`, and the pass object; a `for` with `until` (run in order, stop early) and `max`; a `let` computing a typed value with no model call; `labelField` naming items by a field, kept in the record; record storage 11 — a full grammar |
| `package-format-v31.md` | a new package format: a folder of typed files, compiled at publish into one checked document (`resolve.json`) and the toolchain that checked it (`lock.json`), which the engine runs; its schemas, constants and conformance suite under `v31/` — a full grammar |

## Checking a package against it

Prose says what a package must be; `conformance/` lets you find out whether
yours is one.

Each case is self-contained — the manifest, every file the bundle would carry,
and the outcome the engine produces:

```json
{
  "id": "invalid-values-without-enum",
  "specVersion": 8,
  "description": "values declared on an input that is not an enum…",
  "expect": {
    "valid": false,
    "errors": ["Input 'seen_on' is type 'date' and may not declare values."]
  },
  "manifest": { … },
  "files": { "prompts/…": "…" }
}
```

`conformance/index.json` lists them; `conformance/catalog-schemas.json` carries
the output-contract schemas a case may reference, and `conformance/format-catalog.json`
the format catalogue a specVersion 25, 26, 27, 28, 29 or 30 case resolves its node formats against.
Cases about one format sit under `v5`–`v30`; a case about the accepted set
itself sits under `any`. Case ids are unique across the suite.

**The expectations are not written by hand.** Every case is produced by running
the engine's own validator and recording what it said, so a fixture can never
claim an error the engine does not actually produce. The engine replays the
published suite in its own tests, which is what keeps these documents and the
code that enforces them from drifting apart.

Of the 701 cases, 582 are invalid ones. That ratio is deliberate: a rejected
package that names its reason proves more than an accepted one — and the v9,
v10, v11, v12, v25, v26, v27, v28, v29 and v30 releases each added a rejection case for every publish-time
refusal their design records name, refusal by refusal (v25 carries 176; v26 carries 98, and eight below-26 gates sit under v25; v27 carries 12, and the below-27 gate, an `if` inside a `for`, is a v26 case since package-format v2026.10.14; v28 carries 15, and the below-28 gate, `macros` as a list of ids, is a v27 case; v29 carries 12, and the two below-29 gates, a loop over a node's value and a folder item's `if` reading a node, are v28 cases; v30 carries 29, and the ten below-30 gates — a loop inside a loop and each new key — are v29 cases, while the two v26 and v27 cases that pinned the older nesting sentences carry the gate since package-format v2026.11.3). A handful of cases
carry a second error that follows from the first (a node of no known kind
references no prompt; an unnamed check is also an orphan) and say so in
their description — and one version gate, `invalid-result-check-at-v11`,
carries seven sentences at once: the whole check construct on an
11-manifest, every v12 word refused by version. Every other invalid case
carries exactly one.

**Where the schemas stop.** `schemas/package-format-v{N}.schema.json` is the
machine-readable half — what an editor or a linter reads. Run the conformance
suite against them and the boundary is exact: every valid case passes, and the
invalid cases split three ways. One hundred and sixty-four are rejected by their version's
schema. Four hundred and seventeen fail for reasons no schema can see — the condition grammar
lives inside one string, a macro's placeholder grammar lives inside its file,
a fan's target is a cross-reference, a classifier's or a check's
rules are relations between nodes, a kind's required-and-forbidden members
are conditionals, trim and case-insensitive-distinctness
rules are semantic, at 25 a format's rules live in its file and every
template rule reads a template file, at 26 a flow node's body, a gate's
expression, a source's shape and a file's header are relations and file facts, and at 27 a branch
node's one attachment, an inner condition's reach and the loop's read of its inner flow are
relations between nodes, and at 28 whether the file each id implies is there, what a folder's
index says and a description's node are the file set and a relation, and at 29 what a loop's source and a folder item's `if` may reach is a relation to the nodes the manifest declares, and at 30 what an inner loop iterates, what a pass or a `let` may read, a `while`'s required bound and the field an item is named by are relations to the loops that enclose a node and to the formats — and the validation
workflow's `SHAPE_BLIND` list names each one with its reason, so the boundary
is a list somebody chose (`invalid-missing-prompt-file` is the oldest member:
its manifest is byte-identical to a valid one and only its bundle differs).
`invalid-spec-version-unsupported` is about the accepted set, which
`spec-versions.json` owns and no per-version schema covers.

So the schema catches shape. Whether every referenced file exists, whether the
node graph is acyclic and each deliverable reachable, whether a declared schema
welds to a catalog contract, whether the template compiles — none of those are
shape, and the suite is what covers them.

The schemas are generated from the engine's own manifest type and asserted
byte-for-byte there, so the published shape cannot drift from the one the engine
reads. They set `additionalProperties: false`, which is what these documents say
— *"a section the version does not have is never a silently ignored field"* —
and, since the engine was brought into line, what it enforces too: a manifest
carrying a property the format does not have is refused at load, at publish, and
by the offline validator, naming the property.

## specVersion 31

specVersion 31 is written in full, and supported:

- [`package-format-v31.md`](package-format-v31.md), the normative text, chapters 1
  to 12;
- [`v31/bounds.json`](v31/bounds.json), the source and format bounds;
- [`v31/constants.json`](v31/constants.json), the versions, kinds, features,
  producers, limits, media types and Markdown extensions;
- [`v31/profile.json`](v31/profile.json), the closed profile list with its
  preview values;
- [`v31/sentences.json`](v31/sentences.json), every refusal, warning and recorded
  sentence, which chapter 11 prints;
- [`v31/dialect.schema.json`](v31/dialect.schema.json), the meta-schema of the
  formats dialect;
- [`v31/scriban-dialect.md`](v31/scriban-dialect.md), the template dialect,
  `scriban-dialect@1.0.0`;
- [`v31/schemas/`](v31/schemas), one schema per file kind and compiled document;
- [`v31/formats/`](v31/formats), the nine built-in formats;
- [`v31/renderers/`](v31/renderers), the built-in renderers `concept_bullets` and
  `concept_context`;
- [`v31/conformance/`](v31/conformance), the conformance suite: its index, the
  schemas' examples and the families the build areas export (refusal packages,
  goldens and vectors, compiled documents, migration vectors), with its
  [README](v31/conformance/README.md) and open points;
- [`scripts/check-v31.py`](scripts/check-v31.py), the check, and
  [`scripts/render-sentences.py`](scripts/render-sentences.py), which prints
  chapter 11's table from `v31/sentences.json`.

`spec-versions.json` lists 31 under `supported`, names its document under
`documents` and its folder under `directories`; `schemas` stays one manifest
schema per version 5 to 30, since a 31 package has no `manifest.json`, and
`preview` is empty. Nothing the engine reads at 5 to 30 has changed. Run the
check from the repository root:

```
python3 scripts/check-v31.py
```

It prints one line per check group and exits 1, listing every failure, if any
group fails. `.github/workflows/validate.yml` runs it on every pull request and
every push to `main`.

## Reading it from the registry

Every version is published to the public registry and is fetchable with no
credential:

```
https://consultpubcaeast.blob.core.windows.net/package-format/latest.json
https://consultpubcaeast.blob.core.windows.net/package-format/v2026.09.3/spec-versions.json
https://consultpubcaeast.blob.core.windows.net/package-format/v2026.09.3/package-format-v12.md
https://consultpubcaeast.blob.core.windows.net/package-format/v2026.09.3/LICENSE
```

`latest.json` is the only mutable blob — `{"version": "vYYYY.MM.N"}`. Published
versions are **immutable**: the publish script refuses to overwrite one.

## Publishing a change

`spec-versions.json` carries its own CalVer version (`vYYYY.MM.N`, zero-padded
month, counter ≥ 1). Bump it in the same commit as whatever you changed, and
merging to `main` publishes — there is no tag. Forgetting the bump fails the
publish rather than overwriting a published version.

Documents upload before `spec-versions.json`, so a partial upload is never
visible as a complete version. A version's folder of files (31's `v31/`, named
under `preview` or `directories`) goes up with it, in one batch, after its
document. `scripts/test-publish-format-specs.sh` runs the script against a
stand-in `az` to check what goes up and in what order; `validate.yml` runs it.

## Two conventions worth knowing

**Outbound links are commit-pinned.** These documents cite design records that
live in the engine repo. Those links point at a specific commit rather than at
`main`, so a published spec version resolves to the same words forever. A
rationale link going stale is the price of a specification that does not move
under a package published against it.

**A package name is a path.** Since `v2026.08.6` a name may nest —
`oncology/breast` — up to four segments, each the flat grammar
(`[a-z0-9][a-z0-9-]*`); a flat name is a one-segment path, so nothing already
published changes. The path is the identity: the registry address is
`{name}/{version}/…`, and `derivedFrom` may name a nested parent on every
format version (the schemas say so). The engine's account packages nest
under their `acct-<12 hex>` root.

**The accepted set is a published fact, not a code constant.** The engine's own
list and this document are checked against each other by a test in the engine
repo, which vendors this repo as a submodule. They cannot silently disagree.

## Licence

These documents are licensed **[CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/)**
— © 2026 Tauheed Elahee. Read them, cite them, and share them unchanged with
attribution.

What that does and does not reach:

- **Implementing the format is unaffected.** An implementation is not a
  derivative work of this prose, so conformance needs no permission — which is
  the point of publishing a specification at all.
- **NoDerivatives** covers this text: no translations, and no redistribution of
  the documents in modified form. Quoting them — a sentence, a rule, a worked
  example — within fair dealing is fine and is what "cite them" means.
- **NonCommercial** covers redistribution of the documents, not use of the
  format. Reproducing them inside commercial documentation needs permission.

The licence covers the documents and `spec-versions.json` only. It grants no
rights to the Consultologist engine, which is separately licensed, and no
patent or trademark rights.

**Consultologist clients hold a licence that goes beyond this one.** Every
client may use these documents, the schemas and the conformance suite commercially — inside the app, and in their own
environment outside it — and holds the copyright in what they author. That
permission is part of the client agreement, not this file; this licence is
the public default for everyone else. Anyone who needs more than it grants
can ask.
The permission that matters most is one nobody needs to ask for: implementing
the format, and running packages that conform to it in your own harness, is
not a derivative work of this prose.

## Related registries

- [consultologist-workflows](https://github.com/Consultologist/consultologist-workflows) — the packages themselves
- [consultologist-agents](https://github.com/Consultologist/consultologist-agents) — agent definitions and the output-contract catalog
- [Consultologist-Blazor](https://github.com/Consultologist/Consultologist-Blazor) — the engine, and the design records these specs cite
