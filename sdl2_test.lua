-- sdl2_test.lua - Test SDL2 with LuaJIT FFI
-- Run with: luajit sdl2_test.lua
-- Creates a 500x500 red window

local ffi = require("ffi")

-- Load SDL2 library
-- Adjust the path if SDL2.dll is in a different location
local sdl_path = os.getenv("USERPROFILE") .. "\\scoop\\apps\\sdl2\\current\\lib\\SDL2.dll"
local sdl = ffi.load(sdl_path)

-- SDL2 Constants
local SDL_INIT_VIDEO = 0x00000020
local SDL_WINDOW_SHOWN = 0x00000004
local SDL_QUIT = 0x100
local SDL_KEYDOWN = 0x300

-- SDL2 Function Declarations
ffi.cdef[[
    // Basic types
    typedef uint32_t Uint32;
    typedef uint8_t Uint8;
    typedef int32_t Sint32;
    typedef uint16_t Uint16;
    
    // SDL_Init and SDL_Quit
    int SDL_Init(Uint32 flags);
    void SDL_Quit(void);
    const char* SDL_GetError(void);
    
    // Window functions
    typedef struct SDL_Window SDL_Window;
    SDL_Window* SDL_CreateWindow(const char* title, int x, int y, int w, int h, Uint32 flags);
    void SDL_DestroyWindow(SDL_Window* window);
    
    // Renderer functions
    typedef struct SDL_Renderer SDL_Renderer;
    SDL_Renderer* SDL_CreateRenderer(SDL_Window* window, int index, Uint32 flags);
    void SDL_DestroyRenderer(SDL_Renderer* renderer);
    int SDL_SetRenderDrawColor(SDL_Renderer* renderer, Uint8 r, Uint8 g, Uint8 b, Uint8 a);
    int SDL_RenderClear(SDL_Renderer* renderer);
    void SDL_RenderPresent(SDL_Renderer* renderer);
    
    // Event handling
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
    
    typedef union SDL_Event {
        Uint32 type;
        SDL_KeyboardEvent key;
        Uint8 padding[56];
    } SDL_Event;
    
    int SDL_PollEvent(SDL_Event* event);
    void SDL_Delay(Uint32 ms);
]]

-- Window position constants
local SDL_WINDOWPOS_CENTERED = 0x2FFF0000

print("=== SDL2 Red Window Test ===")
print("")

-- Initialize SDL
print("Initializing SDL2...")
if sdl.SDL_Init(SDL_INIT_VIDEO) < 0 then
    print("ERROR: Failed to initialize SDL2!")
    print("SDL Error: " .. ffi.string(sdl.SDL_GetError()))
    os.exit(1)
end
print("SDL2 initialized successfully!")

-- Create window (500x500)
print("Creating 500x500 window...")
local window = sdl.SDL_CreateWindow(
    "SDL2 LuaJIT Test - Red Window (Press ESC or close to exit)",
    SDL_WINDOWPOS_CENTERED,
    SDL_WINDOWPOS_CENTERED,
    500,  -- width
    500,  -- height
    SDL_WINDOW_SHOWN
)

if window == nil then
    print("ERROR: Failed to create window!")
    print("SDL Error: " .. ffi.string(sdl.SDL_GetError()))
    sdl.SDL_Quit()
    os.exit(1)
end
print("Window created!")

-- Create renderer
print("Creating renderer...")
local renderer = sdl.SDL_CreateRenderer(window, -1, 0)
if renderer == nil then
    print("ERROR: Failed to create renderer!")
    print("SDL Error: " .. ffi.string(sdl.SDL_GetError()))
    sdl.SDL_DestroyWindow(window)
    sdl.SDL_Quit()
    os.exit(1)
end
print("Renderer created!")

-- Set draw color to RED (R=255, G=0, B=0, A=255)
sdl.SDL_SetRenderDrawColor(renderer, 255, 0, 0, 255)

-- Clear the window with red color
sdl.SDL_RenderClear(renderer)

-- Present the renderer (show the red window)
sdl.SDL_RenderPresent(renderer)

print("")
print("Window is now displaying RED!")
print("Press ESC or close the window to exit...")
print("")

-- Event loop
local event = ffi.new("SDL_Event")
local running = true
local SDLK_ESCAPE = 27

while running do
    -- Poll for events
    while sdl.SDL_PollEvent(event) ~= 0 do
        if event.type == SDL_QUIT then
            running = false
        elseif event.type == SDL_KEYDOWN then
            if event.key.keysym.sym == SDLK_ESCAPE then
                running = false
            end
        end
    end
    
    -- Small delay to prevent 100% CPU usage
    sdl.SDL_Delay(16)  -- ~60 FPS
end

-- Cleanup
print("Cleaning up...")
sdl.SDL_DestroyRenderer(renderer)
sdl.SDL_DestroyWindow(window)
sdl.SDL_Quit()

print("Done! SDL2 test completed successfully.")
