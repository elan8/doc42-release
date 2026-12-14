# Engineering document starters

Six runnable document starters share a small temperature-monitor model.

| Document | View | PDF |
|---|---|---|
| Customer requirements | `MonitorDocs::crs` | `MON-CRS-001.pdf` |
| System requirements | `MonitorDocs::srs` | `MON-SRS-001.pdf` |
| System design description | `MonitorDocs::sds` | `MON-SDS-001.pdf` |
| Interface control document | `MonitorDocs::icd` | `MON-ICD-001.pdf` |
| Test specification | `MonitorDocs::test` | `MON-TEST-001.pdf` |
| Verification report | `MonitorDocs::verificationReport` | `MON-VR-001.pdf` |

From the extracted release directory or the Doc42 checkout root, check the models
and build the six PDFs with the sample company template. PDF generation requires
active Doc42 access.

```sh
doc42 check examples/document-suite --preview-tables
doc42 build examples/document-suite --all --template examples/document-suite/templates/house --out out
```

To start with one document, pass `--doc MonitorDocs::srs` in place of `--all`. To use
the layouts selected in the model, omit `--template`.

Copy this folder for a new project. [DocumentTypes.sysml](docs/DocumentTypes.sysml) defines
the reusable sections for each document type. [Documents.sysml](docs/Documents.sysml)
shows how to supply project content and select model elements for those sections. Start
by changing a title or a requirement, previewing the tables and rebuilding the PDF.
Replace the example references, procedures and evidence as the project takes shape.

Follow CR-001 from the customer need to the derived system requirement SR-001, the
monitor's design satisfaction claim and the planned latency test VT-001. The SRS
trace table and verification report query those links from the model. The same model
value supplies the response limit in the requirement, test specification and report.

The [house template](templates/house/main.typ) sets PDF typography, page layout and document
control for all six types. Update it once to apply a house style to the suite.

The probe receives nominal 24 V DC from the display over the same cable that carries
measurement data. The ICD covers both port connections, the contact map, power limits,
message formats and the poll/reply sequence. The SRS and test specification trace the
−20 °C to 80 °C sensing range, measurement accuracy and power-loss behaviour from
customer needs through to planned verification.

The SDS opens up the probe to show the resistive sensing tip, conversion electronics,
controller, transceiver and regulator. Follow SR-006 to VT-005 to see how a powered
probe reports an open or shorted element, and compare it with the loss-of-power test.

The verification report reads an empty recorded verdict file and shows all five planned
tests as `not run`. The resulting missing-verdict warnings are expected. The example uses
illustrative requirements and planned procedures. Select your executable version in the
public [authoring](https://elan8.github.io/doc42-release/authoring) and
[templates](https://elan8.github.io/doc42-release/templates) guides.
