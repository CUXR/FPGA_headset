# FPGA Headset

## 1. Floating-point reference renderer (Codex generated)

### 1.1 Coordinate conventions

The Python renderer is a deliberately modular, wireframe-only golden model for a future FPGA graphics pipeline. It uses homogeneous column vectors and this coordinate flow:

```text
local -> world -> camera -> clip -> normalized screen -> screen 
      -> rasterized pixels -> framebuffer
```

World/camera coordinates use **+x right, +y up, +z forward**. NDC x and y span `[-1, 1]`, while NDC z spans `[0, 1]`. Screen coordinates use a **top-left origin**, +x right and +y down. The model uses float64 mathematics until the integer viewport and Bresenham stages; it intentionally has no fixed-point quantization, filling, depth buffering, lighting, or anti-aliasing.

### 1.2 Running the reference model

Initial setup - requires python 3.12

```sh
source env/login.sh
renderer setup
renderer test -q
renderer render
```

Everyday use

```bash
renderer test -q
renderer test tests/test_clipper.py -q
renderer render
renderer python --version
renderer python -m pip check
renderer help
```

## 2. Hardware renderer

### 2.1 MatVecEngine

The `MatrixVectorEngine` is responsible for computing matrix multiplications. More specifically, it can produce a 4x1 Matrix x Vector in one cycle, or a 4x4 Matrix x Matrix in 4 cycles. This module is used in two places in the design to parallelize the rendering  pipeline. It is used in the Object Matrix Builder and the View Vertex Processor.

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

Yea so chat lowkey gave a genius idea to make the inverse module fast. The camera matrix that comes in only contains rotational and translational data. For these cases, the inverse is just the following:

```math
A^{-1}=\begin{bmatrix}R & t \\ 0 & 1\end{bmatrix}^{-1}=\begin{bmatrix}R^{T} & -R^{T}t \\ 0 & 1\end{bmatrix}
```

Where R is a 3x3 sub-matrix (storing the rotational data) and t is a 3x1 vector (storing the translational data).

This is genuenly so easy to do in hardware (compared to an actual inverse). The only element that requires computation is the $-R^\mathsf{T}t$ element. The module is pipeline in the following method:

- Stage 0: Input storing
- Stage 1: Multiply matrix element by vector component (3 multiplications, one per vector element)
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

The `ObjectMatrixBuilder` turns an object's position, rotation, and scale into one 4x4 transformation matrix. This matrix is used later in the pipeline (`View Vertex Processor`) to transform the object's vertices into world coordinates.

Builds the model matrix for each object:

```math
M = T \times R_z \times R_y \times R_x \times S
```

He module takes in an object ID, three translation values, three scale values, and precomputed sine/cosine values for each rotation axis. It doesn't calculate trigonometric functions.

It uses one `MatVecEngine` to build the matrix over four multiplications. The module has 6 states:

| State | Operation |
|  ---  |    ---    |
| `IDLE` | Wait for an object request      |
| `M1`   | Compute `T x Rz`                |
| `M2`   | Multiply the result by `Ry`     |
| `M3`   | Multiply the result by `Rx`     |
| `M4`   | Multiply the result by `S`      |
| `DONE` | Hold the matrix until accepted  |

This module uses ready/valid protocol for the input and output.

Run these commands to test it:
```sh
source env/login.sh
lint ObjectMatrixBuilder
sim ObjectMatrixBuilder --list
sim ObjectMatrixBuilder test_basic
regress ObjectMatrixBuilder
```

### 2.4 View Vertex Processor

The `ViewVertexProcessor` takes an object's local vertices and transforms them into clip coordinates, accounting for the objects transform, camera pose, and perspective projection. It transforms each vertex using:

```math
v_{\text{clip}} = P \times V \times O \times v_{\text{local}}
```

Where `O` is the object matrix, `V` is the camera's view matrix, and `P` is the perspective divide matrix. The module uses one `MatVecEngine` for matrix multiplication and vertex streaming. When a camera update is accepted, the module builds the camera's world transform:

