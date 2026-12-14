package Monitor {
    private import RequirementDerivation::Derivation;
    private import SI::'°C';
    private import SI::K;
    private import SI::s;

    port def TemperatureSignal {
        in item request : MeasurementInterface::ReadTemperature;
        out item sample : MeasurementInterface::TemperatureReading;
    }

    part def Probe {
        port measurement : TemperatureSignal;
        port dcInput : ~MeasurementInterface::ProbePower;

        part tip : ProbeInternals::SensingTip {
            doc /* Couples the monitored medium to a resistive element. Self-heating affects accuracy and thermal lag affects response time. */
        }
        part frontEnd : ProbeInternals::MeasurementElectronics {
            doc /* Excites the element, digitises the response, and classifies an open or shorted element. */
        }
        part controller : ProbeInternals::Controller {
            doc /* Applies calibration, reports sensor quality, and answers each poll. */
        }
        part transceiver : ProbeInternals::Transceiver {
            doc /* Bridges the controller's request and reply channel to the differential link. */
        }
        part regulator : ProbeInternals::Regulator {
            doc /* Conditions the incoming supply and powers the front end, controller, and transceiver. */
        }

        connection elementCircuit connect frontEnd.element to tip.excitation;
        connection sampledValue connect frontEnd.conversion to controller.sample;
        connection protocolChannel connect controller.protocol to transceiver.logic;
        bind measurement = transceiver.cable;
        bind dcInput = regulator.feed;
        connect regulator.rail to frontEnd.power;
        connect regulator.rail to controller.power;
        connect regulator.rail to transceiver.power;
    }

    part def AlarmDisplay {
        port measurement : ~TemperatureSignal;
        port probeFeed : MeasurementInterface::ProbePower;
    }

    part def TemperatureMonitor {
        part probe : Probe {
            doc /* Convert the sensing-tip temperature and report sampled values and quality. */
        }
        part display : AlarmDisplay {
            doc /* Source probe power, poll the probe, compare valid samples with the configured
                 * limit and display distinct alarm and sensor-fault indications. */
        }
        part cable : MeasurementInterface::MeasurementCable;
        connection <'IF-001'> measurementLink connect probe.measurement to display.measurement {
            doc /* Carries display requests and probe responses over CAB-001. */
        }
        connection <'IF-002'> probePowerLink connect display.probeFeed to probe.dcInput {
            doc /* Delivers DC supply and return to the probe over CAB-001 conductors W4 and W5. */
        }
        allocate measurementLink to cable;
        allocate probePowerLink to cable;
    }
    part monitor : TemperatureMonitor;

    occurrence def PollTemperatureExchange {
        ref part display : AlarmDisplay {
            event occurrence requestSent;
            then event occurrence readingReceived;
        }
        ref part probe : Probe {
            event occurrence requestReceived;
            then event occurrence readingSent;
        }
        message sendRequest of MeasurementInterface::ReadTemperature
            from display.requestSent to probe.requestReceived;
        message sendReading of MeasurementInterface::TemperatureReading
            from probe.readingSent to display.readingReceived;
        first sendRequest then sendReading;
    }

    occurrence def ElementFaultExchange {
        ref part display : AlarmDisplay {
            event occurrence requestSent;
            then event occurrence faultReplyReceived;
        }
        ref part probe : Probe {
            event occurrence elementFaultDetected;
            then event occurrence requestReceived;
            then event occurrence faultReplySent;
        }
        message sendRequest of MeasurementInterface::ReadTemperature
            from display.requestSent to probe.requestReceived;
        message sendFaultReply of MeasurementInterface::FaultReading
            from probe.faultReplySent to display.faultReplyReceived;
        first sendRequest then sendFaultReply;
    }

    requirement <'CR-001'> VisibleAlarm {
        subject system : TemperatureMonitor;
        doc /* The operator needs a visible indication when the monitored temperature is unsafe. */
    }
    requirement <'CR-002'> CredibleTemperature {
        subject system : TemperatureMonitor;
        doc /* The operator needs dependable temperature readings from cold startup through hot operation. */
    }
    requirement <'CR-003'> ServiceableProbe {
        subject system : TemperatureMonitor;
        doc /* The maintainer needs one field connection to the probe and a visible indication
             * when its readings are unavailable. */
    }
    attribute alarmResponseLimit : ISQ::TimeValue = 2 [s];
    attribute minimumTemperature : ISQ::CelsiusTemperatureValue = -20 ['°C'];
    attribute maximumTemperature : ISQ::CelsiusTemperatureValue = 80 ['°C'];
    attribute maximumTemperatureError : ISQ::ThermodynamicTemperatureValue = 0.5 [K];
    attribute sensorFaultLimit : ISQ::TimeValue = 0.3 [s];
    attribute elementFaultResponseLimit : ISQ::TimeValue = 1.5 [s];

    requirement <'SR-001'> AlarmResponse {
        subject system : TemperatureMonitor;
        doc /* In normal monitoring mode with a healthy probe, the monitor shall display the
             * over-temperature alarm within {{= Monitor::alarmResponseLimit}} after the
             * temperature at the probe crosses the configured limit from below. */
    }
    requirement <'SR-002'> MeasurementRange {
        subject system : TemperatureMonitor;
        doc /* In normal operation with a healthy, powered probe, the monitor shall report valid
             * sensing-tip temperatures from {{= Monitor::minimumTemperature}} through
             * {{= Monitor::maximumTemperature}}, inclusive. */
    }
    requirement <'SR-003'> MeasurementAccuracy {
        subject system : TemperatureMonitor;
        doc /* Across the specified measurement range with the sensing tip at thermal equilibrium,
             * the absolute error of the displayed temperature relative to the reference at the
             * tip shall be at most {{= Monitor::maximumTemperatureError}}. */
    }
    requirement <'SR-004'> SingleCableProbePower {
        subject system : TemperatureMonitor;
        doc /* The display shall power the probe through the same cable that carries measurement
             * data. The probe shall operate across the input voltage range and stay within the
             * supply current limit defined in MON-ICD-001. */
    }
    requirement <'SR-005'> DetectPowerLoss {
        subject system : TemperatureMonitor;
        doc /* With the display still powered, loss of probe power shall result in a visible sensor
             * fault no later than {{= Monitor::sensorFaultLimit}} after the last valid reading.
             * An active over-temperature alarm shall remain asserted until a fresh valid reading
             * permits evaluation. */
    }
    requirement <'SR-006'> DetectElementFault {
        subject system : TemperatureMonitor;
        doc /* With the probe powered and the data link intact, opening or shorting the sensing
             * element shall produce a probe fault reply and a visible sensor-fault indication
             * within {{= Monitor::elementFaultResponseLimit}} of injection. The display shall
             * retain any active over-temperature alarm until a fresh valid reading permits
             * evaluation. */
    }

    connection alarmNeedTrace : Derivation {
        end :>> Derivation::originalRequirement ::> VisibleAlarm;
        end :>> Derivation::derivedRequirements ::> AlarmResponse;
    }
    connection measurementRangeTrace : Derivation {
        end :>> Derivation::originalRequirement ::> CredibleTemperature;
        end :>> Derivation::derivedRequirements ::> MeasurementRange;
    }
    connection measurementAccuracyTrace : Derivation {
        end :>> Derivation::originalRequirement ::> CredibleTemperature;
        end :>> Derivation::derivedRequirements ::> MeasurementAccuracy;
    }
    connection probePowerTrace : Derivation {
        end :>> Derivation::originalRequirement ::> ServiceableProbe;
        end :>> Derivation::derivedRequirements ::> SingleCableProbePower;
    }
    connection probePowerLossTrace : Derivation {
        end :>> Derivation::originalRequirement ::> ServiceableProbe;
        end :>> Derivation::derivedRequirements ::> DetectPowerLoss;
    }
    connection elementFaultTrace : Derivation {
        end :>> Derivation::originalRequirement ::> ServiceableProbe;
        end :>> Derivation::derivedRequirements ::> DetectElementFault;
    }

    satisfy AlarmResponse by monitor;
    satisfy MeasurementRange by monitor;
    satisfy MeasurementAccuracy by monitor;
    satisfy SingleCableProbePower by monitor;
    satisfy DetectPowerLoss by monitor;
    satisfy DetectElementFault by monitor;

    allocate MeasurementAccuracy to monitor.probe.tip;
    allocate MeasurementAccuracy to monitor.probe.frontEnd;
    allocate MeasurementAccuracy to monitor.probe.controller;
    allocate MeasurementAccuracy to monitor.display;
    allocate SingleCableProbePower to monitor.probe.regulator;
    allocate SingleCableProbePower to monitor.probe.frontEnd;
    allocate SingleCableProbePower to monitor.probe.controller;
    allocate SingleCableProbePower to monitor.probe.transceiver;
    allocate DetectElementFault to monitor.probe.frontEnd;
    allocate DetectElementFault to monitor.probe.controller;
    allocate DetectElementFault to monitor.display;

    verification <'VT-001'> measureAlarmLatency {
        subject system : TemperatureMonitor;
        objective { verify AlarmResponse; }
        doc /* Observe the elapsed time between a threshold crossing and the visible alarm. */
    }
    verification <'VT-002'> verifyRangeAndAccuracy {
        subject system : TemperatureMonitor;
        objective {
            verify MeasurementRange;
            verify MeasurementAccuracy;
        }
        doc /* Compare stabilized readings with a calibrated reference at both endpoints and an interior point. */
    }
    verification <'VT-003'> verifyProbePower {
        subject system : TemperatureMonitor;
        objective { verify SingleCableProbePower; }
        doc /* Check the installed feed, minimum and maximum input voltages, and startup and running current. */
    }
    verification <'VT-004'> verifyProbePowerLoss {
        subject system : TemperatureMonitor;
        objective { verify DetectPowerLoss; }
        doc /* Interrupt only the probe feed, observe the fault deadline and retained alarm, then restore power. */
    }
    verification <'VT-005'> verifyOpenAndShort {
        subject system : TemperatureMonitor;
        objective { verify DetectElementFault; }
        doc /* Inject an open and a short at the element input. Observe the fault reply, retained
             * alarm, and recovery while probe power and the data link remain available. */
    }
}
