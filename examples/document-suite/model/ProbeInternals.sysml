package ProbeInternals {
    enum def ElementCondition {
        enum valid;
        enum openCircuit;
        enum shortCircuit;
    }

    item def ConvertedSample {
        attribute condition : ElementCondition;
        attribute rawCode : ScalarValues::Integer;
    }

    item def Excitation;
    item def ElementResponse;
    item def RegulatedPower;

    port def ElementInterface {
        out item excitation : Excitation;
        in item response : ElementResponse;
    }

    port def SampleOutput {
        out item sample : ConvertedSample;
    }

    port def RailOutput {
        out item supply : RegulatedPower;
    }

    part def SensingTip {
        port excitation : ~ElementInterface;
    }

    part def MeasurementElectronics {
        port element : ElementInterface;
        port conversion : SampleOutput;
        port power : ~RailOutput;
    }

    part def Controller {
        port sample : ~SampleOutput;
        port protocol : Monitor::TemperatureSignal;
        port power : ~RailOutput;
    }

    part def Transceiver {
        port logic : ~Monitor::TemperatureSignal;
        port cable : Monitor::TemperatureSignal;
        port power : ~RailOutput;
    }

    part def Regulator {
        port feed : ~MeasurementInterface::ProbePower;
        port rail : RailOutput;
    }
}
