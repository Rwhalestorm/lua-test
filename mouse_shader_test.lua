-- mouse_shader_test.lua - Mouse-Reactive OpenGL Shader with SDL2 and LuaJIT FFI
-- Run with: luajit mouse_shader_test.lua
-- The shader effect follows your mouse cursor position!

local ffi = require("ffi")

-- ============================================
-- Load Libraries
-- ============================================

local sdl_path = os.getenv("USERPROFILE") .. "\\scoop\\apps\\sdl2\\current\\lib\\SDL2.dll"
local glew_path = os.getenv("USERPROFILE") .. "\\scoop\\apps\\glew-2.2.0\\bin\\Release\\x64\\glew32.dll"

local sdl = ffi.load(sdl_path)
local glew = ffi.load(glew_path)
local gl = ffi.load("opengl32")

-- ============================================
-- Constants
-- ============================================

-- SDL Constants
local SDL_INIT_VIDEO = 0x00000020
local SDL_WINDOW_SHOWN = 0x00000004
local SDL_WINDOW_OPENGL = 0x00000002
local SDL_QUIT = 0x100
local SDL_KEYDOWN = 0x300
local SDL_MOUSEMOTION = 0x400
local SDL_MOUSEBUTTONDOWN = 0x401
local SDL_WINDOWPOS_CENTERED = 0x2FFF0000
local SDLK_ESCAPE = 27

-- OpenGL Constants
local GL_FALSE = 0
local GL_TRUE = 1
local GL_COLOR_BUFFER_BIT = 0x00004000
local GL_FLOAT = 0x1406
local GL_TRIANGLES = 0x0004
local GL_FRAGMENT_SHADER = 0x8B30
local GL_VERTEX_SHADER = 0x8B31
local GL_COMPILE_STATUS = 0x8B81
local GL_LINK_STATUS = 0x8B82
local GL_ARRAY_BUFFER = 0x8892
local GL_STATIC_DRAW = 0x88E4

-- SDL GL Attributes
local SDL_GL_CONTEXT_MAJOR_VERSION = 17
local SDL_GL_CONTEXT_MINOR_VERSION = 18
local SDL_GL_CONTEXT_PROFILE_MASK = 21
local SDL_GL_CONTEXT_PROFILE_CORE = 0x0001
local SDL_GL_DOUBLEBUFFER = 5

-- Window dimensions
local WINDOW_WIDTH = 500
local WINDOW_HEIGHT = 500

-- ============================================
-- FFI Declarations
-- ============================================

ffi.cdef[[
    // Basic types
    typedef uint32_t Uint32;
    typedef uint8_t Uint8;
    typedef int32_t Sint32;
    typedef uint16_t Uint16;
    typedef unsigned int GLenum;
    typedef unsigned int GLbitfield;
    typedef int GLint;
    typedef int GLsizei;
    typedef unsigned int GLuint;
    typedef char GLchar;
    typedef float GLfloat;
    typedef uint8_t GLboolean;
    typedef void GLvoid;
    typedef ptrdiff_t GLsizeiptr;
    
    // SDL Functions
    int SDL_Init(Uint32 flags);
    void SDL_Quit(void);
    const char* SDL_GetError(void);
    int SDL_GL_SetAttribute(int attr, int value);
    void SDL_GL_SwapWindow(void* window);
    void* SDL_GL_CreateContext(void* window);
    void SDL_GL_DeleteContext(void* context);
    
    typedef struct SDL_Window SDL_Window;
    SDL_Window* SDL_CreateWindow(const char* title, int x, int y, int w, int h, Uint32 flags);
    void SDL_DestroyWindow(SDL_Window* window);
    
    // Keyboard event
    typedef struct SDL_Keysym {
        int scancode;
        int sym;
        Uint16 mod;
        Uint32 unused;
    } SDL_Keysym;
    
    typedef struct SDL_KeyboardEvent {
        Uint32 type;
        Uint32 timestamp;
        Uint32 windowID;
        Uint8 state;
        Uint8 repeat;
        Uint8 padding2;
        Uint8 padding3;
        SDL_Keysym keysym;
    } SDL_KeyboardEvent;
    
    // Mouse motion event
    typedef struct SDL_MouseMotionEvent {
        Uint32 type;
        Uint32 timestamp;
        Uint32 windowID;
        Uint32 which;
        Uint32 state;
        Sint32 x;
        Sint32 y;
        Sint32 xrel;
        Sint32 yrel;
    } SDL_MouseMotionEvent;
    
    // Mouse button event
    typedef struct SDL_MouseButtonEvent {
        Uint32 type;
        Uint32 timestamp;
        Uint32 windowID;
        Uint32 which;
        Uint8 button;
        Uint8 state;
        Uint8 clicks;
        Uint8 padding1;
        Sint32 x;
        Sint32 y;
    } SDL_MouseButtonEvent;
    
    // Event union
    typedef union SDL_Event {
        Uint32 type;
        SDL_KeyboardEvent key;
        SDL_MouseMotionEvent motion;
        SDL_MouseButtonEvent button;
        Uint8 padding[56];
    } SDL_Event;
    
    int SDL_PollEvent(SDL_Event* event);
    void SDL_Delay(Uint32 ms);
    Uint32 SDL_GetTicks(void);
    
    // GLEW Functions
    GLenum glewInit(void);
    
    // OpenGL 1.x Functions (from opengl32.dll)
    void glViewport(GLint x, GLint y, GLsizei width, GLsizei height);
    void glClearColor(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha);
    void glClear(GLbitfield mask);
    const char* glGetString(GLenum name);
    GLenum glGetError(void);
]]

