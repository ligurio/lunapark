--[[
SPDX-License-Identifier: ISC
Copyright (c) 2023-2026, Sergey Bronnikov.

Synopsis: bit.tobit(x)
]]

local luzer = require("luzer")
local test_lib = require("lib")

if test_lib.lua_version() ~= "LuaJIT" then
    print("Unsupported version.")
    os.exit(0)
end

local tobit = bit.tobit

-- LuaJIT documents the result as undefined for ±Inf, NaN and numbers
-- outside the range of ±2^51, see
-- https://bitop.luajit.org/semantics.html#undefined
local MAX_BITOP_INPUT = 2 ^ 51

local function TestOneInput(buf)
    local fdp = luzer.FuzzedDataProvider(buf)
    test_lib.random_misc_settings(fdp)
    local x
    if fdp:consume_boolean() then
        x = fdp:consume_integer(test_lib.MIN_INT, test_lib.MAX_INT)
    else
        x = fdp:consume_number(-MAX_BITOP_INPUT, MAX_BITOP_INPUT)
    end
    local res = tobit(x)
    assert(type(res) == "number")

    -- Idempotence.
    assert(tobit(res) == res)

    -- Integer result in 32-bit range.
    assert(math.floor(res) == res)
    assert(res >= test_lib.MIN_INT and res <= test_lib.MAX_INT)

    -- Already in range: identity after floor.
    if math.floor(x) == x
       and x >= test_lib.MIN_INT and x <= test_lib.MAX_INT then
        assert(res == x)
    end
end

local args = {
    artifact_prefix = "bitop_tobit_",
}
luzer.Fuzz(TestOneInput, nil, args)
