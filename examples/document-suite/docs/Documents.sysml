package MonitorDocs {
    private import Elan8::Documents::*;
    private import MonitorDocumentTypes::*;
    private import StandardViewDefinitions::InterconnectionView;
    private import StandardViewDefinitions::SequenceView;

    view crs : CustomerRequirementsDocument {
        @Document { title = "Temperature Monitor Customer Requirements";
            number = "MON-CRS-001"; revision = "D"; status = "Sample draft";
            organization = "Elan8 Engineering Examples"; template = "crs"; }
        view :>> scope {
            doc /* The equipment operator needs to notice unsafe temperature at the equipment
                 * and decide whether to intervene. The operator owns the operational need.
                 * The site maintainer configures the limit. The local monitor, probe and
                 * display are in scope. The display is supplied from the installation cabinet.
                 * The probe is field-replaceable at its cable connector. Remote notification
                 * is outside the first release. */
        }
        view :>> operations {
            doc /* During normal operation the operator can recognise the over-temperature alarm
                 * from the working position. During startup or a probe fault, the operator
                 * needs to distinguish a sensor fault from an over-temperature indication.
                 * Cold startup and hot operation both require readings the operator can use.
                 * Maintenance must be possible without a second feed at the probe. The operator
                 * needs the sensor-fault indication both when the sensing element fails and
                 * when the probe stops communicating. */
        }
        view :>> needs {
            expose Monitor::VisibleAlarm;
            expose Monitor::CredibleTemperature;
            expose Monitor::ServiceableProbe;
        }
        view :>> disposition {
            doc /* Acceptance will include an operator demonstration from the intended working
                 * position. Record whether the operator can identify the alarm and distinguish
                 * it from a sensor fault. The customer and site maintainer still need to agree
                 * on viewing distance and ambient lighting for that demonstration. Have the
                 * maintainer replace the disconnected probe and check that readings recover. */
        }
    }

    view srs : SystemRequirementsDocument {
        @Document { title = "Temperature Monitor System Requirements";
            number = "MON-SRS-001"; revision = "D"; status = "Sample draft";
            organization = "Elan8 Engineering Examples"; template = "srs"; }
        view :>> scope {
            doc /* The temperature monitor includes the probe, measurement cable and local
                 * display. Its operating modes include startup, normal monitoring and sensor
                 * fault. Measurement limits apply to the sensing tip. Display enclosure ambient
                 * limits and any derating of the installed probe cable remain open. */
        }
        view :>> requirements {
            expose Monitor::AlarmResponse;
            expose Monitor::MeasurementRange;
            expose Monitor::MeasurementAccuracy;
            expose Monitor::SingleCableProbePower;
            expose Monitor::DetectPowerLoss;
            expose Monitor::DetectElementFault;
        }
        view :>> interfaces {
            doc /* The operator-facing output is the local display. The maintainer supplies a
                 * configured threshold. The installation cabinet supplies the display, which
                 * supplies the probe through the measurement cable. MON-ICD-001 controls the
                 * two internal interfaces and the probe's electrical limits. */
        }
        view :>> traceability {
            doc /* The table traces each system requirement to its customer need, the monitor
                 * design and a planned case in MON-TEST-001. */
            view plannedVerification {
                @Table { caption = "Customer need, design claim and planned verification"; }
                @Column { title = "System requirement"; source = ColumnSource::shortId; }
                @Column { title = "Derived from"; source = ColumnSource::derivedFrom; }
                @Column { title = "Design claim"; source = ColumnSource::satisfiedBy; }
                @Column { title = "Verified by"; source = ColumnSource::verifiedBy; }
                expose Monitor::AlarmResponse;
                expose Monitor::MeasurementRange;
                expose Monitor::MeasurementAccuracy;
                expose Monitor::SingleCableProbePower;
                expose Monitor::DetectPowerLoss;
                expose Monitor::DetectElementFault;
            }
        }
    }

    view sds : SystemDesignDocument {
        @Document { title = "Temperature Monitor System Design";
            number = "MON-SDS-001"; revision = "D"; status = "Sample draft";
            organization = "Elan8 Engineering Examples"; template = "sds"; }
        view :>> overview {
            doc /* The probe sends calibrated readings. The team put the alarm decision in the display
                 * so it can distinguish high temperature from a lost reading. The display
                 * also sources and protects the probe feed, so the sensing location needs
                 * one cable and the display can report an interrupted probe supply. The model
                 * allocates both port connections to the same CAB-001 assembly. */
        }
        view :>> architecture {
            view responsibilities {
                @Table { caption = "Component responsibilities"; }
                @Column { title = "Component"; source = ColumnSource::name; }
                @Column { title = "Responsibility"; source = ColumnSource::text; }
                expose Monitor::TemperatureMonitor::probe;
                expose Monitor::TemperatureMonitor::display;
            }
            view monitorStructure : InterconnectionView {
                @Section { title = "Power and measurement architecture"; }
                @Diagram { depth = 0; }
                expose Monitor::TemperatureMonitor::probe;
                expose Monitor::TemperatureMonitor::display;
                expose Monitor::TemperatureMonitor::dataLink;
                expose Monitor::TemperatureMonitor::powerLink;
            }
            view probeSensing : InterconnectionView {
                @Section { title = "Probe sensing path"; }
                @Diagram { depth = 0; }
                expose Monitor::Probe::tip;
                expose Monitor::Probe::frontEnd;
                expose Monitor::Probe::circuit;
            }
            view probeReporting : InterconnectionView {
                @Section { title = "Probe conversion and reporting path"; }
                @Diagram { depth = 0; }
                expose Monitor::Probe::frontEnd;
                expose Monitor::Probe::controller;
                expose Monitor::Probe::sampledValue;
            }
            view probeResponsibilities {
                @Table { caption = "Probe subsystem responsibilities"; }
                @Column { title = "Subsystem"; source = ColumnSource::name; }
                @Column { title = "Responsibility"; source = ColumnSource::text; }
                expose Monitor::Probe::tip;
                expose Monitor::Probe::frontEnd;
                expose Monitor::Probe::controller;
                expose Monitor::Probe::transceiver;
                expose Monitor::Probe::regulator;
            }
        }
        view :>> behaviour {
            doc /* The display compares valid readings to the configured limit and updates the
                 * alarm. The front end reports open and short conditions to the controller,
                 * which sends a fault reply. MON-ICD-001 defines the response to that reply
                 * and to loss of communication. The sensor part, analogue topology,
                 * calibration method and protection settings remain open. */
        }
        view :>> budgets {
            doc /* The {{Monitor::MeasurementAccuracy}} allocation covers the sensing tip,
                 * front-end conversion, controller calibration and display rounding. The
                 * {{= Monitor::maximumTemperatureError}} error limit applies to the whole chain.
                 * VT-002 checks the result at the display.
                 *
                 * The {{Monitor::SingleCableProbePower}} allocation covers regulator losses
                 * and all powered probe subsystems. The aggregate input-current limit is
                 * {{= MeasurementInterface::maximumProbeCurrent}} at J2, checked by VT-003.
                 *
                 * VT-001 checks the proposed alarm timing budget below. VT-004 checks feed
                 * interruption and VT-005 checks detection, reporting and recovery from an
                 * open or shorted element.
                 *
                 * | Segment | Budget | Basis |
                 * | --- | ---: | --- |
                 * | Probe sensing and conversion | 1000 ms | Proposed |
                 * | Poll wait and reply | 140 ms | MON-ICD-001, 100 + 40 ms |
                 * | Evaluate and update display | 300 ms | Proposed |
                 * | Unallocated margin | 560 ms | Balance to SR-001 |
                 */
        }
    }

    view icd : InterfaceControlDocument {
        @Document { title = "Temperature Monitor Interface Control Document";
            number = "MON-ICD-001"; revision = "D"; status = "Sample draft";
            organization = "Elan8 Engineering Examples"; template = "elan8-standard"; }
        view :>> boundary {
            doc /* The monitor firmware team owns the display's polling and stale-data behaviour.
                 * The display hardware team owns the protected feed at J1. The probe team
                 * owns consumption at J2, measurement and reply generation. The integration
                 * team owns the connector map and cable baseline. */
        }
        view :>> contract {
            view interfaces {
                @Table { caption = "Controlled interfaces on CAB-001"; }
                @Column { title = "Interface ID"; source = ColumnSource::shortId; }
                @Column { title = "Connection"; source = ColumnSource::name; }
                @Column { title = "Exchange"; source = ColumnSource::text; }
                expose Monitor::TemperatureMonitor::dataLink;
                expose Monitor::TemperatureMonitor::powerLink;
            }
            view cableEndpoints : InterconnectionView {
                @Section { title = "Probe power and data ports"; }
                @Diagram { depth = 0; }
                expose Monitor::TemperatureMonitor::probe;
                expose Monitor::TemperatureMonitor::display;
                expose Monitor::TemperatureMonitor::dataLink;
                expose Monitor::TemperatureMonitor::powerLink;
            }
        }
        view :>> physical {
            @Prose { file = "prose/interface-electrical.md"; }
            view pinMap {
                @Table { caption = "CAB-001 contact and conductor map"; }
                @Column { title = "Wire"; source = ColumnSource::shortId; }
                @Column { title = "Display"; metadataFeature = MeasurementInterface::WireAssignment::displayContact; }
                @Column { title = "Probe"; metadataFeature = MeasurementInterface::WireAssignment::probeContact; }
                @Column { title = "Circuit"; metadataFeature = MeasurementInterface::WireAssignment::circuit; }
                expose MeasurementInterface::MeasurementCable::*;
            }
        }
        view :>> protocol {
            @Prose { file = "prose/interface-protocol.md"; }
            view messages {
                @Table { caption = "Measurement message catalogue"; }
                @Column { title = "Type"; source = ColumnSource::shortId; }
                @Column { title = "Message"; source = ColumnSource::name; }
                @Column { title = "Direction and payload"; source = ColumnSource::text; }
                expose MeasurementInterface::ReadTemperature;
                expose MeasurementInterface::TemperatureReading;
            }
        }
        view :>> exchange {
            @Prose { file = "prose/interface-behaviour.md"; }
            view normalPoll : SequenceView {
                @Section { title = "Normal poll and reply"; }
                expose Monitor::PollTemperatureExchange;
            }
        }
        view :>> integration {
            doc /* Check contacts, polarity, return isolation from the shield, and shield continuity.
                 * Verify the voltage at J2 under load and check startup current. Verify poll/reply
                 * ID, CRC, scaling and timing. Inject invalid frames, interrupt probe power,
                 * and open or short the powered element to test fault behaviour. Before approving IF-001 and
                 * IF-002, agree connector parts, maximum cable length, transceiver limits,
                 * termination and EMC criteria. Track affected drawings, firmware and tests. */
        }
    }

    view test : TestSpecificationDocument {
        @Document { title = "Temperature Monitor Test Specification";
            number = "MON-TEST-001"; revision = "D"; status = "Sample draft";
            organization = "Elan8 Engineering Examples"; template = "test"; }
        view :>> purpose {
            doc /* Test the alarm response, sensing range and accuracy, probe power, and
                 * the response to power and element faults on {{Monitor::monitor}}. Record the probe, display
                 * and cable identifiers, firmware revision and configured threshold. */
            view cases {
                @Table { caption = "Verification cases and requirement coverage"; }
                @Column { title = "Case"; source = ColumnSource::shortId; }
                @Column { title = "Requirement"; source = ColumnSource::verifies; }
                @Column { title = "Test objective"; source = ColumnSource::text; }
                expose Monitor::measureAlarmLatency;
                expose Monitor::verifyRangeAndAccuracy;
                expose Monitor::verifyProbePower;
                expose Monitor::verifyProbePowerLoss;
                expose Monitor::verifyOpenAndShort;
            }
        }
        view :>> instrumentation {
            doc /* Use a controlled thermal source, a calibrated reference temperature sensor
                 * adjacent to the probe, and a time-synchronised camera or optical detector
                 * observing the display. For the power tests use a breakout harness, an
                 * adjustable DC source, and a voltage and current capture instrument suitable
                 * for startup transients. For the element fault test use a switched element
                 * simulator and a bus capture aligned to the fault switch and display trace.
                 * Confirm calibration, time alignment and uncertainty before starting. */
        }
        view :>> procedure {
            @Prose { file = "prose/procedure.md"; }
        }
        view :>> records {
            doc /* Record the case and run identifiers, tested configuration, procedure revision,
                 * operator, execution time, measurements with units and uncertainty, deviations,
                 * raw evidence references and content hashes, and reviewer disposition. */
        }
    }

    view verificationReport : VerificationReportDocument {
        @Document { title = "Temperature Monitor Verification Report";
            number = "MON-VR-001"; revision = "D"; status = "Not executed";
            organization = "Elan8 Engineering Examples"; template = "verification-report"; }
        view :>> baseline {
            doc /* This report covers SR-001 through SR-006 in MON-SRS-001 using the five cases
                 * in MON-TEST-001. No as-tested hardware or firmware configuration has been
                 * recorded. */
        }
        view :>> assessment {
            @Prose { file = "prose/assessment.md"; }
            view evidence {
                @Table { caption = "Recorded test status"; verdicts = "prose/recorded-verdicts.json"; }
                @Column { title = "Requirement"; source = ColumnSource::verifies; }
                @Column { title = "Case"; source = ColumnSource::shortId; }
                @Column { title = "Planned test"; source = ColumnSource::name; }
                @Column { title = "Recorded verdict"; source = ColumnSource::verdict; }
                expose Monitor::measureAlarmLatency;
                expose Monitor::verifyRangeAndAccuracy;
                expose Monitor::verifyProbePower;
                expose Monitor::verifyProbePowerLoss;
                expose Monitor::verifyOpenAndShort;
            }
        }
        view :>> conclusion {
            doc /* All six system requirements remain open. Run the five cases, review the
                 * evidence and record an approved closeout before release. Validate the operator
                 * and maintainer needs separately in the intended environment. */
        }
    }
}
