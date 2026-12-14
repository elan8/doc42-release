The display supplies nominal {{= MeasurementInterface::nominalProbeVoltage}} DC on
W4 and W5. Use these electrical limits, with both voltage readings referenced to
the corresponding supply return contact:

| Interface point | Limit |
| --- | --- |
| Display output, J1-4 to J1-5 | {{= MeasurementInterface::minimumFeedVoltage}} through {{= MeasurementInterface::maximumFeedVoltage}} |
| Total cable and contact drop at maximum load | At most {{= MeasurementInterface::cableDropLimit}} |
| Probe input, J2-4 to J2-5 | {{= MeasurementInterface::minimumProbeVoltage}} through {{= MeasurementInterface::maximumProbeVoltage}}, inclusive |
| Probe current at J2, including startup | At most {{= MeasurementInterface::maximumProbeCurrent}} |

Measure the two voltages under load. At minimum display output, the drop allowance
leaves the minimum acceptable probe input. The display must remain powered if the
probe feed is interrupted.

D+ and D− form the twisted, half-duplex differential data pair. W3 is the signal
reference conductor. W5 is the DC supply return. The shield drain bonds to the
display shell and is isolated at the probe. Use neither the drain nor the signal
reference as the DC load-current return.
