package main

import "vendor:raylib"
import log "Logging"

Application :: struct {
// Window state
    window_width: i32,
    window_height: i32,
    target_fps: i32,
    delta: f32,
    running: bool,

    // Game state
    current_health: int,
    heart_texture: raylib.Texture,
    heart_rectangles: [MAX_HEARTS]raylib.Rectangle,
    word_bank: WordBank,
}

Application_Create :: proc() -> Application {
    log.info("Creating Application")

    return {
        window_width = 1600,
        window_height = 900,
        target_fps = 0,
        delta = 0.0,
        running = false,
        current_health = MAX_HEARTS,
    }
}

Application_Destroy :: proc(application: ^Application) {
    log.info("Destroying Application")

    raylib.UnloadTexture(application.heart_texture)
    WordBank_Destroy(&application.word_bank)
}

Application_Run :: proc(application: ^Application) {
    log.info("Running Application")

    initialize(application)
    load_assets(application)

    application.running = true

    for application.running && !raylib.WindowShouldClose() {
        update(application)
        render(application)
    }
}

@(private = "file")
initialize :: proc(application: ^Application) {
    using application
    log.info("Initializing Application")

    raylib.InitWindow(window_width, window_height, "Fizzle Typer!")
    raylib.SetTargetFPS(target_fps)

    running = true
}

@(private = "file")
load_assets :: proc(application: ^Application) {
    using application
    log.info("Loading Assets...")

    heart_texture = raylib.LoadTexture("assets/textures/heart.png")

    // Initialize heart rectangles
    initialize_hearts(application)

    // Create word bank
    word_bank = WordBank_Create("assets/wordbank.txt")

    log.info("Assets Loaded")
}

@(private = "file")
initialize_hearts :: proc(application: ^Application) {
    increment_value :: 125
    start_pos :: 15

    for i := 0; i < MAX_HEARTS; i += 1 {
        application.heart_rectangles[i] = raylib.Rectangle{
            (f32)(start_pos + (increment_value * i)),
            25,
            (f32)(application.heart_texture.width),
            (f32)(application.heart_texture.height),
        }
    }
}

@(private = "file")
update :: proc(application: ^Application) {
    application.delta = raylib.GetFrameTime()

    // Update word bank (handles input + physics)
    WordBank_Update(&application.word_bank, application.delta)

    // Check if words escaped and reduce health
    for &word in application.word_bank.active_list {
        if word.position.y >= 900 {
            application.current_health -= 1
            log.info("Word escaped! Health: %v/%v", application.current_health, MAX_HEARTS)

        }
    }
}

@(private = "file")
render :: proc(application: ^Application) {
    scale :: 0.75

    raylib.BeginDrawing()
    raylib.ClearBackground({ 255, 0, 147, 255 })

    WordBank_Render(&application.word_bank)

    for i := 0; i < application.current_health; i += 1 {
        raylib.DrawTextureEx(application.heart_texture, raylib.Vector2{ application.heart_rectangles[i].x, application.heart_rectangles[i].y, }, 0.0, scale, raylib.WHITE, )
    }

    raylib.EndDrawing()
}