```math
C = T \times R_z \times R_y \times R_x
```

`CameraInverse` converts this into the view matrix, `V`. The module then calculates and stores `PV = P x V`, which is reused across all objects within a frame. The projection is set to a 60 degree field of view, a 16:9 aspect ratio, a near plane of 0.1, and a far plane of 100. When an object is accepted, `PVO = PV x O` is calculated and loaded into the `MatVecEngine` static matrix. Once this is finished, vectors can be streamed through the module, each getting multiplied by the `PVO` matrix. Each result contains `(x, y, z, w)`.

This module uses ready/valid protocol for the inputs and output.

Run these commands to test it:
```sh
source env/login.sh
lint ViewVertexProcessor
sim ViewVertexProcessor --list
sim ViewVertexProcessor basic_projection
regress ViewVertexProcessor
```

### 2.5 Scene Memory

For early versions of this project, we decided to store the scene data in block RAM (BRAM). This was because our DDR3 only has one port (read or write), which will be under heavy stress by the `FrameBuffer`. And our initial testing scene is very small, so storing it on-chip does not take up a lot of area.

Our `SceneMemory` module has three ports accessing read-only memory: one for the objects, one for the vertices, and one for the edges. Each object record contains the location of the vertices and edges that make up the object, translation, scale, and rotation values, and a color. Each vertex entry contains the x, y, z data using 18-bit fixed-point values. Each edge entry contains two 3-bit indices representing two vertices of the object that make up an edge (we chose 3-bits because the most amount of vertices that an object can have is 8). Below is a table generated by chat that shows how our memory is laid out.

#### Object Table (ChatGPT)
| ID | Object | Vertex base | Vertex count | Edge base | Edge count | RGB565 |
|---:|---|---:|---:|---:|---:|---|
| 0 | Floor | 0 | 4 | 0 | 4 | `FFFF` |
| 1 | Ceiling | 4 | 4 | 4 | 4 | `FFFF` |
| 2 | Back wall | 8 | 4 | 8 | 4 | `FFFF` |
| 3 | Left wall | 12 | 4 | 12 | 4 | `F800` |
| 4 | Right wall | 16 | 4 | 16 | 4 | `07E0` |
| 5 | Short box | 20 | 8 | 20 | 12 | `FFFF` |
| 6 | Tall box | 20 | 8 | 20 | 12 | `FFFF` |

| ID | Translation X | Translation Y | Translation Z |
|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 |
| 1 | 0 | 0 | 0 |
| 2 | 0 | 0 | 0 |
| 3 | 0 | 0 | 0 |
| 4 | 0 | 0 | 0 |
| 5 | −0.75 | −1.4501953125 | 6.2001953125 |
| 6 | 0.75 | −0.849609375 | 6.7998046875 |

| ID | Scale X | Scale Y | Scale Z |
|---:|---:|---:|---:|
| 0 | 1 | 1 | 1 |
| 1 | 1 | 1 | 1 |
| 2 | 1 | 1 | 1 |
| 3 | 1 | 1 | 1 |
| 4 | 1 | 1 | 1 |
| 5 | 1.2001953125 | 1.099609375 | 1.150390625 |
| 6 | 0.900390625 | 2.2998046875 | 1 |

| ID | Sin X | Sin Y | Sin Z | Cos X | Cos Y | Cos Z |
|---:|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 0 | 1 | 1 | 1 |
| 2 | 0 | 0 | 0 | 1 | 1 | 1 |
| 3 | 0 | 0 | 0 | 1 | 1 | 1 |
| 4 | 0 | 0 | 0 | 1 | 1 | 1 |
| 5 | 0 | 0.2763671875 | 0 | 1 | 0.9609375 | 1 |
| 6 | 0 | −0.2177734375 | 0 | 1 | 0.9755859375 | 1 |

If it is unclear, each object table entry contains:
Vertex Base, Vertex Count, Edge Base, Edge Count, Translation, Scale, sin, cos, color

