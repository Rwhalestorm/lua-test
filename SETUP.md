# Lua Development Environment Setup (Windows)

This guide will help you set up a complete Lua development environment on Windows using VS Code.

## Prerequisites

- Windows 10/11
- PowerShell 5.1 or later
- Visual Studio Code

---

## Step 1: Install Scoop Package Manager

Scoop is a command-line installer for Windows that makes installing Lua simple.

Open **PowerShell** and run:

```powershell
# Allow script execution (required for Scoop)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Install Scoop
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
```

Verify Scoop is installed:

```powershell
scoop --version
```

---

## Step 2: Install Lua

With Scoop installed, getting Lua is one command:

```powershell
scoop install lua
```

Verify Lua is installed:

```powershell
lua -v
```

You should see output like `Lua 5.4.x` (or newer).

### Install LuaJIT (Optional but Recommended)

LuaJIT is a high-performance Lua runtime that includes the **FFI (Foreign Function Interface)** library for calling C functions directly from Lua:

```powershell
scoop install luajit
```

Verify LuaJIT is installed:

```powershell
luajit -v
```

You should see output like `LuaJIT 2.1.x`.

> **Note:** Use `lua` for standard Lua scripts and `luajit` for scripts that need FFI or better performance.

---

## Step 3: Install VS Code Extension

Install the **Lua** extension by sumneko for the best development experience:

1. Open VS Code
2. Press `Ctrl+Shift+X` to open Extensions
3. Search for `Lua` by sumneko
4. Click **Install**

**Extension ID:** `sumneko.lua`

This extension provides:
- ✅ Syntax highlighting
- ✅ IntelliSense / Autocompletion
- ✅ Error diagnostics
- ✅ Code formatting
- ✅ Go to definition
- ✅ Support for Lua 5.1 - 5.4 and LuaJIT

---

## Step 4: Run Your First Program

A test program `hello.lua` is included in this folder. Run it with:

```powershell
lua hello.lua
```

### Test LuaJIT FFI

If you installed LuaJIT, test the FFI library with:

```powershell
luajit ffi_test.lua
```

This demonstrates calling C functions (math, strings, memory allocation) directly from Lua.

Expected output:

```
Hello, World!
Welcome to Lua programming!

Here are some Lua basics:
  - Variables: x = 10, name = Lua Learner
  - Math: 10 + 5 = 15
  - Strings: Hello, Lua Learner!

Loops work like this:
  Count: 1
  Count: 2
  Count: 3

Tables (arrays/dictionaries):
  Fruit 1: apple
  Fruit 2: banana
  Fruit 3: orange

Functions work too!
  Factorial of 5 = 120

🎉 Your Lua environment is ready!
```

---

## Quick Reference

| Command | Description |
|---------|-------------|
| `lua script.lua` | Run a Lua script |
| `lua -i` | Start interactive Lua shell (REPL) |
| `lua -v` | Show Lua version |
| `lua -e "print('hi')"` | Execute Lua code inline |
| `luajit script.lua` | Run a script with LuaJIT (faster, has FFI) |
| `luajit -v` | Show LuaJIT version |

---

## Included Test Scripts

| Script | Runtime | Description |
|--------|---------|-------------|
| `hello.lua` | `lua` or `luajit` | Basic Lua features (variables, loops, tables, functions) |
| `ffi_test.lua` | `luajit` | FFI library demo - calling C functions from Lua |
| `sdl2_test.lua` | `luajit` | SDL2 window with red background |
| `shader_test.lua` | `luajit` | OpenGL animated fragment/vertex shader rendering |
| `mouse_shader_test.lua` | `luajit` | Mouse-reactive shader - SDL2 mouse input controls the effect |

---

## Optional: Additional Tools

### SDL2 (Graphics/Windowing)

For graphics, windowing, and game development with SDL2:

```powershell
# Add extras bucket (has SDL2)
scoop bucket add extras

# Install SDL2
scoop install sdl2
```

### GLEW (OpenGL Extensions)

For modern OpenGL shader rendering:

```powershell
# Download and extract GLEW
Invoke-WebRequest -Uri "https://github.com/nigels-com/glew/releases/download/glew-2.2.0/glew-2.2.0-win32.zip" -OutFile "$env:TEMP\glew.zip"
Expand-Archive -Path "$env:TEMP\glew.zip" -DestinationPath "$env:USERPROFILE\scoop\apps" -Force
```

### Test SDL2 and OpenGL Shaders

Once SDL2 and GLEW are installed, test them with:

```powershell
# Simple red window (SDL2)
luajit sdl2_test.lua

# Animated shader (SDL2 + OpenGL + GLEW)
luajit shader_test.lua
```

### LuaRocks (Package Manager)

If you need third-party libraries later:

```powershell
scoop install luarocks
```

### Lua Debug Extension

For debugging with breakpoints:

1. Search for `Lua Debug` by actboy168 in VS Code Extensions
2. Extension ID: `actboy168.lua-debug`

---

## Troubleshooting

### "lua is not recognized as a command"

Scoop should handle PATH automatically. If not:

1. Close and reopen your terminal
2. Or manually add Lua to PATH: `scoop reset lua`

### Multiple Lua Versions

Scoop installs the latest stable version. To see what's available:

```powershell
scoop search lua
```

### File Encoding Issues

Save your `.lua` files as **UTF-8** for best compatibility.

---

## Next Steps

- Explore the [Lua 5.4 Reference Manual](https://www.lua.org/manual/5.4/)
- Try [Learn Lua in Y Minutes](https://learnxinyminutes.com/docs/lua/)
- Build something fun! 🚀
