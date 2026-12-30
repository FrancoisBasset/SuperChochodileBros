class_name Drive
extends RefCounted

## Buttons are sampled per fixed tick. Rising edges are detected here for all input devices.
const JUMP := 1
const FIRE := 2
const USE := 4
const DOWN := 8
const UP := 16
const RUN := 32
var axis := 0.0
var held := 0
var pressed := 0
var released := 0

func sample(horizontal: float, buttons: int) -> void:
	axis = clampf(horizontal, -1.0, 1.0)
	pressed = buttons & ~held
	released = held & ~buttons
	held = buttons

func reset() -> void:
	held = 0
	sample(0, 0)
