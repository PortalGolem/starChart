package star_chart

import "core:encoding/csv"
import "core:fmt"
import "core:os"
import "core:path/filepath"
import sc "core:strconv"
import "core:strings"
import rl "vendor:raylib"

SCREEN_WIDTH :: 400
SCREEN_HEIGHT :: 225
STAR_FILE_PATH :: "stars.csv"
SCREEN_RATIO :: f32(SCREEN_HEIGHT) / f32(SCREEN_WIDTH)
CAMERA_SPEED :: 0.5
CAMERA_SENSITIVITY :: 0.01
MAX_LABEL_COUNT :: 3

Vector2 :: [2]f32

Vector3 :: [3]f32

Star :: struct {
	position:   Vector3,
	name:       string,
	brightness: f32,
	canLabel:   bool,
}

Label :: struct {
	position: Vector2,
	name:     string,
}

exe_dir: string


main :: proc() {


	exe_path := os.args[0]
	exe_dir := filepath.dir(exe_path)


	// pre-processing steps

	// read the star file and store relevant data

	starData := read_star_csv(STAR_FILE_PATH)

	cameraPosition: Vector3 = {0, 0, 0}
	cameraRotation: rl.Quaternion = rl.Quaternion(1)

	// preprare the rendering stuff
	rl.InitWindow(SCREEN_WIDTH * 8, SCREEN_HEIGHT * 8, "Star Chart - by portalgolem")
	rl.SetExitKey(rl.KeyboardKey.KEY_NULL)
	defer rl.CloseWindow()

	starsTexture := make([]rl.Color, SCREEN_HEIGHT * SCREEN_WIDTH)

	blank: rl.Image = rl.GenImageColor(SCREEN_WIDTH, SCREEN_HEIGHT, rl.BLACK)
	screenTexture: rl.Texture2D = rl.LoadTextureFromImage(blank)
	defer rl.UnloadTexture(screenTexture)


	rl.SetTargetFPS(60)


	// main render loop
	for !rl.WindowShouldClose() {

		starLabels: [dynamic]Label

		for &pixel in starsTexture {
			pixel = rl.BLACK
		}

		movementInput := Vector3{0, 0, 0}

		if rl.IsKeyDown(rl.KeyboardKey.W) {
			movementInput.z += CAMERA_SPEED
		}
		if rl.IsKeyDown(rl.KeyboardKey.S) {
			movementInput.z -= CAMERA_SPEED
		}
		if rl.IsKeyDown(rl.KeyboardKey.A) {
			movementInput.x -= CAMERA_SPEED
		}
		if rl.IsKeyDown(rl.KeyboardKey.D) {
			movementInput.x += CAMERA_SPEED
		}

		lookInput := rl.GetMouseDelta()

		if rl.IsMouseButtonPressed(rl.MouseButton.LEFT) {
			rl.DisableCursor()
		}
		if rl.IsKeyDown(rl.KeyboardKey.ESCAPE) {
			rl.EnableCursor()
		}

		cameraRotation =
			cameraRotation *
			rl.QuaternionFromAxisAngle(
				rl.Vector3RotateByQuaternion(Vector3{0, 1, 0}, cameraRotation),
				lookInput.x * CAMERA_SENSITIVITY,
			)
		cameraRotation =
			cameraRotation *
			rl.QuaternionFromAxisAngle(
				rl.Vector3RotateByQuaternion(Vector3{1, 0, 0}, cameraRotation),
				lookInput.y * CAMERA_SENSITIVITY,
			)
		cameraPosition += rl.Vector3RotateByQuaternion(movementInput, cameraRotation)

		for &star, num in starData {

			relativePosition: Vector3

			relativePosition = star.position - cameraPosition

			relativePosition = rl.Vector3RotateByQuaternion(relativePosition, 1 / cameraRotation)

			if relativePosition.z <= 0 {
				star.canLabel = true
				continue
			}

			screenX: f32 = relativePosition.x / relativePosition.z
			screenY: f32 = relativePosition.y / relativePosition.z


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

	filepath, _ := filepath.join({exe_dir, filename})

	handle, err := os.open(filepath)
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
