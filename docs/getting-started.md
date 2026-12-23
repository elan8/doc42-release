# Getting started

Use the Doc42 0.8.4 executable for this guide. The document vocabulary is embedded.
Use the versioned guide for a published executable.
Check your executable with `doc42 --version`.

## Build the included example

Download and extract the package for your platform from the
[release repository](https://github.com/elan8/doc42-release/releases).
Put the executable
on your PATH. In a terminal opened in the extracted package directory:

```sh
doc42 check examples/document-suite --preview-tables
doc42 login
doc42 build examples/document-suite --doc MonitorDocs::icd --out out
```

Paste your API token at the hidden login prompt. Building requires active Doc42
access. Open `out/MON-ICD-001.pdf`: an interface control document for a small
temperature monitor. Its tables, port diagram and requirement references are all
queried from the SysML model, so changing the model changes the document.
`check` and `list` need no account. In CI, set `ELAN8_TOKEN` from a secret store
instead of interactive login.

The compiler, fonts, SysML standard library and public document vocabulary are
embedded. No separate domain-library download is required. Models and PDFs stay
local. Internet access is required to obtain and refresh a license. A verified
cached license remains usable until expiry if the backend cannot be reached,
at most 48 hours after issuance or sooner if access or the token expires.

The same model produces six engineering documents. Build them all with the included
shared Typst template ([details](../examples/document-suite/README.md)):

```sh
doc42 build examples/document-suite --all --template examples/document-suite/templates/house --out out
```

The smallest possible document is `examples/first-document`: a cover, a contents page
and two sentences. Use it as a bare starting point; the next section builds your own.

## Create your own document

Create a project directory and save this as `Product.sysml` inside it:

```sysml
package ProductDocs {
    private import Elan8::Documents::*;
    requirement def <'SYS-001'> ResponseTime {
        doc /* The product shall respond within 100 ms. */
    }
    view specification {
        @Document {
            title = "Product system requirements";
            number = "PRD-SRS-001";
            revision = "A";
            status = "Draft";
            template = "srs";
        }
        view scope {
            @Section { title = "Purpose and scope"; }
            doc /* Define the product boundary and intended users here. */
        }
        view requirements {
            @Section { title = "Requirements"; }
            @Table { preset = TablePreset::requirements; }
            expose ProductDocs::ResponseTime;
        }
    }
}
```

From that project directory, check and build it:

```sh
doc42 check . --preview-tables
doc42 build . --doc ProductDocs::specification --out out
```

Open `out/PRD-SRS-001.pdf`. Edit the title and scope, add requirements to your
model, and expose them in the table. Nested views determine section order.
Use [the authoring guide](authoring.md) for Markdown files, model values,
relationships and diagrams. A template changes layout; it does not insert content.

To apply your house style:

```sh
doc42 template export srs documents/template
doc42 build . --doc ProductDocs::specification --template documents/template --out out
```

Edit the exported `main.typ` and `engineering.typ` to change the cover, fonts,
colours, headers and footers. Put logos in the template directory. See
[Templates](templates.md) for supported assets and styling.

## Project libraries and editor setup

Doc42 embeds domain libraries 0.12.1. Use the same version in Spec42. If your
extension bundles an earlier version, download `elan8-domain-libraries-0.12.1.kpar`
from [domain libraries 0.12.1](https://github.com/elan8/sysml-domain-libraries/releases/tag/v0.12.1).
In VS Code, add this workspace setting with the absolute path to the downloaded archive:

```json
{
  "spec42.kparLibraryPaths": {
    "domain": "/absolute/path/to/elan8-domain-libraries-0.12.1.kpar"
  }
}
```

The `domain` entry overrides Spec42's bundled copy. Spec42 0.65.0 supports
this setting. Remove the entry once your editor bundles 0.12.1.
Additional project libraries can be supplied with repeated `--library-path` options;
the document vocabulary needs no option.

When upgrading from 0.8.0, remove the old domain-library `--library-path` argument
from scripts. Supplying a second copy of that vocabulary can make references ambiguous.
For existing tables, follow the [table migration guide](authoring.md#migrate-to-typed-tables).

Run `doc42 check . --json` for machine-readable diagnostics and
`doc42 build . --all --out out` to build every document in a project. Use
`--workspace-root` when a single-file input needs a wider prose-file boundary.

Reuse document section structures through a `view def` and page styles through a Typst
template. See [Authoring](authoring.md) for typed columns and reusable sections and
[Automation](automation.md) for CI.
