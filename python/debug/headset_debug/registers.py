from enum import IntEnum

class Register(IntEnum):
    BUILD_ID = 0x00
    PROTOCOL_VERSION = 0x01
    SCRATCH = 0x02
    STATUS = 0x03
    CONFIG = 0x04

WRITABLE_REGISTERS = (
    Register.SCRATCH,
    Register.CONFIG,
)