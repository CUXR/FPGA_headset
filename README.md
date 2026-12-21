# FPGA Headset

## 1. Floating-point reference renderer (Codex generated)

### 1.1 Coordinate conventions

The Python renderer is a deliberately modular, wireframe-only golden model for
a future FPGA graphics pipeline. It uses homogeneous column vectors and this
coordinate flow:

```text
local -> world -> camera -> clip -> NDC -> screen
      -> rasterized pixels -> framebuffer
```

World/camera coordinates use **+x right, +y up, +z forward**. NDC x and y span
`[-1, 1]`, while NDC z spans `[0, 1]`. Screen coordinates use a **top-left
origin**, +x right and +y down. The model uses float64 mathematics until the
integer viewport and Bresenham stages; it intentionally has no fixed-point
quantization, filling, depth buffering, lighting, or anti-aliasing.

### 1.2 Running the reference model

From `python/`, run `pytest -q` to verify every stage, or
`python render_cornell.py` to produce `python/output/cornell_wireframe.png`.

## 2. Hardware renderer

### 2.1 MatVecEngine

The Matrix Vector Engine is responsible for computing matrix multiplications. More specifically, it can produce a 4x1 Matrix x Vector in one cycle, or a 4x4 Matrix x Matrix in 4 cycles. This module is used in two places in the design to parallelize the rendering  pipeline. It is used in the Object Matrix Builder and the View Vertex Processor.

On it's own, this module takes in a 'static matrix' which is stored as a 4x4 array. The static matrix functions as the left operand. This module also takes in a vector, where vectors are consumed once a cycle and can be used as a stand-alone vector, or the individual columns of the right matrix. The input 'i_matrix_mode' is used to swap between Matrix x Vector mode and Matrix x Matrix mode (0 for vector mode, 1 for matrix mode). The static matrix and the vertex have their own ready/valid interface, so they don't have to be accepted on the same cycle. The input vector is only ready if a static matrix is being sent on the same cycle, or a static matrix is already loaded.

When in vector mode, vectors can be streamed through the engine pipeline with a 3-cycle latency and a throughput of one vector per cycle. In matrix mode, the engine accepts the four columns of the right matrix in order (with any number of idle cycles between them). With consecutive inputs and no stalls, it produces one matrix every four cycles with a latency of six cycles from the first column accepted to the output handshake.

The engine consists of a three-stage pipeline. Each pipeline stage supports backpressure.

- Stage 1: Store the input vector and load a new matrix if provided
- Stage 2: Multiply each matrix element by its corresponding vector component (16 parallel multiplications)
- Stage 3: Sum the four products in each row to produce one output component per row

Run these commands to test it:
```sh
source env/login.sh
lint MatVecEngine
sim MatVecEngine --list
sim MatVecEngine vector_multiply
regress MatVecEngine
```

### 2.2 Camera inverse

Yea so chat lowkey gave a genius idea to make the inverse module fast. The 
camera matrix that comes in only contains rotational and translational data.
For these cases, the inverse is just the following:

```math
A^{-1}=\begin{bmatrix}R & t \\ 0 & 1\end{bmatrix}^{-1}=\begin{bmatrix}R^{T} & -R^{T}t \\ 0 & 1\end{bmatrix}
```

Where R is a 3x3 sub-matrix (storing the rotational data) and t is a 3x1 
vector (storing the translational data).

This is genuenly so easy to do in hardware (compared to an actual inverse). The 
only element that requires computation is the $-R^\mathsf{T}t$ element. The 
module is pipeline in the following method:

- Stage 0: Input storing
- Stage 1: Multiply matrix element by vector component (3 multiplications, one per 
  vector element)
- Stage 2: Accumulate products
- Stage 3: Negate the accumulated sums (because there is a negative sign)
- Stage 4: Send the output

Run these commands to test it:
```sh
source env/login.sh
lint CameraInverse
sim CameraInverse --list
sim CameraInverse rotations
regress CameraInverse
```

### 2.3 Object Matrix Builder



## 3. FrameBuffer


## 4. HDMI Block


## 5. FIFOs


## 6. Some Little Bonus Extra Things
