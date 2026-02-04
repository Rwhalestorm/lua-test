# Lua Test Project

A collection of Lua test scripts demonstrating LuaJIT FFI, SDL2, and OpenGL shader rendering on Windows.

## Quick Start

See [SETUP.md](SETUP.md) for complete installation instructions.

### Prerequisites

- Windows 10/11
- PowerShell 5.1+
- [Scoop](https://scoop.sh) package manager

### Install

```powershell
# Install Lua and LuaJIT
scoop install lua luajit

# For graphics tests (optional)
scoop bucket add extras
scoop install sdl2

# For shader test - download GLEW
Invoke-WebRequest -Uri "https://github.com/nigels-com/glew/releases/download/glew-2.2.0/glew-2.2.0-win32.zip" -OutFile "$env:TEMP\glew.zip"
Expand-Archive -Path "$env:TEMP\glew.zip" -DestinationPath "$env:USERPROFILE\scoop\apps" -Force
```

## Test Scripts

| Script | Command | Description |
|--------|---------|-------------|
| `hello.lua` | `lua hello.lua` | Basic Lua features |
| `ffi_test.lua` | `luajit ffi_test.lua` | FFI - calling C functions |
| `sdl2_test.lua` | `luajit sdl2_test.lua` | SDL2 red window |
| `shader_test.lua` | `luajit shader_test.lua` | OpenGL animated shader |
| `mouse_shader_test.lua` | `luajit mouse_shader_test.lua` | Mouse-reactive shader (SDL2 input) |

## License

MIT
