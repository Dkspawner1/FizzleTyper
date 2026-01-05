package main

import "vendor:raylib"
import "core:mem"
import log "FizzleTyper:src/Logging"

main :: proc() {
    log.Logger_Initialize(.DEBUG)
    defer log.Logger_Shutdown()

    when ODIN_DEBUG {
        track: mem.Tracking_Allocator
        mem.tracking_allocator_init(&track, context.allocator)
        context.allocator = mem.tracking_allocator(&track)

        log.info("DEBUG MODE ACTIVE - Memory tracking enabled")

        defer {
            for _, leak in track.allocation_map {
                log.error("Leaked %v bytes @ %v", leak.size, leak.location)
            }

            for bad_free in track.bad_free_array {
                log.error("Bad free @ %p from %v", bad_free.memory, bad_free.location)
            }

            if len(track.allocation_map) > 0 {
                log.critical("=== %v MEMORY LEAKS DETECTED ===", len(track.allocation_map))
            } else if len(track.bad_free_array) > 0 {
                log.critical("=== %v BAD FREES DETECTED ===", len(track.bad_free_array))
            } else {
                log.info("No memory leaks detected")
            }

            mem.tracking_allocator_destroy(&track)
        }
    }

    raylib.InitWindow(1600, 900, "Fizzle Typer!")
    defer raylib.CloseWindow()

    bank := WordBank_Create("assets/wordbank.txt")
    defer WordBank_Destroy(&bank)

    raylib.SetTargetFPS(165)

    increment_value :: 125
    start_pos :: 15
    scale :: 0.75
    current_health := MAX_HEARTS

    heart_texture := raylib.LoadTexture("assets/textures/heart.png")
    defer raylib.UnloadTexture(heart_texture)

    heart_rectangles : [MAX_HEARTS]raylib.Rectangle

    for i := 0; i < MAX_HEARTS; i += 1{
        heart_rectangles[i] = raylib.Rectangle{ (f32)(start_pos + (increment_value * i)) , 25, (f32) (heart_texture.width ) , (f32)(heart_texture.height) }
    }

    for !raylib.WindowShouldClose() {
        delta := raylib.GetFrameTime()
        WordBank_Update(&bank, delta)


        raylib.BeginDrawing()
        raylib.ClearBackground({ 255, 0, 147, 255 })

        WordBank_Render(&bank)

        for i := 0; i < current_health; i += 1{
            raylib.DrawTextureEx(heart_texture, raylib.Vector2{ heart_rectangles[i].x, heart_rectangles[i].y }, 0.0, scale, raylib.WHITE)
        }
        raylib.EndDrawing()
    }
}
