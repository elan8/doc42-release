package MonitorDocumentTypes {
    private import Elan8::Documents::*;

    view def CustomerRequirementsDocument {
        view scope { @Section { title = "Purpose, stakeholders and scope"; } }
        view operations { @Section { title = "Operating scenarios and constraints"; } }
        view needs {
            @Section { title = "Customer requirements"; }
            @Table { preset = TablePreset::requirements; }
        }
        view disposition { @Section { title = "Customer acceptance and open decisions"; } }
    }

    view def SystemRequirementsDocument {
        view scope { @Section { title = "System boundary and operating modes"; } }
        view requirements {
            @Section { title = "System requirements"; }
            @Table { preset = TablePreset::requirements; }
        }
        view interfaces { @Section { title = "Interfaces and constraints"; } }
        view traceability { @Section { title = "Traceability and planned verification"; } }
    }

    view def SystemDesignDocument {
        view overview { @Section { title = "Scope and design decisions"; } }
        view architecture { @Section { title = "Architecture and component responsibilities"; } }
        view behaviour { @Section { title = "Alarm behaviour and open design decisions"; } }
        view budgets { @Section { title = "Requirement allocation and timing budget"; } }
    }

    view def InterfaceControlDocument {
        view boundary { @Section { title = "Interface scope and ownership"; } }
        view contract { @Section { title = "Interface endpoints"; } }
        view physical { @Section { title = "Cable, contacts and electrical signals"; } }
        view protocol { @Section { title = "Messages and encoding"; } }
        view exchange { @Section { title = "Message sequence and fault behaviour"; } }
        view integration { @Section { title = "Integration checks and change control"; } }
    }

    view def TestSpecificationDocument {
        view purpose { @Section { title = "Objective and test configuration"; } }
        view instrumentation { @Section { title = "Equipment and prerequisites"; } }
        view procedure { @Section { title = "Procedure and acceptance criteria"; } }
        view records { @Section { title = "Required execution records"; } }
    }

    view def VerificationReportDocument {
        view baseline { @Section { title = "Requirements, methods and configuration"; } }
        view assessment { @Section { title = "Results, deviations and assessment"; } }
        view conclusion { @Section { title = "Coverage and release conclusion"; } }
    }
}
