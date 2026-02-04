-- ffi_test.lua - Test LuaJIT FFI library by calling C functions
-- Run with: luajit ffi_test.lua
-- NOTE: This requires LuaJIT, not standard Lua

local ffi = require("ffi")

print("=== LuaJIT FFI Test ===")
print("")

-- Define C functions from the Windows C runtime (msvcrt)
-- These are standard C library functions available on Windows
ffi.cdef[[
    // Math functions
    double sqrt(double x);
    double pow(double x, double y);
    double sin(double x);
    double cos(double x);
    double floor(double x);
    double ceil(double x);
    
    // String functions
    int strlen(const char *s);
    int strcmp(const char *s1, const char *s2);
    
    // Memory functions
    void *malloc(size_t size);
    void free(void *ptr);
    void *memset(void *s, int c, size_t n);
    
    // Time functions
    typedef long time_t;
    time_t time(time_t *t);
    
    // Windows MessageBox (optional demo)
    int MessageBoxA(void *hWnd, const char *lpText, const char *lpCaption, unsigned int uType);
]]

-- ============================================
-- Test 1: Math Functions
-- ============================================
print("1. Math Functions (from C library)")
print("-----------------------------------")

local num = 16.0
print(string.format("   sqrt(%.1f) = %.4f", num, ffi.C.sqrt(num)))

local base, exp = 2.0, 10.0
print(string.format("   pow(%.1f, %.1f) = %.1f", base, exp, ffi.C.pow(base, exp)))

local angle = 3.14159 / 4  -- 45 degrees
print(string.format("   sin(π/4) = %.4f", ffi.C.sin(angle)))
print(string.format("   cos(π/4) = %.4f", ffi.C.cos(angle)))

print(string.format("   floor(3.7) = %.1f", ffi.C.floor(3.7)))
print(string.format("   ceil(3.2) = %.1f", ffi.C.ceil(3.2)))
print("")

-- ============================================
-- Test 2: String Functions
-- ============================================
print("2. String Functions (from C library)")
print("------------------------------------")

local str1 = "Hello, FFI!"
local str2 = "Hello, FFI!"
local str3 = "Goodbye!"

print(string.format("   strlen(\"%s\") = %d", str1, ffi.C.strlen(str1)))
print(string.format("   strcmp(\"%s\", \"%s\") = %d (0 means equal)", str1, str2, ffi.C.strcmp(str1, str2)))
print(string.format("   strcmp(\"%s\", \"%s\") = %d (non-zero means different)", str1, str3, ffi.C.strcmp(str1, str3)))
print("")

-- ============================================
-- Test 3: Memory Allocation
-- ============================================
print("3. Memory Functions (malloc/free)")
print("----------------------------------")

-- Allocate 100 bytes
local size = 100
local ptr = ffi.C.malloc(size)
if ptr ~= nil then
    print(string.format("   Allocated %d bytes at address: %s", size, tostring(ptr)))
    
    -- Fill memory with zeros using memset
    ffi.C.memset(ptr, 0, size)
    print("   Memory zeroed with memset()")
    
    -- Free the memory
    ffi.C.free(ptr)
    print("   Memory freed successfully")
else
    print("   ERROR: malloc failed!")
end
print("")

-- ============================================
-- Test 4: Time Function
-- ============================================
print("4. Time Function")
print("----------------")

local current_time = ffi.C.time(nil)
print(string.format("   Current Unix timestamp: %d", tonumber(current_time)))
print("")

-- ============================================
-- Test 5: Using FFI to Create C Data Types
-- ============================================
print("5. FFI C Data Types")
print("-------------------")

-- Create a C int
local c_int = ffi.new("int", 42)
print(string.format("   C int value: %d", tonumber(c_int)))

-- Create a C double
local c_double = ffi.new("double", 3.14159)
print(string.format("   C double value: %.5f", tonumber(c_double)))

-- Create a C array
local c_array = ffi.new("int[5]", {10, 20, 30, 40, 50})
print("   C int array: ", c_array[0], c_array[1], c_array[2], c_array[3], c_array[4])

-- Create a C struct
ffi.cdef[[
    typedef struct {
        int x;
        int y;
        const char *name;
    } Point;
]]

local point = ffi.new("Point", {100, 200, "MyPoint"})
print(string.format("   C struct Point: x=%d, y=%d, name=%s", point.x, point.y, ffi.string(point.name)))
print("")

-- ============================================
-- Optional: Windows MessageBox Demo
-- ============================================
print("6. Windows API Demo (MessageBox)")
print("---------------------------------")
print("   Uncomment the code below to show a Windows message box!")
print("")

-- Uncomment these lines to display a Windows MessageBox:
-- local MB_OK = 0
-- local MB_ICONINFORMATION = 0x40
-- ffi.C.MessageBoxA(nil, "Hello from LuaJIT FFI!", "FFI Test", MB_OK + MB_ICONINFORMATION)

print("=== All FFI Tests Passed! ===")
print("")
print("You can now call C functions directly from Lua using LuaJIT FFI.")
print("This is useful for:")
print("  - High-performance code")
print("  - Interfacing with C libraries")
print("  - Calling Windows/OS APIs")
print("  - Working with binary data structures")
