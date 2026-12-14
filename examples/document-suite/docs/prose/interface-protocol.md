The link uses 115,200 bit/s with eight data bits, no parity and one stop bit.

The frame is start byte (`0xA5`), type, transaction ID, payload length, payload and CRC.
Type, ID and length are one byte each. Length counts payload bytes. Apply
CRC-16/CCITT-FALSE from the type through the payload (`0x1021` polynomial, `0xFFFF` initial
value, no reflection, `0x0000` final XOR). Send the high CRC byte first.

Wait for 1 ms of idle before looking for a start byte. Use length to find the frame
end and await the next idle interval after a framing error. A valid reply at
21.3 °C with ID `0x2A` is
`A5 11 2A 03 D5 00 00 0A 96`.
