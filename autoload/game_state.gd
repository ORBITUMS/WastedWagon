extends Node

var sound_enabled: bool = true
var default_radio_station: int = 3 # 0=ВЫКЛ, 1=КЛАССИКА, 2=ФОНК, 3=HOTLINE
var best_distance: float = 0.0
var last_reason: String = ""
const APP_VERSION := "v1.0.0"