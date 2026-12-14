package MeasurementInterface {
    private import ScalarValues::Integer;
    private import ScalarValues::Natural;
    private import ScalarValues::String;
    private import SI::A;
    private import SI::V;

    attribute nominalProbeVoltage : ISQ::ElectricPotentialValue = 24 [V];
    attribute minimumFeedVoltage : ISQ::ElectricPotentialValue = 22.8 [V];
    attribute maximumFeedVoltage : ISQ::ElectricPotentialValue = 25.2 [V];
    attribute cableDropLimit : ISQ::ElectricPotentialValue = 1.2 [V];
    attribute minimumProbeVoltage : ISQ::ElectricPotentialValue = 21.6 [V];
    attribute maximumProbeVoltage : ISQ::ElectricPotentialValue = 26.4 [V];
    attribute maximumProbeCurrent : ISQ::ElectricCurrentValue = 0.050 [A];

    item def ProbeDcFeed {
        attribute voltage : ISQ::ElectricPotentialValue;
        attribute current : ISQ::ElectricCurrentValue;
    }

    port def ProbePower {
        out item supply : ProbeDcFeed;
    }

    metadata def WireAssignment {
        attribute displayContact : String;
        attribute probeContact : String;
        attribute circuit : String;
    }

    part def Conductor;
    part def ShieldDrain;

    part def <'CAB-001'> MeasurementCable {
        doc /* One twisted data pair, an insulated signal reference, a DC supply pair and a shield drain. */
        part <'W1'> positive : Conductor {
            @WireAssignment { displayContact = "J1-1"; probeContact = "J2-1"; circuit = "Pair 1 / D+"; }
        }
        part <'W2'> negative : Conductor {
            @WireAssignment { displayContact = "J1-2"; probeContact = "J2-2"; circuit = "Pair 1 / D-"; }
        }
        part <'W3'> referenceWire : Conductor {
            @WireAssignment { displayContact = "J1-3"; probeContact = "J2-3"; circuit = "Signal reference"; }
        }
        part <'W4'> supplyWire : Conductor {
            @WireAssignment { displayContact = "J1-4"; probeContact = "J2-4"; circuit = "DC supply (+)"; }
        }
        part <'W5'> supplyReturn : Conductor {
            @WireAssignment { displayContact = "J1-5"; probeContact = "J2-5"; circuit = "DC supply return"; }
        }
        part <'D1'> drain : ShieldDrain {
            @WireAssignment { displayContact = "J1 shell"; probeContact = "Isolated"; circuit = "Shield drain"; }
        }
    }

    item def <'0x10'> ReadTemperature {
        attribute transactionId : Natural;
        doc /* Display to probe. Empty payload. Advance the unsigned transaction ID
             * modulo 256 on each poll. */
    }

    item def <'0x11'> TemperatureReading {
        attribute transactionId : Natural;
        attribute temperatureTenths : Integer;
        attribute quality : Natural;
        doc /* Probe to display. Echo the transaction ID. Send a signed little-endian
             * 16-bit value in tenths of a degree Celsius, then one quality byte.
             * 0 means valid and 1 means probe fault. Other values are reserved.
             * Use the temperature only with quality 0. */
    }

    item def FaultReading :> TemperatureReading {
        attribute :>> temperatureTenths = 0;
        attribute :>> quality = 1;
        doc /* Uses the TemperatureReading frame type. The temperature field carries a zero placeholder. */
    }
}
