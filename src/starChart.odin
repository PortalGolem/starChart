package star_chart

import rl "vendor:raylib"

SCREEN_WIDTH :: 800
SCREEN_HEIGHT :: 450

main :: proc() {
  rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Star Chart - by portalgolem")
  defer rl.CloseWindow()

  starsTexture := make([]rl.Color, SCREEN_HEIGHT * SCREEN_WIDTH)

  blank : rl.Image = rl.GenImageColor(SCREEN_WIDTH, SCREEN_HEIGHT, rl.BLACK)
  screenTexture : rl.Texture2D = rl.LoadTextureFromImage(blank)
  defer rl.UnloadTexture(screenTexture)
  rl.UnloadImage(blank)

  rotation: f32 = 0
  rl.SetTargetFPS(60)

  for !rl.WindowShouldClose() {
    rotation += 0.2

    for i := 0; i < 5000; i += 1 {
      x := rl.GetRandomValue(0, SCREEN_WIDTH - 1)
      y := rl.GetRandomValue(0, SCREEN_HEIGHT - 1)

      starsTexture[y * SCREEN_WIDTH + x] = rl.RAYWHITE
    }

    rl.UpdateTexture(screenTexture, raw_data(starsTexture))
    rl.BeginDrawing()

    rl.ClearBackground(rl.BLACK)
    
    rl.DrawTexture(screenTexture, 0, 0, rl.WHITE)

    rl.DrawText("Vega", 20, 20, 20, rl.RAYWHITE)
    
    rl.EndDrawing()
  }
}
