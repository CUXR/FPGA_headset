import argparse

import serial

from .device import DebugDevice
from .registers import Register

def parse_address(text):
    # Try as register name
    try:
        return Register[text.upper()].value
    except KeyError:
        pass

    # If fail, try as number
    try:
        address = int(text, 0)
    except ValueError:
        raise argparse.ArgumentTypeError(f"Unknown address: {text}") from None

    if not 0 <= address <= 255:
        raise argparse.ArgumentTypeError("Address needs to be between 0 and 255")

    return address

def parse_value(text):
    # Just make sure that the value is valid
    try:
        value = int(text, 0)
    except ValueError:
        raise argparse.ArgumentTypeError(f"Invalid write value: {text}") from None

    if not 0 <= value <= 0xFFFFFFFF:
        raise argparse.ArgumentTypeError("Value must be between 0 and 0xFFFFFFFF")

    return value

def main():
    parser = argparse.ArgumentParser(
        description="Read and write FPGA debug registers"
    )

    parser.add_argument("--port", required=True)
    parser.add_argument("--baud", type=int, default=1_000_000)

    commands = parser.add_subparsers(dest="command", required=True)

    read_parser = commands.add_parser("read", help="Read a register")
    read_parser.add_argument("address", type=parse_address)

    write_parser = commands.add_parser("write", help="Write a register")
    write_parser.add_argument("address", type=parse_address)
    write_parser.add_argument("value", type=parse_value)

    args = parser.parse_args()

    # Argument      # Example
    # args.port     # "COM5"
    # args.baud     # 1000000
    # args.command  # "write"
    # args.address  # 2
    # args.value    # 0x12345678

    try:
        with DebugDevice(port=args.port, baudrate=args.baud) as board:
            if args.command == "read":
                value = board.read(args.address)
                print(f"0x{value:08X}")
            elif args.command == "write":
                board.write(args.address, args.value)
                print(f"Wrote 0x{args.value:08X} to 0x{args.address:02X}")
    except (serial.SerialException, TimeoutError, ValueError, RuntimeError) as error:
        parser.exit(1, f"Error: {error}\n")



if __name__ == "__main__":
    main()