#### Vertex Table (ChatGPT)

| Address | Geometry | X | Y | Z |
|---:|---|---:|---:|---:|
| 0 | Floor | −2 | −2 | 4 |
| 1 | Floor | 2 | −2 | 4 |
| 2 | Floor | 2 | −2 | 8 |
| 3 | Floor | −2 | −2 | 8 |
| 4 | Ceiling | −2 | 2 | 4 |
| 5 | Ceiling | −2 | 2 | 8 |
| 6 | Ceiling | 2 | 2 | 8 |
| 7 | Ceiling | 2 | 2 | 4 |
| 8 | Back wall | −2 | −2 | 8 |
| 9 | Back wall | 2 | −2 | 8 |
| 10 | Back wall | 2 | 2 | 8 |
| 11 | Back wall | −2 | 2 | 8 |
| 12 | Left wall | −2 | −2 | 4 |
| 13 | Left wall | −2 | −2 | 8 |
| 14 | Left wall | −2 | 2 | 8 |
| 15 | Left wall | −2 | 2 | 4 |
| 16 | Right wall | 2 | −2 | 4 |
| 17 | Right wall | 2 | 2 | 4 |
| 18 | Right wall | 2 | 2 | 8 |
| 19 | Right wall | 2 | −2 | 8 |
| 20 | Shared cube | −0.5 | −0.5 | −0.5 |
| 21 | Shared cube | 0.5 | −0.5 | −0.5 |
| 22 | Shared cube | 0.5 | 0.5 | −0.5 |
| 23 | Shared cube | −0.5 | 0.5 | −0.5 |
| 24 | Shared cube | −0.5 | −0.5 | 0.5 |
| 25 | Shared cube | 0.5 | −0.5 | 0.5 |
| 26 | Shared cube | 0.5 | 0.5 | 0.5 |
| 27 | Shared cube | −0.5 | 0.5 | 0.5 |

#### Edge Table (ChatGPT)

| Edge address | Geometry | Stored vertex 1 | Stored vertex 2 | Resolved vertex addresses |
|---:|---|---:|---:|---|
| 0 | Floor | 0 | 1 | 0 → 1 |
| 1 | Floor | 1 | 2 | 1 → 2 |
| 2 | Floor | 2 | 3 | 2 → 3 |
| 3 | Floor | 3 | 0 | 3 → 0 |
| 4 | Ceiling | 0 | 1 | 4 → 5 |
| 5 | Ceiling | 1 | 2 | 5 → 6 |
| 6 | Ceiling | 2 | 3 | 6 → 7 |
| 7 | Ceiling | 3 | 0 | 7 → 4 |
| 8 | Back wall | 0 | 1 | 8 → 9 |
| 9 | Back wall | 1 | 2 | 9 → 10 |
| 10 | Back wall | 2 | 3 | 10 → 11 |
| 11 | Back wall | 3 | 0 | 11 → 8 |
| 12 | Left wall | 0 | 1 | 12 → 13 |
| 13 | Left wall | 1 | 2 | 13 → 14 |
| 14 | Left wall | 2 | 3 | 14 → 15 |
| 15 | Left wall | 3 | 0 | 15 → 12 |
| 16 | Right wall | 0 | 1 | 16 → 17 |
| 17 | Right wall | 1 | 2 | 17 → 18 |
| 18 | Right wall | 2 | 3 | 18 → 19 |
| 19 | Right wall | 3 | 0 | 19 → 16 |
| 20 | Shared cube | 0 | 1 | 20 → 21 |
| 21 | Shared cube | 1 | 2 | 21 → 22 |
| 22 | Shared cube | 2 | 3 | 22 → 23 |
| 23 | Shared cube | 3 | 0 | 23 → 20 |
| 24 | Shared cube | 4 | 5 | 24 → 25 |
| 25 | Shared cube | 5 | 6 | 25 → 26 |
| 26 | Shared cube | 6 | 7 | 26 → 27 |
| 27 | Shared cube | 7 | 4 | 27 → 24 |
| 28 | Shared cube | 0 | 4 | 20 → 24 |
| 29 | Shared cube | 1 | 5 | 21 → 25 |
| 30 | Shared cube | 2 | 6 | 22 → 26 |
| 31 | Shared cube | 3 | 7 | 23 → 27 |

