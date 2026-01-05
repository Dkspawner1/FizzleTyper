package main

import "vendor:raylib"
import "core:strings"

MAX_ACTIVE_WORDS := 6
SPAWN_RATE :: 2.55

Word :: struct{
    text: cstring,
    position: raylib.Rectangle,
    color: raylib.Color,
    visible: bool,
    char_index: int,
}

cstring_len :: proc(s: cstring) -> int {
    if s == nil do return 0

    length := 0
    ptr := cast([^]u8)s
    for ptr[length] != 0 {
        length += 1
    }
    return length
}

cstring_to_string :: proc(s: cstring) -> string {
    if s == nil do return ""
    length := cstring_len(s)
    return strings.string_from_null_terminated_ptr(cast([^]u8)s, length)
}

cstring_at :: proc(s: cstring, index: int) -> rune {
    if s == nil || index < 0 || index >= cstring_len(s) do return 0
    ptr := cast([^]u8)s
    return rune(ptr[index])
}
