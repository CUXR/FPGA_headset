import pytest

from headset_debug import Register
from headset_debug.registers import WRITABLE_REGISTERS


def get_register_name(reg):
    return reg.name


@pytest.mark.parametrize("reg", list(Register), ids=get_register_name)
def test_register_read(board, reg):
    value = board.read(reg)
    assert 0 <= value <= 0xFFFFFFFF


@pytest.mark.parametrize("reg", WRITABLE_REGISTERS, ids=get_register_name)
def test_register_write(board, reg):
    original = board.read(reg)
    try:
        for pattern in (0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0x12345678):
            board.write(reg, pattern)
            actual = board.read(reg)
            assert actual == pattern, f"Expected {pattern:#010x}, got {actual:#010x}"
    finally:
        board.write(reg, original)
        restored = board.read(reg)
        assert restored == original, (
            f"Failed to restore {reg.name} to {original:#010x}, read {restored:#010x}"
        )
