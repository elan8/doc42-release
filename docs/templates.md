# Templates and document samples

| Template | Sample view | Intended content |
| --- | --- | --- |
| `crs` | `MonitorDocs::crs` | Stakeholder scope, customer needs, assumptions and open decisions |
| `srs` | `MonitorDocs::srs` | System boundary, system requirements, traceability rationale and planned verification |
| `sds` | `MonitorDocs::sds` | System design: architecture, component responsibilities and design rationale |
| `elan8-standard` | `MonitorDocs::icd` | Interface ownership, cable pin map, protocol, message sequence and integration checks |
| `test` | `MonitorDocs::test` | Objective, test configuration, procedure, acceptance criteria and required records |
| `verification-report` | `MonitorDocs::verificationReport` | Evidence baseline, execution status, deviations, assessment, coverage and release conclusion |
| `elan8-standard` | `DroneDocs::droneSrs` | General engineering publication with requirement tables and diagrams |

Run `doc42 build examples/document-suite --doc MonitorDocs::crs --out out` and
substitute the view from the table. `doc42 build ... --template srs` changes only layout;
it does not select system requirements or insert sections. Classification comes from
the authored document view, never an identifier prefix.

Each built-in template is a small Typst entry point. It imports the shared
`engineering-document` function from `/engineering.typ`, which supplies A4 pages,
document control, running headers, page totals, numbered headings and an outline.
`/doc42.typ` renders all IR blocks. Content reaches Typst as JSON data, so model text
containing Typst markup is not evaluated as template code.

## Your own template

A template is a directory with a `main.typ`. Start from a built-in one:

```sh
doc42 template list
doc42 template export srs documents/template
```

This writes `main.typ` and `engineering.typ`. Edit them for your house style: logo, colours,
fonts, title page, headers and footers, document control fields. Then select the directory, in
the model or on the command line:

```sysml
@Document { title = "Product"; template = "template"; }   // relative to this model file
```

```sh
doc42 build . --doc ProductDocs::srs --template documents/template
```

A name of a built-in template selects that template; anything else is a directory. A directory
named in the model must be inside the workspace, so that the template is versioned with the
documents it lays out.

What a template can use:

- **Its own files.** Every file in the directory is available by its path from the directory:
  `#import "/parts/cover.typ": cover`, `#image("/assets/logo.svg")`, `#read("/assets/legal.txt")`.
  Hidden files and symbolic links are left out.
- **Its own fonts.** TrueType and OpenType files in `fonts/` are available by family name,
  besides the fonts bundled with Doc42 (Libertinus Serif, New Computer Modern, DejaVu Sans Mono).
- **The document.** `json("/doc42.json")` is the document: `meta` (title, subtitle, organization,
  number, revision, status) and `body`. The fields are described by `doc42 ir`.
- **The Doc42 package.** `#import "/doc42.typ": doc42-body` renders the body. `/doc42.typ` and
  `/doc42.json` belong to Doc42 and cannot be replaced; `/engineering.typ` is the built-in layout
  unless the template has its own.

What it cannot use: files outside its directory, Typst packages (`@preview/...`), the network
and the clock. A build depends only on the model, the template directory and the Doc42 version,
and the same three give the same PDF bytes.

All styling belongs in the template. The colours of content that Doc42 generates are a theme
the template sets before the body:

```typst
#import "/doc42.typ": doc42-body, doc42-theme
#doc42-theme.update(theme => {
  theme.table-header = rgb("#155e75")   // also: table-header-text, table-stripe, table-rule,
  theme.table-stripe = rgb("#f9fafb")   // quote-rule, quote-text, code-fill
  theme
})
```

Fonts, headings, page geometry, headers and footers are ordinary Typst `set` and `show` rules in
the template. Two things are not styled by the template: an authored SVG figure keeps the colours
and fonts it was drawn with, and a generated diagram is drawn by Spec42.

One template can serve several documents. The built-in templates pass the kind of document to
the layout from `main.typ`; a house template can read it from the document instead, for example
from `meta.subtitle`.

A template is layout. Keep content and model semantics out of it: a table or a value belongs in
the document view, where it is checked against the model. The [starter suite](../examples/document-suite/README.md)
demonstrates one house template applied to all six document types. Its view definitions
provide the different section structures.

## Standards used as content references

| Starter | Content emphasised in the starter | Reference |
| --- | --- | --- |
| Customer requirements | Stakeholder roles, operating scenarios, priorities, assumptions and customer acceptance | [ISO/IEC/IEEE 29148](https://www.iso.org/standard/72089.html) |
| System requirements | System boundary and modes, measurable requirements, interfaces, derivation and planned verification | [ISO/IEC/IEEE 29148](https://www.iso.org/standard/72089.html), [ECSS technical requirements specification](https://ecss.nl/standard/ecss-e-st-10-06c-technical-requirements-specification/) |
| System design description | Architecture, responsibilities, design choice, interface reference and timing budget | [ISO/IEC/IEEE 42010](https://www.iso.org/standard/74393.html), [ECSS design definition and justification, Annexes G and K](https://ecss.nl/standard/ecss-e-st-10c-rev-1-system-engineering-general-requirements-15-february-2017/) |
| Test specification | Configuration, equipment, prerequisites, procedure, measurements and acceptance rule | [ECSS testing, Annex B](https://ecss.nl/standard/ecss-e-st-10-03c-rev-1-testing-31-may-2022/), [ISO/IEC/IEEE 29119-3 for software test documentation](https://www.iso.org/standard/79429.html) |
| Verification report | Verification method, evidence baseline, verdict by requirement, deviations and closeout | [ECSS verification, Annexes C and F](https://ecss.nl/wp-content/uploads/2018/02/ECSS-E-ST-10-02C-Rev.1%281February2018%29.pdf#page=48) |

These are content references for the example structures. A project can tailor the
sections and evidence fields to its contract and applicable standards.

### What to control in an ICD

Give each interface a stable ID and identify its two ends, owners, applicable
configurations, revision, and change authority. For each end, specify the
compatibility limits that the other party needs. Cover mechanical, thermal,
fluid or optical boundaries where they apply. Reference controlled drawings,
schemas and other discipline-specific detail by identifier and revision. [ECSS interface management, Annex B](https://ecss.nl/standard/ecss-e-st-10-24c-rev-1-interface-management-15-november-2024/)

For an electrical link, show connectors, contacts, wire or pair identifiers,
direction, signal class, ratings, return paths and shield bonds. Include cable
construction, length, impedance or routing limits where they affect the other
end. For communications, define framing, message fields, units and encoding,
then show the expected exchanges at startup, in normal operation and when data
is missing or invalid. Connect the controlled limits to integration checks and
acceptance criteria. [ECSS interface data list, Annex E](https://ecss.nl/wp-content/uploads/2024/12/ECSS-E-ST-10-24C-Rev.1%2815November2024%29.pdf#page=57)

The test starter contains an authored procedure. The verification report displays the
planned case and looks for its recorded verdict in the supplied run data. The example
has no run record, so the case appears as `not run`. The table displays recorded outcomes.
Acceptance decisions remain with the reviewer.
Verification checks system requirements; customer validation requires separate evidence
against stakeholder needs. Missing evidence must remain visible in both document status
and conclusions.

These samples adopt the predecessor project's separation of customer needs, system
requirements, planned tests and executed evidence while retaining Doc42's Spec42 facade
and document IR architecture. They are starting points for project-specific review,
not a claim of compliance with a document standard.