print("=== Mouse-Reactive Shader Test ===")
print("")

-- ============================================
-- Initialize SDL with OpenGL
-- ============================================

print("Initializing SDL2 with OpenGL support...")
if sdl.SDL_Init(SDL_INIT_VIDEO) < 0 then
    print("ERROR: Failed to initialize SDL2!")
    print("SDL Error: " .. ffi.string(sdl.SDL_GetError()))
    os.exit(1)
end

-- Set OpenGL attributes for core profile 3.3
sdl.SDL_GL_SetAttribute(SDL_GL_CONTEXT_MAJOR_VERSION, 3)
sdl.SDL_GL_SetAttribute(SDL_GL_CONTEXT_MINOR_VERSION, 3)
sdl.SDL_GL_SetAttribute(SDL_GL_CONTEXT_PROFILE_MASK, SDL_GL_CONTEXT_PROFILE_CORE)
sdl.SDL_GL_SetAttribute(SDL_GL_DOUBLEBUFFER, 1)

print("SDL2 initialized!")

-- ============================================
-- Create Window
-- ============================================

print("Creating " .. WINDOW_WIDTH .. "x" .. WINDOW_HEIGHT .. " OpenGL window...")
local window = sdl.SDL_CreateWindow(
    "Mouse-Reactive Shader - Move your mouse! (Press ESC to exit)",
    SDL_WINDOWPOS_CENTERED,
    SDL_WINDOWPOS_CENTERED,
    WINDOW_WIDTH, WINDOW_HEIGHT,
    bit.bor(SDL_WINDOW_SHOWN, SDL_WINDOW_OPENGL)
)

if window == nil then
    print("ERROR: Failed to create window!")
    print("SDL Error: " .. ffi.string(sdl.SDL_GetError()))
    sdl.SDL_Quit()
    os.exit(1)
end
print("Window created!")

-- ============================================
-- Create OpenGL Context
-- ============================================

print("Creating OpenGL context...")
local gl_context = sdl.SDL_GL_CreateContext(window)
if gl_context == nil then
    print("ERROR: Failed to create OpenGL context!")
    print("SDL Error: " .. ffi.string(sdl.SDL_GetError()))
    sdl.SDL_DestroyWindow(window)
    sdl.SDL_Quit()
    os.exit(1)
end
print("OpenGL context created!")

-- ============================================
-- Initialize GLEW
-- ============================================

print("Initializing GLEW...")
local glew_error = glew.glewInit()
if glew_error ~= 0 then
    print("ERROR: Failed to initialize GLEW! Error code: " .. glew_error)
    sdl.SDL_GL_DeleteContext(gl_context)
    sdl.SDL_DestroyWindow(window)
    sdl.SDL_Quit()
    os.exit(1)
