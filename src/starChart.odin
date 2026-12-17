package star_chart

import rl "vendor:raylib"

SCREEN_WIDTH :: 400
SCREEN_HEIGHT :: 225



main :: proc() {
  rl.InitWindow(SCREEN_WIDTH * 8, SCREEN_HEIGHT * 8, "Star Chart - by portalgolem")
  defer rl.CloseWindow()

  starsTexture := make([]rl.Color, SCREEN_HEIGHT * SCREEN_WIDTH)

  blank : rl.Image = rl.GenImageColor(SCREEN_WIDTH, SCREEN_HEIGHT, rl.BLACK)
  screenTexture : rl.Texture2D = rl.LoadTextureFromImage(blank)
  defer rl.UnloadTexture(screenTexture)
  rl.UnloadImage(blank)

  rotation: f32 = 0

  rl.SetTargetFPS(60)
  for i := 0; i < (SCREEN_HEIGHT * SCREEN_WIDTH) / 500 ; i += 1 {
    x := rl.GetRandomValue(0, SCREEN_WIDTH - 1)
    y := rl.GetRandomValue(0, SCREEN_HEIGHT - 1)
    starsTexture[y * SCREEN_WIDTH + x] = rl.RAYWHITE
  }

  for !rl.WindowShouldClose() {
    rotation += 0.2

    for i := 0; i < SCREEN_HEIGHT * SCREEN_WIDTH - 4; i += 1 {
      if starsTexture[i + 4] == rl.RAYWHITE {
        starsTexture[i] = rl.RAYWHITE
      } else {
        starsTexture[i] = rl.BLACK
      }
    }

    for i := 1; i <= 4; i += 1 {
      if starsTexture[4 - i] == rl.RAYWHITE {
        starsTexture[len(starsTexture) - i] = rl.RAYWHITE
      } else {
        starsTexture[len(starsTexture) - i] = rl.BLACK
      }
    }

    rl.UpdateTexture(screenTexture, raw_data(starsTexture))
    rl.BeginDrawing()

    rl.ClearBackground(rl.BLACK)
    
    rl.DrawTextureEx(screenTexture, {0, 0}, 0, 8, rl.WHITE)

    rl.DrawText("Vega", 20, 20, 20, rl.RAYWHITE)
    
    rl.EndDrawing()
  }
}
