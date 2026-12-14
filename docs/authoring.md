# Authoring documents

The model owns content and section order. A Typst template owns page layout.
Doc42 delegates parsing, resolution, exposure and filtering to Spec42.

```sysml
package ProductDocs {
    private import Elan8::Documents::*;
    private import StandardViewDefinitions::*;
    view srs {
        @Document {
            title = "Product System Requirements";
            number = "PRD-SRS-001";
            revision = "A";
            status = "Draft";
            template = "srs";
        }
        view purpose {
            @Section { title = "Purpose and scope"; }
            doc /* Define the system boundary and baseline here. */
            @Prose { file = "prose/purpose.md"; }
        }
        view requirements {
            @Section { title = "Requirements"; }
            @Table { preset = TablePreset::requirements; }
            expose Product::ResponseRequirement;
        }
    }
}
```

`Product::ResponseRequirement` must exist in your model. Annotate a view usage with
`@Document`. Its nested views become sections in authored order. Use `@Section` for a
specific heading. Otherwise Doc42 uses the view's name. You can also type a document
view by a reusable document definition.

`@Document` fields: required string `title`; optional strings `subtitle`, `organization`,
`number`, `revision`, `status`, `template`. The organization that issues the document is
shown as "Prepared by" on the title page and in the page footer. `--template` overrides the model's template choice.
The default is `elan8-standard`. `template` is the name of a built-in template or the directory of
your own, relative to the model file; see [Templates](templates.md).

Section `doc` comments appear before `@Prose` file content. Prose paths are relative
to the annotation's source file, must remain within the workspace, and are checked
against traversal and symlink escapes.

## Writing text

A `doc` comment and a prose file are both Markdown, with the same rules. Supported are
paragraphs, emphasis, strong text, inline code, links, bullet and numbered lists, tables,
block quotes and fenced code blocks. A heading (`## Procedure`) becomes a run-in heading
without a number: numbered sections come from views, so that the model owns the structure.
Images and HTML are not supported and produce diagnostics.

Put a short text in the `doc` of its section, where it is reviewed together with the tables
and diagrams it introduces. Use a prose file for a long text: it is easier to edit and to
preview. In a `doc` comment, start bullets with `-`, because a leading `*` on a line belongs
to the comment, and never write `*/`.
Use `{{Qualified::ModelElement}}` for a resolved model reference in model or Markdown
prose. Missing and ambiguous references are diagnosed; do not replace them with guessed labels.

## Values from the model

`{{= Qualified::feature}}` shows the value of a feature, so that a number in the text cannot
disagree with the model:

```markdown
The robot weighs at most {{= DesignLimits::maxRobotMass}} and stops within
{{= DesignLimits::maxSafeStopReactionTime}}.
```

A quantity is shown with its unit as written in the model (`4 kg`, `100 ms`). After the
qualified name, feature names separated by dots follow the features of an element, including a
value a usage redefines: `{{= Robot::DriveTrain::gear.mass}}`.

The value is the one Spec42 evaluates. A feature without a value, or with an expression that
Spec42 does not fold to a constant, is an error and is never replaced by a guess. Literals and
arithmetic over plain numbers are evaluated today. Sums of quantities, `sum(...)`, values
reached through a feature chain inside an expression, and units written as an expression
(`[m^2]`) are not, so write those numbers in the text until Spec42 evaluates them.

## Tables

Use one `@Table` per view. The view's `expose` and `filter` statements select rows. A
nested view that only renders a table can sit inside a section without adding a heading.
Set `@Section` if it should have a heading.

`TablePreset::requirements` shows ID, name and text. `TablePreset::verificationMatrix`
shows ID, name and verifying cases. Both presets sort by ID. To choose the columns
yourself, declare them on the table view in the order you want.

```sysml
view equipment {
    @Table { caption = "Equipment mass"; }
    @Column { source = ColumnSource::name; }
    @Column {
        title = "Mass, dry";
        modelFeature = Product::Equipment::mass;
        sort = SortDirection::descending;
    }
    expose Product::installedEquipment::*;
}
```

A column has one value source. A title overrides its default heading. At most one
column sets `sort` to `SortDirection::ascending` or `SortDirection::descending`. Empty
cells sort last, and equal values keep their authored row order.

| Field | What the column shows |
| --- | --- |
| `source = ColumnSource::shortId` | Short identifier. Use `name`, `qualifiedName`, `elementKind`, `text`, `types` or `owner` for other built-in values. |
| `source = ColumnSource::satisfiedBy` | Satisfying elements. Other relationship sources include `verifiedBy`, `verifies`, `derivedFrom`, `derives`, `original` and `derivedRequirements`. |
| `modelFeature = Product::Equipment::mass` | The row's effective value of that declared feature, including a redefinition. |
| `metadataFeature = Product::Procurement::supplier` | The selected feature of a metadata annotation on the row. |
| `through = ColumnRelation::verifiedBy` | Show the selected value source for each related verification case. Name or verdict columns can use this field. |
| `source = ColumnSource::verdict` | Recorded verdict. Other record fields are `verdictTime`, `verdictState`, `verdictCharge` and `verdictDetail`. |
| `source = ColumnSource::verdictSampling` | Run42 sample count, time span, largest gap, and sampling source. Older verdicts without sampling leave the cell empty. |