end
print("GLEW initialized!")

-- ============================================
-- Get OpenGL Function Pointers via wglGetProcAddress
-- ============================================

-- Declare function pointer types
ffi.cdef[[
    // wglGetProcAddress to get modern OpenGL functions
    typedef void* (*PROC)(void);
    void* wglGetProcAddress(const char* name);
    
    // Function pointer types for modern OpenGL
    typedef GLuint (*PFNGLCREATESHADERPROC)(GLenum shaderType);
    typedef void (*PFNGLSHADERSOURCEPROC)(GLuint shader, GLsizei count, const GLchar** string, const GLint* length);
    typedef void (*PFNGLCOMPILESHADERPROC)(GLuint shader);
    typedef void (*PFNGLGETSHADERIVPROC)(GLuint shader, GLenum pname, GLint* params);
    typedef void (*PFNGLGETSHADERINFOLOGPROC)(GLuint shader, GLsizei maxLength, GLsizei* length, GLchar* infoLog);
    typedef void (*PFNGLDELETESHADERPROC)(GLuint shader);
    
    typedef GLuint (*PFNGLCREATEPROGRAMPROC)(void);
    typedef void (*PFNGLATTACHSHADERPROC)(GLuint program, GLuint shader);
    typedef void (*PFNGLLINKPROGRAMPROC)(GLuint program);
    typedef void (*PFNGLGETPROGRAMIVPROC)(GLuint program, GLenum pname, GLint* params);
    typedef void (*PFNGLGETPROGRAMINFOLOGPROC)(GLuint program, GLsizei maxLength, GLsizei* length, GLchar* infoLog);
    typedef void (*PFNGLUSEPROGRAMPROC)(GLuint program);
    typedef void (*PFNGLDELETEPROGRAMPROC)(GLuint program);
    
    typedef GLint (*PFNGLGETUNIFORMLOCATIONPROC)(GLuint program, const GLchar* name);
    typedef void (*PFNGLUNIFORM1FPROC)(GLint location, GLfloat v0);
    typedef void (*PFNGLUNIFORM2FPROC)(GLint location, GLfloat v0, GLfloat v1);
    
    typedef void (*PFNGLGENVERTEXARRAYSPROC)(GLsizei n, GLuint* arrays);
    typedef void (*PFNGLBINDVERTEXARRAYPROC)(GLuint array);
    typedef void (*PFNGLDELETEVERTEXARRAYSPROC)(GLsizei n, const GLuint* arrays);
    typedef void (*PFNGLGENBUFFERSPROC)(GLsizei n, GLuint* buffers);
    typedef void (*PFNGLBINDBUFFERPROC)(GLenum target, GLuint buffer);
    typedef void (*PFNGLBUFFERDATAPROC)(GLenum target, GLsizeiptr size, const GLvoid* data, GLenum usage);
    typedef void (*PFNGLDELETEBUFFERSPROC)(GLsizei n, const GLuint* buffers);
    typedef void (*PFNGLVERTEXATTRIBPOINTERPROC)(GLuint index, GLint size, GLenum type, GLboolean normalized, GLsizei stride, const GLvoid* pointer);
    typedef void (*PFNGLENABLEVERTEXATTRIBARRAYPROC)(GLuint index);
    typedef void (*PFNGLDRAWARRAYSPROC)(GLenum mode, GLint first, GLsizei count);
]]

-- Helper to get OpenGL function
local function glGetProc(name, cast_type)
    local proc = gl.wglGetProcAddress(name)
    if proc == nil then
        print("Warning: Could not load " .. name)
        return nil
    end
    return ffi.cast(cast_type, proc)
end

print("Loading OpenGL functions...")

