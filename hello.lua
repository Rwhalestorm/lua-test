-- hello.lua - Test program to verify your Lua setup
-- Run with: lua hello.lua

print("Hello, World!")
print("Welcome to Lua programming!")
print("")

-- Variables
print("Here are some Lua basics:")
local x = 10
local name = "Lua Learner"
print("  - Variables: x = " .. x .. ", name = " .. name)

-- Math operations
local sum = x + 5
print("  - Math: " .. x .. " + 5 = " .. sum)

-- String concatenation
local greeting = "Hello, " .. name .. "!"
print("  - Strings: " .. greeting)
print("")

-- Loops
print("Loops work like this:")
for i = 1, 3 do
    print("  Count: " .. i)
end
print("")

-- Tables (Lua's arrays/dictionaries)
print("Tables (arrays/dictionaries):")
local fruits = {"apple", "banana", "orange"}
for index, fruit in ipairs(fruits) do
    print("  Fruit " .. index .. ": " .. fruit)
end
print("")

-- Functions
print("Functions work too!")
local function factorial(n)
    if n <= 1 then
        return 1
    else
        return n * factorial(n - 1)
    end
end
print("  Factorial of 5 = " .. factorial(5))
print("")

print("🎉 Your Lua environment is ready!")