For a verdict column, set `verdicts` on `@Table` to the run's JSON file relative to
the annotation. Missing records read as `not run`. A requirement with no verifying
case has an empty related verdict cell. A row can lack an applicable field. Doc42
warns when a column applies to none of a non-empty table's rows.

Run `doc42 check model --preview-tables` to see the selected rows, column counts,
sort order and sample values before producing the PDF. Add `--json` for structured output.

## Reusing a document structure

Publish a `view def` with the section titles and table configuration your projects
share. Type the document view by that definition and redefine each section usage to
supply project prose or select rows.

```sysml
view def StandardRequirementsDocument {
    view requirements {
        @Section { title = "System requirements"; }
        @Table { preset = TablePreset::requirements; }
    }
}

view srs : StandardRequirementsDocument {
    @Document { title = "System requirements"; }
    view :>> requirements { expose Product::SystemRequirements::*; }
}
```

The document type supplies the section order. A project can supply its own
`@Section` or `@Table` on a redefined view to replace that group's presentation
metadata. Use a Typst template for the shared page style.

## Figures and Markdown tables

`@Figure { file = "figures/stack.svg"; caption = "The physical stack"; }` places an authored
SVG drawing after a section's prose, under the same path rules as prose files. Use it where a
generated diagram does not explain enough. An authored figure is not checked against the model:
when the model changes, update the drawing by hand.

A Markdown table in a prose file becomes a table in the document. Use it for content that is
generated outside Doc42, such as a bill of materials, or for a small hand-written table.
A column marked right-aligned (`---:`) is set as a column of numbers. Short columns take the width
of their content; columns of running text share the remaining width in proportion to their
longest cell.

A section typed by a supported standard diagram view, such as `InterconnectionView`,
uses Spec42's diagram projection and native schema-5 product. An incomplete projection
or unsupported selection produces a diagnostic. Read the drone SRS for a working example.

By default a diagram draws every level its view exposes. `@Diagram { depth = 1; }` draws the
exposed elements with their direct members as closed boxes, and `depth = 0` the exposed
elements alone, as `spec42 diagram --depth` does. Use it to keep an overview of a whole
product, or of one module, readable on a page:

```sysml
view interconnection : InterconnectionView {
    @Section { title = "Module interconnection"; }
    @Diagram { depth = 0; }
    expose Robot::robot.base;
    expose Robot::robot.top;
}
```

Every page is A4. A diagram that fits the text width stays in the text at its natural size;
one that stays readable when scaled to the text width (to 65 % or more) stays in the text,
scaled. Only a larger diagram gets a page of its own, landscape when that shows it clearly
larger. Limit a large interconnection diagram with `@Diagram { depth = n; }` to keep it on
the page. Doc42 reports a figure whose smallest text would print below 5 pt
(`doc42-figure-text-size`, with the printed size): narrow the view's `expose`, lower its
depth, or split it into several views. Authored SVG figures are checked the same way, from
the `font-size` they set. Standalone bold paragraphs are kept with the following content, which is useful
for procedure IDs in prose files.

`doc42 ir` exports document, section, table, row and figure provenance. Preserve this IR
with the model baseline when reviewing generated content. Prose statements are authored
content; a prose-only requirement is not an automatically evaluated acceptance predicate.

Document metadata is embedded through Spec42's public domain-library bundle. Import
`Elan8::Documents::*` in document packages and follow the [editor setup](getting-started.md#project-libraries-and-editor-setup).
`--library-path` adds project-specific libraries. The former `Doc42::*` import and
`doc42 library export` command are replaced by this shared public vocabulary.

## Migrate to typed tables

Use a Doc42 build that embeds domain libraries 0.12.1 and match it in
[Spec42](getting-started.md#project-libraries-and-editor-setup). Keep
`private import Elan8::Documents::*;` in the package that defines your document.

### Requirements tables

Replace `@RequirementTable;` with the following annotation on the same view.
Keep its `expose` statements. The preset sorts by ID and shows ID, name and text.

```sysml
@Table { preset = TablePreset::requirements; }
```

To retain the older satisfaction column, use these explicit columns in place of
the preset:

```sysml
@Table;
@Column { title = "ID"; source = ColumnSource::shortId; sort = SortDirection::ascending; }
@Column { title = "Name"; source = ColumnSource::name; }
@Column { title = "Text"; source = ColumnSource::text; }
@Column { title = "Satisfied by"; source = ColumnSource::satisfiedBy; }
```

### Custom tables

Move each entry from the `columns` string into its own `@Column` annotation.
Column order follows annotation order. Keep `caption` and `verdicts` on `@Table`.
Move the sort direction to the column used for sorting. Replace `kind` with a
narrower `expose` or a SysML `filter` on the view.

Before:

```sysml
@Table { columns = "Requirement = id, Verified by = verified-by"; }
```

After:

```sysml
@Table;
@Column { title = "Requirement"; source = ColumnSource::shortId; }
@Column { title = "Verified by"; source = ColumnSource::verifiedBy; }
```

Replace `.mass` with a reference to the feature declaration, for example
`modelFeature = Product::Equipment::mass;`. For a related metadata value such as
`verified-by / @VerificationMethod.kind`, put both assignments on the column:

```sysml
@Column {
    title = "Verification method";
    through = ColumnRelation::verifiedBy;
    metadataFeature = Product::VerificationMethod::kind;
}
```

See [Tables](#tables) for the available sources. Run
`doc42 check . --preview-tables` and compare the selected rows, column values and
sort order before regenerating your PDFs.
