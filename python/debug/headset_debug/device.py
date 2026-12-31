import math
from time import monotonic

import serial

from .protocol import encode_request, decode_response

class DebugDevice:
    def __init__(self, port, baudrate=1_000_000, timeout=1.0):
        if not math.isfinite(timeout) or timeout <= 0:
            raise ValueError("Timeout must be finite and greater than zero")

        self._timeout = timeout
        self._sequence = 0

        self._uart = serial.Serial(
            port=port,
            baudrate=baudrate,
            bytesize=serial.EIGHTBITS,
            parity=serial.PARITY_NONE,
            stopbits=serial.STOPBITS_ONE,
            timeout=timeout,
            write_timeout=timeout,
            xonxoff=False,
            rtscts=False,
            dsrdtr=False,
        )

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_value, traceback):
        self.close()

    def read(self, address):
        return self._transaction(0x01, address, 0)

    def write(self, address, value):
        self._transaction(0x02, address, value)

    def close(self):
        self._uart.close()

    def _transaction(self, command, address, data=0):
        sequence = self._sequence
        request = encode_request(sequence, command, address, data)

        self._sequence = (sequence + 1) & 0xFF

        written = self._uart.write(request)

        if written != len(request):
            raise TimeoutError("Incomplete UART request write")

        response = self._read_response()

        return decode_response(response, sequence, address)

    def _read_response(self):
        response = self._uart.read(9)

        if len(response) != 9:
            raise TimeoutError(f"Expected 9 response bytes, received {len(response)}")

        return response