-- Load all modern OpenGL functions
local glCreateShader = glGetProc("glCreateShader", "PFNGLCREATESHADERPROC")
local glShaderSource = glGetProc("glShaderSource", "PFNGLSHADERSOURCEPROC")
local glCompileShader = glGetProc("glCompileShader", "PFNGLCOMPILESHADERPROC")
local glGetShaderiv = glGetProc("glGetShaderiv", "PFNGLGETSHADERIVPROC")
local glGetShaderInfoLog = glGetProc("glGetShaderInfoLog", "PFNGLGETSHADERINFOLOGPROC")
local glDeleteShader = glGetProc("glDeleteShader", "PFNGLDELETESHADERPROC")
local glCreateProgram = glGetProc("glCreateProgram", "PFNGLCREATEPROGRAMPROC")
local glAttachShader = glGetProc("glAttachShader", "PFNGLATTACHSHADERPROC")
local glLinkProgram = glGetProc("glLinkProgram", "PFNGLLINKPROGRAMPROC")
local glGetProgramiv = glGetProc("glGetProgramiv", "PFNGLGETPROGRAMIVPROC")
local glGetProgramInfoLog = glGetProc("glGetProgramInfoLog", "PFNGLGETPROGRAMINFOLOGPROC")
local glUseProgram = glGetProc("glUseProgram", "PFNGLUSEPROGRAMPROC")
local glDeleteProgram = glGetProc("glDeleteProgram", "PFNGLDELETEPROGRAMPROC")
local glGetUniformLocation = glGetProc("glGetUniformLocation", "PFNGLGETUNIFORMLOCATIONPROC")
local glUniform1f = glGetProc("glUniform1f", "PFNGLUNIFORM1FPROC")
local glUniform2f = glGetProc("glUniform2f", "PFNGLUNIFORM2FPROC")
local glGenVertexArrays = glGetProc("glGenVertexArrays", "PFNGLGENVERTEXARRAYSPROC")
local glBindVertexArray = glGetProc("glBindVertexArray", "PFNGLBINDVERTEXARRAYPROC")
local glDeleteVertexArrays = glGetProc("glDeleteVertexArrays", "PFNGLDELETEVERTEXARRAYSPROC")
local glGenBuffers = glGetProc("glGenBuffers", "PFNGLGENBUFFERSPROC")
local glBindBuffer = glGetProc("glBindBuffer", "PFNGLBINDBUFFERPROC")
local glBufferData = glGetProc("glBufferData", "PFNGLBUFFERDATAPROC")
local glDeleteBuffers = glGetProc("glDeleteBuffers", "PFNGLDELETEBUFFERSPROC")
local glVertexAttribPointer = glGetProc("glVertexAttribPointer", "PFNGLVERTEXATTRIBPOINTERPROC")
local glEnableVertexAttribArray = glGetProc("glEnableVertexAttribArray", "PFNGLENABLEVERTEXATTRIBARRAYPROC")
local glDrawArrays = glGetProc("glDrawArrays", "PFNGLDRAWARRAYSPROC")

print("OpenGL functions loaded!")

-- ============================================
-- Shader Source Code
-- ============================================

-- Vertex Shader: Simple pass-through
local vertex_shader_source = [[
#version 330 core
layout (location = 0) in vec2 aPos;

void main() {
    gl_Position = vec4(aPos, 0.0, 1.0);
}
]]

