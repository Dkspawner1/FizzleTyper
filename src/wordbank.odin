package main

import "core:os"
import "core:strings"
import "core:math/rand"
import "vendor:raylib"
import log "Logging"

WordBank :: struct{
    cache : [dynamic]Word,
    active_list : [dynamic]Word,
    max_words : u8,
    spawn_timer: f32,
}

WordBank_Create :: proc(filepath: string) -> WordBank {
    bank: WordBank
    data, ok := os.read_entire_file(filepath)
    if !ok {
        return { }
    }
    defer delete(data)

    it := string(data)

    for line in strings.split_lines_iterator(&it) {
        if line == "" do continue

        word := Word{
            text = strings.clone_to_cstring(line),
            position = { (rand.float32_range(0, 1500)), 0, 0, 0 },
            visible = true,
            color = { (u8)(rand.float64_range(0, 255)), (u8)(rand.float64_range(0, 255)), (u8)(rand.float64_range(0, 255)), 255 },
            char_index = 0,
        }
        append(&bank.cache, word)
    }

    return bank
}

WordBank_Update :: proc(bank: ^WordBank, delta : f32) {
    pressed := raylib.GetCharPressed()

    bank.spawn_timer += delta

    // Process input for current word
    if len(bank.active_list) > 0 {
        current_word := &bank.active_list[0]
        word_length := cstring_len(current_word.text)

        if pressed != 0 && current_word.char_index < word_length {
            expected_char := cstring_at(current_word.text, current_word.char_index)

            if pressed == expected_char {
                current_word.char_index += 1
                log.info("Correct! Progress: %v/%v for '%s'", current_word.char_index, word_length, current_word.text)

                if current_word.char_index >= word_length {
                    log.info("Word complete: %s", current_word.text)
                    delete(bank.active_list[0].text)

                    // Remove first element by shifting
                    for i in 0 ..< len(bank.active_list) - 1 {
                        bank.active_list[i] = bank.active_list[i + 1]
                    }
                    // Resize array by removing last element
                    resize(&bank.active_list, len(bank.active_list) - 1)
                }
            } else {
                log.debug("Wrong character! Expected '%c', got '%c'", expected_char, pressed)
            }
        }
        else if current_word.position.y >= 900 {
        // DELETE ALL TEXTS BEFORE CLEARING, prevents memory leak of leftover words
            for word in bank.active_list {
                delete(word.text)
            }
            //
            clear(&bank.active_list)

        }
    }

    // Spawn new words on timer
    if bank.spawn_timer >= SPAWN_RATE && len(bank.active_list) < MAX_ACTIVE_WORDS {
        random_word := rand.choice(bank.cache[:])
        random_word_str := cstring_to_string(random_word.text)

        new_word := Word{
            text = strings.clone_to_cstring(random_word_str),
            position = { rand.float32_range(0, 1400), 0, 0, 0 },
            visible = true,
            color = random_word.color,
            char_index = 0,
        }
        append(&bank.active_list, new_word)
        bank.spawn_timer = 0
    }

    // Move words down
    for &word in bank.active_list {
        word.position.y += 125.0 * delta
    }
}

WordBank_Render :: proc(bank: ^WordBank) {
    for word in bank.active_list {
        word_length := cstring_len(word.text)

        // Only draw the remaining characters (from char_index onwards)
        if word.char_index < word_length {
        // Offset the cstring pointer by char_index
            remaining_ptr := cast(cstring)cast(rawptr)(cast(uintptr)cast(rawptr)word.text + uintptr(word.char_index))
            raylib.DrawText(remaining_ptr, (i32)(word.position.x), (i32)(word.position.y), 34, word.color)
        }
    }
raylib.DrawFPS(500,500)
}

WordBank_Destroy :: proc(bank: ^WordBank) {
    for word in bank.cache {
        delete(word.text)
    }
    delete(bank.cache)

    for word in bank.active_list {
        delete(word.text)
    }
    delete(bank.active_list)
}