**VT-001 · Alarm response**

1. With the alarm clear, set the limit to 40 °C and stabilise the probe below
   the limit at 35 °C.
2. Apply the controlled rise towards 45 °C. Record the timestamp at which the adjacent
   reference sensor crosses 40 °C from below.
3. Record the first visible over-temperature alarm on the synchronised detector.
   Calculate the elapsed time between the two timestamps and retain the raw data.
4. If the probe reports a fault, the temperature trace is incomplete, or the time
   reference is lost, record the run as invalid and resolve the setup before repeating.

Apply the acceptance limit of {{= Monitor::alarmResponseLimit}}.

**VT-002 · Sensing range and accuracy**

1. Stabilise the sensing tip alongside the calibrated reference at
   {{= Monitor::minimumTemperature}}, 30 °C and {{= Monitor::maximumTemperature}}.
   Record the actual reference temperature and its uncertainty at each test point.
2. Record ten consecutive displayed samples and their reported quality at each point.
   Require valid readings at all three points. For each reading, compare the absolute
   error with {{= Monitor::maximumTemperatureError}}.

**VT-003 · Probe power**

1. With power off, check J1-to-J2 continuity and polarity on W4 and W5. Apply the
   maximum specified probe load at J2 and measure J1 and J2 voltages together.
   Compare the feed, probe input and round-trip drop with MON-ICD-001. Reconnect
   the probe and confirm normal polling with the installed cable.
2. Use a breakout harness that isolates the display feed while maintaining the data
   connections. Apply {{= MeasurementInterface::minimumProbeVoltage}} and then
   {{= MeasurementInterface::maximumProbeVoltage}} directly at the probe input.
   At each setting, power-cycle the probe, capture startup and steady-state current,
   and confirm a valid reading is received. The peak and steady-state current must
   each be at or below {{= MeasurementInterface::maximumProbeCurrent}}.

**VT-004 · Power interruption and recovery**

1. Establish an active over-temperature alarm. Open only the probe feed at the
   breakout while the display remains powered and the data conductors stay connected.
2. Record the last valid reply and first visible fault. Require a fault within
   {{= Monitor::sensorFaultLimit}} of that reply. Confirm the alarm stays asserted
   throughout the outage.
3. Lower the reference temperature below the configured limit while the probe is off.
   Restore probe power. Verify that only a fresh valid reading clears the fault and
   permits the display to clear the alarm.

**VT-005 · Open and shorted sensing element**

1. Connect the switched simulator at the sensing-element input. Establish a valid
   above-threshold reading and an active over-temperature alarm. Keep the probe's
   J2 supply and bus connected throughout the test.
2. Switch the element input open. Timestamp the switch transition, the first
   accepted reply with the expected transaction ID and `quality = 1`, and the first
   visible sensor-fault indication. Require both the fault reply and the indication
   within {{= Monitor::elementFaultResponseLimit}} of the switch transition. Confirm
   the alarm stays asserted and the display ignores the temperature placeholder.
3. Switch back to a valid below-threshold value. Confirm that a fresh reply with
   `quality = 0` clears the fault and lets the display clear the alarm.
4. Re-establish the above-threshold baseline and repeat with the element input
   shorted. Retain separate captures for the open and short trials.

**Decision rule**

For quantitative limits, pass when the uncertainty interval lies entirely within
the allowed range, fail when it lies entirely outside, and otherwise record an
inconclusive result. Record each functional observation separately. A case passes
only after all specified observations and quantitative checks pass.