-- Fragment Shader: Mouse-reactive effect
local fragment_shader_source = [[
#version 330 core
out vec4 FragColor;

uniform float uTime;
uniform vec2 uResolution;
uniform vec2 uMouse;        // Mouse position (0-1 normalized)
uniform float uMouseClick;  // 1.0 if mouse button pressed, 0.0 otherwise

void main() {
    // Normalized pixel coordinates (0 to 1)
    vec2 uv = gl_FragCoord.xy / uResolution;
    
    // Distance from mouse cursor
    float dist = length(uv - uMouse);
    
    // Create a glowing circle around the mouse
    float glow = 0.15 / (dist + 0.05);
    glow = clamp(glow, 0.0, 1.0);
    
    // Ripple effect emanating from mouse position
    float ripple = sin(dist * 30.0 - uTime * 5.0) * 0.5 + 0.5;
    ripple *= smoothstep(0.5, 0.0, dist);  // Fade out with distance
    
    // Base color that shifts based on mouse position
    vec3 baseColor;
    baseColor.r = 0.5 + 0.5 * sin(uTime + uMouse.x * 6.28);
    baseColor.g = 0.5 + 0.5 * sin(uTime * 1.3 + uMouse.y * 6.28);
    baseColor.b = 0.5 + 0.5 * cos(uTime * 0.7 + (uMouse.x + uMouse.y) * 3.14);
    
    // Glow color (bright white/cyan near cursor)
    vec3 glowColor = vec3(0.4, 0.8, 1.0) * glow;
    
    // Ripple color
    vec3 rippleColor = baseColor * ripple * 0.5;
    
    // Background gradient based on position
    vec3 bgColor = vec3(uv.x * 0.2, uv.y * 0.1, 0.15);
    
    // Combine all effects
    vec3 finalColor = bgColor + rippleColor + glowColor;
    
    // Click effect: flash and expand when mouse button pressed
    if (uMouseClick > 0.5) {
        float clickWave = sin(dist * 50.0 - uTime * 20.0) * 0.5 + 0.5;
        clickWave *= smoothstep(0.8, 0.0, dist);
        finalColor += vec3(1.0, 0.8, 0.3) * clickWave * 0.5;
    }
    
    FragColor = vec4(finalColor, 1.0);
}
]]

-- ============================================
-- Helper Functions
-- ============================================