### 2.6 Edge Assembler

After streaming the vertices through the `ViewVectorProcessor`, the individual vertices need to be collected and sorted into edges. This is because future modules in the pipeline need both endpoints of each edge. To fix this problem, the `EdgeAssembler` collects all vertices of an object and uses the information stored in the `SceneMemory` to output pairs of vertices.

This module uses ready/valid interface.

### 2.7 Scene Controller

The `SceneController` module handles the interfacing between the `SceneMemory`, `ObjectMatrixBuilder`, `ViewVectorProcessor`, and `EdgeAssembler`. Af the beginning of a frame, an object is requested from memory, and sent to the `ObjectMatrixBuilder` and `EdgeAssembler`. At the same time, camera data is accepted and send to the `ViewVectorProcessor` (The camera data is static right now, eventually, this will be connected to the HMU). The first object matrix and camera matrix are constructed in parallel. After the object matrix and camera matrix are complete, the object matrix is sent to the `ViewVectorProcessor` and the clip coordinates for the first object. At the same time, the next object matrix is computed by the `ObjectMatrixBuilder`. As the clip coordinates are completed, they are sent to the `EdgeAssembler` to be assembled into edges.

This process is done for all objects in the frame. Everything uses ready/valid protocol, backpressure is expected and functional.

### 2.8 Line Clipper

The `LineClipper` is the next module in the pipeline. I'm so tired of writing documentation but it basically just checks if any of the objects are outside of the screen frame. If they are, then the edge is trimmed to be fully within the frame. This module uses divider IP from AMD. It is very big area wise

The line clipper probably takes up half of the total area used. So big. This module was hellish to create. If we need to save on area later, look here.

### 2.9 Perspective Divide

The `PerspectiveDivide` module converts from clip coordinates to normalized device coordinates. It does this by doing:

```math
x_{\text{ndc}}=\frac{x_{\text{clip}}}{w_{\text{clip}}},\qquad
y_{\text{ndc}}=\frac{y_{\text{clip}}}{w_{\text{clip}}}
```

I highkey don't know why this works though. 

### 2.10 Viewport Transform

The `ViewportTransform` module is responsible for converting the normalized device coordinates into regular device coordinates. Right now, this is on a 720x1280 pixel screen. This is a pretty simple module. It does a offset addition, multiplication, and a rounding.

Uses ready/valid protocol.

### 2.11 Line Rasterizer

The `LineRasterizer` is the last module in the renderer pipeline. It takes the two ednpoints and generates the individual pixels connecting them. This module uses the Bresenham's line algorithm. More information can be found on this algorithm online. It is not resource intensive at all.

Again, uses ready/valid protocol. This module seems to be the bottle neck. It takes one cycle per output pixel, so if a line travels 300 pixels (not too uncommon) it will take 300 cycles to generate the line. 

### 2.12 Renderer Top

All modules are connected pretty intuitively inside of the top module. The only thing that is kinda crazy is the `o_pixel_eof` (end of file) generation placed at the end of the file. It waits until all of the lines have been submitted and each has either been discarded or had its final pixel accepted, then sends a EOF transaction signal (with ready/valid) until the next stage accepts it.
    
## 3. FrameBuffer

### 3.1 DDR3 Controller

### 3.2 Frame Writer

### 3.3 Frame Reader

### 3.4 Memory Arbiter

### 3.5 Frame Buffer

## 4. HDMI Block

## 5. FIFOs

### 5.1 Renderer FIFO

### 5.2 Display FIFO

## 6. Some Little Bonus Extra Things

### 6.1 Reset Syncronizer

### 6.2 CDC Handshake
