import math
import os
from pathlib import Path

try:
    project_root = Path(os.environ["PROJ_BASE"])
except KeyError:
    raise SystemExit("PROJ_BASE is not set. Source env/login.sh first.")

depth = 1024
fractional_bits = 10

values = [
    round(math.sin(k * math.pi / (2 * depth)) * (1 << fractional_bits))
    for k in range(depth)
]

output_path = project_root / "rtl/memory/init/quarter_sin.mem"
output_path.parent.mkdir(parents=True, exist_ok=True)
output_path.write_text(
    "".join(f"{value:03X}\n" for value in values), encoding="ascii"
)

print(f"Generated {len(values)} entries: {output_path}")