local function compile_shader(shader_type, source)
    local shader = glCreateShader(shader_type)
    local source_ptr = ffi.new("const GLchar*[1]", {source})
    local length = ffi.new("GLint[1]", {#source})
    glShaderSource(shader, 1, source_ptr, length)
    glCompileShader(shader)
    
    -- Check compilation status
    local status = ffi.new("GLint[1]")
    glGetShaderiv(shader, GL_COMPILE_STATUS, status)
    if status[0] == GL_FALSE then
        local log_length = ffi.new("GLint[1]")
        glGetShaderiv(shader, 0x8B84, log_length)  -- GL_INFO_LOG_LENGTH
        local log = ffi.new("GLchar[?]", log_length[0])
        glGetShaderInfoLog(shader, log_length[0], nil, log)
        print("Shader compilation error: " .. ffi.string(log))
        return nil
    end
    return shader
end

local function create_program(vertex_source, fragment_source)
    -- Compile shaders
    print("Compiling vertex shader...")
    local vertex_shader = compile_shader(GL_VERTEX_SHADER, vertex_source)
    if not vertex_shader then return nil end
    print("Vertex shader compiled!")
    
    print("Compiling fragment shader...")
    local fragment_shader = compile_shader(GL_FRAGMENT_SHADER, fragment_source)
    if not fragment_shader then
        glDeleteShader(vertex_shader)
        return nil
    end
    print("Fragment shader compiled!")
    
    -- Create and link program
    print("Linking shader program...")
    local program = glCreateProgram()
    glAttachShader(program, vertex_shader)
    glAttachShader(program, fragment_shader)
    glLinkProgram(program)
    
    -- Check link status
    local status = ffi.new("GLint[1]")
    glGetProgramiv(program, GL_LINK_STATUS, status)
    if status[0] == GL_FALSE then
        local log_length = ffi.new("GLint[1]")
        glGetProgramiv(program, 0x8B84, log_length)
        local log = ffi.new("GLchar[?]", log_length[0])
        glGetProgramInfoLog(program, log_length[0], nil, log)
        print("Program link error: " .. ffi.string(log))
        glDeleteShader(vertex_shader)
        glDeleteShader(fragment_shader)
        return nil
    end
    print("Shader program linked!")
    
    -- Clean up shaders (they're now part of the program)
    glDeleteShader(vertex_shader)
    glDeleteShader(fragment_shader)
    
    return program
end

-- ============================================
-- Create Shader Program
-- ============================================

local program = create_program(vertex_shader_source, fragment_shader_source)
if not program then
    print("ERROR: Failed to create shader program!")
    sdl.SDL_GL_DeleteContext(gl_context)
    sdl.SDL_DestroyWindow(window)
    sdl.SDL_Quit()
    os.exit(1)
end

-- Get uniform locations
local time_location = glGetUniformLocation(program, "uTime")
local resolution_location = glGetUniformLocation(program, "uResolution")
local mouse_location = glGetUniformLocation(program, "uMouse")
local mouse_click_location = glGetUniformLocation(program, "uMouseClick")

-- ============================================
-- Create Fullscreen Quad
-- ============================================

-- Two triangles covering the entire screen
local vertices = ffi.new("GLfloat[12]", {
    -1.0, -1.0,  -- Bottom-left
     1.0, -1.0,  -- Bottom-right
     1.0,  1.0,  -- Top-right
    -1.0, -1.0,  -- Bottom-left
     1.0,  1.0,  -- Top-right
    -1.0,  1.0   -- Top-left
})

-- Create VAO and VBO
local vao = ffi.new("GLuint[1]")
local vbo = ffi.new("GLuint[1]")

glGenVertexArrays(1, vao)
glGenBuffers(1, vbo)

glBindVertexArray(vao[0])

glBindBuffer(GL_ARRAY_BUFFER, vbo[0])
glBufferData(GL_ARRAY_BUFFER, ffi.sizeof(vertices), vertices, GL_STATIC_DRAW)

glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * ffi.sizeof("GLfloat"), nil)
glEnableVertexAttribArray(0)

glBindBuffer(GL_ARRAY_BUFFER, 0)
glBindVertexArray(0)

-- ============================================
-- Main Render Loop
-- ============================================

print("")
print("=== Rendering mouse-reactive shader ===")
print("Move your mouse around the window!")
print("Click to create ripple effects!")
print("Press ESC or close window to exit...")
print("")

gl.glViewport(0, 0, WINDOW_WIDTH, WINDOW_HEIGHT)
gl.glClearColor(0.0, 0.0, 0.0, 1.0)

local event = ffi.new("SDL_Event")
local running = true
local start_time = sdl.SDL_GetTicks()

-- Mouse state
local mouse_x = 0.5  -- Normalized (0-1)
local mouse_y = 0.5  -- Normalized (0-1)
local mouse_click = 0.0

while running do
    -- Poll events
    while sdl.SDL_PollEvent(event) ~= 0 do
        if event.type == SDL_QUIT then
            running = false
        elseif event.type == SDL_KEYDOWN then
            if event.key.keysym.sym == SDLK_ESCAPE then
                running = false
            end
        elseif event.type == SDL_MOUSEMOTION then
            -- Update mouse position (normalized 0-1, flip Y for OpenGL)
            mouse_x = event.motion.x / WINDOW_WIDTH
            mouse_y = 1.0 - (event.motion.y / WINDOW_HEIGHT)  -- Flip Y axis
        elseif event.type == SDL_MOUSEBUTTONDOWN then
            mouse_click = 1.0
        elseif event.type == 0x402 then  -- SDL_MOUSEBUTTONUP
            mouse_click = 0.0
        end
    end
    
    -- Calculate time
    local current_time = sdl.SDL_GetTicks()
    local elapsed = (current_time - start_time) / 1000.0  -- Convert to seconds
    
    -- Clear screen
    gl.glClear(GL_COLOR_BUFFER_BIT)
    
    -- Use shader program
    glUseProgram(program)
    
    -- Set uniforms
    glUniform1f(time_location, elapsed)
    glUniform2f(resolution_location, WINDOW_WIDTH, WINDOW_HEIGHT)
    glUniform2f(mouse_location, mouse_x, mouse_y)
    glUniform1f(mouse_click_location, mouse_click)
    
    -- Draw fullscreen quad
    glBindVertexArray(vao[0])
    glDrawArrays(GL_TRIANGLES, 0, 6)
    glBindVertexArray(0)
    
    -- Swap buffers
    sdl.SDL_GL_SwapWindow(window)
    
    -- Cap at ~60 FPS
    sdl.SDL_Delay(16)
end

-- ============================================
-- Cleanup
-- ============================================

print("Cleaning up...")
glDeleteVertexArrays(1, vao)
glDeleteBuffers(1, vbo)
glDeleteProgram(program)
sdl.SDL_GL_DeleteContext(gl_context)
sdl.SDL_DestroyWindow(window)
sdl.SDL_Quit()

print("Done! Mouse shader test completed successfully.")
