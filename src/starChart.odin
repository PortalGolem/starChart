package star_chart

import rl "vendor:raylib"

SCREEN_WIDTH :: 800
SCREEN_HEIGHT :: 450

main :: proc() {
  rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Star Chart - by portalgolem")
  defer rl.CloseWindow()

  rotation: f32 = 0
  rl.SetTargetFPS(60)

  for !rl.WindowShouldClose() {
    rotation += 0.2

    rl.BeginDrawing()

    rl.ClearBackground(rl.RAYBLACK)
    rl.DrawText("Vega", 20, 20, 20, rl.RAYBLACK)

    rl.EndDrawing()
  }
}
