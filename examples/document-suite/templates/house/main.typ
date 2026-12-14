#import "/doc42.typ": doc42-body, doc42-theme

#let doc = json("/doc42.json")
#let meta = doc.meta
#let ink = rgb("#172c39")
#let accent = rgb("#13695e")
#let rule = rgb("#bacdc9")

#set document(title: meta.title)
#set text(font: "Libertinus Serif", size: 10.5pt, fill: ink, lang: "en")
#set par(justify: false, leading: 0.62em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): set text(size: 15pt, weight: "bold", fill: ink)
#show heading.where(level: 2): set text(size: 12pt, weight: "bold", fill: accent)
#show figure.caption: set text(size: 9pt, fill: accent)
#show figure.where(kind: table): set block(breakable: true)
#doc42-theme.update(theme => {
  theme.table-header = accent
  theme.table-stripe = rgb("#edf5f2")
  theme.table-rule = rule
  theme
})

#set page(
  paper: "a4",
  margin: (top: 20mm, bottom: 18mm, x: 18mm),
  footer: context {
    set text(size: 8.5pt, fill: ink)
    line(length: 100%, stroke: 0.55pt + rule)
    grid(
      columns: (1fr, auto),
      [#meta.at("number", default: "Engineering document") ·
        #meta.at("status", default: "Draft")],
      [Page #counter(page).display()],
    )
  },
)

#block(width: 100%, stroke: (bottom: 1pt + accent), inset: (bottom: 12pt))[
  #text(size: 10pt, weight: "bold", fill: accent)[#meta.at("organization", default: "Engineering")]
  #v(5pt)
  #text(size: 23pt, weight: "bold")[#meta.title]
  #v(7pt)
  #text(size: 9.5pt)[#meta.at("number", default: "Unnumbered") ·
    Revision #meta.at("revision", default: "Draft") ·
    #meta.at("status", default: "Draft")]
]
#v(4pt)
#doc42-body(doc)
