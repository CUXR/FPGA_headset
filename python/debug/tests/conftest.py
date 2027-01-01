# Chat taught me about conftest :)

import pytest

from headset_debug import DebugDevice


def pytest_addoption(parser):
    parser.addoption("--port", default=None)
    parser.addoption("--baud", type=int, default=1_000_000)


@pytest.fixture(scope="session")
def board(request):
    port = request.config.getoption("--port")
    baud = request.config.getoption("--baud")

    if port is None:
        pytest.skip("Hardware tests require --port")

    with DebugDevice(port, baudrate=baud) as device:
        yield device

