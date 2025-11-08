extends Node2D

const VU_COUNT = 16
const FREQ_MAX = 11050.0

const WIDTH = 800
const HEIGHT = 250
const HEIGHT_SCALE = 8.0
const MIN_DB = 60
const ANIMATION_SPEED = 0.1

const RIGHT_OFFSET = 300

var spectrum: AudioEffectSpectrumAnalyzerInstance

var min_values_l: Array[float] = []
var min_values_r: Array[float] = []
var max_values_l: Array[float] = []
var max_values_r: Array[float] = []

func _draw() -> void:
	@warning_ignore("integer_division")
	var w := WIDTH / VU_COUNT
	for i in VU_COUNT:
		var min_height_l = min_values_l[i]
		var max_height_l = max_values_l[i]
		var height_l = lerp(min_height_l, max_height_l, ANIMATION_SPEED)
		
		var min_height_r = min_values_r[i]
		var max_height_r = max_values_r[i]
		var height_r = lerp(min_height_r, max_height_r, ANIMATION_SPEED)

		draw_rect(
				Rect2(w * i, HEIGHT - height_l, w - 2, height_l),
				Color.from_hsv(float(VU_COUNT * 0.6 + i * 0.5) / VU_COUNT, 0.5, 0.6)
		)
		draw_line(
				Vector2(w * i, HEIGHT - height_l),
				Vector2(w * i + w - 2, HEIGHT - height_l),
				Color.from_hsv(float(VU_COUNT * 0.6 + i * 0.5) / VU_COUNT, 0.5, 1.0),
				2.0,
				true
		)
		
		## TODO DRAW RIGHT PART
		draw_rect(
				Rect2(w * i, HEIGHT - height_r + RIGHT_OFFSET, w - 2, height_r),
				Color.from_hsv(float(VU_COUNT * 0.6 + i * 0.5) / VU_COUNT, 0.5, 0.6)
		)
		draw_line(
				Vector2(w * i, HEIGHT - height_r + RIGHT_OFFSET),
				Vector2(w * i + w - 2, HEIGHT - height_r + RIGHT_OFFSET),
				Color.from_hsv(float(VU_COUNT * 0.6 + i * 0.5) / VU_COUNT, 0.5, 1.0),
				2.0,
				true
		)

func _process(_delta: float) -> void:
	var data_l: Array[float] = []
	var data_r: Array[float] = []
	var prev_hz := 0.0

	for i in range(1, VU_COUNT + 1):
		var hz := i * FREQ_MAX / VU_COUNT
		var magnitude_l := spectrum.get_magnitude_for_frequency_range(prev_hz, hz).x
		var energy_l := clampf((MIN_DB + linear_to_db(magnitude_l)) / MIN_DB, 0, 1)
		var height_l := energy_l * HEIGHT * HEIGHT_SCALE
		data_l.append(height_l)
		
		var magnitude_r := spectrum.get_magnitude_for_frequency_range(prev_hz, hz).y
		var energy_r := clampf((MIN_DB + linear_to_db(magnitude_r)) / MIN_DB, 0, 1)
		var height_r := energy_r * HEIGHT * HEIGHT_SCALE
		data_r.append(height_r)
		
		prev_hz = hz

	for i in VU_COUNT:
		if data_l[i] > max_values_l[i]:
			max_values_l[i] = data_l[i]
		else:
			max_values_l[i] = lerpf(max_values_l[i], data_l[i], ANIMATION_SPEED)

		if data_l[i] <= 0.0:
			min_values_l[i] = lerpf(min_values_l[i], 0.0, ANIMATION_SPEED)
	
	for i in VU_COUNT:
		if data_r[i] > max_values_r[i]:
			max_values_r[i] = data_r[i]
		else:
			max_values_r[i] = lerpf(max_values_r[i], data_r[i], ANIMATION_SPEED)

		if data_r[i] <= 0.0:
			min_values_r[i] = lerpf(min_values_r[i], 0.0, ANIMATION_SPEED)

	# Sound plays back continuously, so the graph needs to be updated every frame.
	queue_redraw()


func _ready() -> void:
	spectrum = AudioServer.get_bus_effect_instance(0, 0)
	min_values_l.resize(VU_COUNT)
	max_values_l.resize(VU_COUNT)
	min_values_l.fill(0.0)
	max_values_l.fill(0.0)

	min_values_r.resize(VU_COUNT)
	max_values_r.resize(VU_COUNT)
	min_values_r.fill(0.0)
	max_values_r.fill(0.0)
