def encode_request(sequence, command, address, data=0):
    if not 0 <= sequence <= 255:
        raise ValueError("Sequence must fit in 8 bits")
    if command not in (0x01, 0x02):
        raise ValueError("Invalid command")
    if not 0 <= address <= 255:
        raise ValueError("Address must fit in 8 bits")
    if not 0 <= data <= 0xFFFFFFFF:
        raise ValueError("Data must fit in 32 bits")

    packet = bytes([0xA5, sequence, command, address])
    packet += data.to_bytes(4, "little")

    checksum = 0
    for byte in packet:
        checksum ^= byte

    return packet + bytes([checksum])


def decode_response(packet, expected_sequence, expected_address):
    if len(packet) != 9:
        raise ValueError("Response must contain 9 bytes")
    if packet[0] != 0x5A:
        raise ValueError("Invalid response sync")

    checksum = 0

    for byte in packet[:8]:
        checksum ^= byte

    if checksum != packet[8]:
        raise ValueError("Response checksum mismatch")
    if packet[1] != expected_sequence:
        raise ValueError("Response sequence mismatch")
    if packet[3] != expected_address:
        raise ValueError("Response address mismatch")

    status = packet[2]

    if status != 0:
        raise RuntimeError(f"FPGA returned error 0x{status:02X}")

    return int.from_bytes(packet[4:8], "little")
