package star_chart

import "core:encoding/csv"
import "core:fmt"
import "core:os"
import sc "core:strconv"
import "core:strings"
import rl "vendor:raylib"

SCREEN_WIDTH :: 400
SCREEN_HEIGHT :: 225
STAR_FILE_PATH :: "stars.csv"
SCREEN_RATIO :: f32(SCREEN_HEIGHT) / f32(SCREEN_WIDTH)
CAMERA_SPEED :: 0.5

Vector2 :: struct {
	x, y: f32,
}

Vector3 :: struct {
	x, y, z: f32,
}
Star :: struct {
	position:   Vector3,
	name:       string,
	brightness: f32,
}


main :: proc() {

	// pre-processing steps

	// read the star file and store relevant data

	starData := read_star_csv(STAR_FILE_PATH)

	cameraPosition: Vector3 = {0, 0, 0}

	// preprare the rendering stuff
	rl.InitWindow(SCREEN_WIDTH * 8, SCREEN_HEIGHT * 8, "Star Chart - by portalgolem")
	defer rl.CloseWindow()

	starsTexture := make([]rl.Color, SCREEN_HEIGHT * SCREEN_WIDTH)

	blank: rl.Image = rl.GenImageColor(SCREEN_WIDTH, SCREEN_HEIGHT, rl.BLACK)
	screenTexture: rl.Texture2D = rl.LoadTextureFromImage(blank)
	defer rl.UnloadTexture(screenTexture)


	rl.SetTargetFPS(60)


	// main render loop
	for !rl.WindowShouldClose() {

		for &pixel in starsTexture {
			pixel = rl.BLACK
		}

		input := Vector2{0, 0}

		if rl.IsKeyDown(rl.KeyboardKey.W) {
			input.y += CAMERA_SPEED
		}
		if rl.IsKeyDown(rl.KeyboardKey.S) {
			input.y -= CAMERA_SPEED
		}
		if rl.IsKeyDown(rl.KeyboardKey.A) {
			input.x -= CAMERA_SPEED
		}
		if rl.IsKeyDown(rl.KeyboardKey.D) {
			input.x += CAMERA_SPEED
		}

		cameraPosition.x += input.x
		cameraPosition.z += input.y

		for star, num in starData {
			if star.position.z - cameraPosition.z <= 0 {
				continue
			}

			screenX: f32 =
				(star.position.x - cameraPosition.x) / (star.position.z - cameraPosition.z)
			screenY: f32 =
				(star.position.y - cameraPosition.y) / (star.position.z - cameraPosition.z)


			if screenX > -1 && screenX < 1 && screenY > -SCREEN_RATIO && screenY < SCREEN_RATIO {
				starsTexture[int(((screenY / SCREEN_RATIO) + 1) / 2 * SCREEN_HEIGHT) * SCREEN_WIDTH + int((screenX + 1) / 2 * SCREEN_WIDTH)] =
					rl.RAYWHITE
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

// Reads the CSV file and returns a dynamic array with all the processed star data
read_star_csv :: proc(filename: string) -> [dynamic]Star {
	output := make([dynamic]Star)
	r: csv.Reader
	r.trim_leading_space = true
	r.reuse_record = true // Without it you have to delete(record)
	r.reuse_record_buffer = true // Without it you have to delete each of the fields within it
	defer csv.reader_destroy(&r)

	handle, err := os.open(filename)
	if err != nil {
		fmt.eprintfln("Unable to open file: %v. Error: %v", filename, err)
		return nil
	}
	defer os.close(handle)
	csv.reader_init(&r, os.to_stream(handle))
	csv.iterator_next(&r)
	for record, line_idx in csv.iterator_next(&r) {
		append(
			&output,
			Star {
				name = strings.clone(record[6]),
				position = {
					parse_f32_or_zero(record[17]),
					parse_f32_or_zero(record[18]),
					parse_f32_or_zero(record[19]),
				},
				brightness = parse_f32_or_zero(record[13]),
			},
		)
	}

	if err := csv.iterator_last_error(r); err != nil && !csv.is_io_error(err, .EOF) {
		fmt.eprintfln("CSV error: %v", err)
	}

	return output
}

parse_f32_or_zero :: proc(s: string) -> f32 {
	value, ok := sc.parse_f32(s)
	if !ok {
		return 0
	}
	return value
}
