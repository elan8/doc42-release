The display polls every 100 ms and releases the pair at the end of each request.
The probe drives the pair only to reply, starting at least 2 ms after the request.
The display requires a complete reply within 40 ms of the request end and checks
type, length, CRC, transaction ID and quality.

The display shows a sensor fault at startup until it accepts a valid reading.

**Powered probe with an open or shorted element.** As modelled by
{{Monitor::ElementFaultExchange}}, once the probe detects either condition it
continues answering polls with a `0x11` frame, the matching transaction ID,
`quality = 1`, and a zero placeholder in the temperature field. The display
ignores that field and asserts the sensor fault on receipt of the first accepted
fault reply. SR-006 gives an overall limit of {{= Monitor::elementFaultResponseLimit}}
from fault injection to the reply and visible indication.

**Power interruption or unusable communications.** Power loss produces no reply.
After a missing, late, or invalid reply, the display keeps polling and shows a
sensor fault within {{= Monitor::sensorFaultLimit}} of its last valid reading.

In both cases the display retains an active over-temperature alarm. A fresh
valid reply clears the sensor fault and lets the display evaluate the alarm again.
