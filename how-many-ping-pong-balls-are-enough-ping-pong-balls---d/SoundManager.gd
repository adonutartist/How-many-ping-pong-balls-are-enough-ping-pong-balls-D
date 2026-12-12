extends Node
var sounds := {
	"baby_die": [
		preload("res://BabyDie1.wav"),
		preload("res://BabyDie2.wav"),
		preload("res://BabyDie3.wav"),
		preload("res://BabyDie4.wav")
	],
	"baby_hit": [
		preload("res://babyHit1.wav"),
		preload("res://babyHit2.wav"),
		preload("res://babyHit3.wav"),
		preload("res://babyHit4.wav")
	],
	"ball_hit": [
		preload("res://ballHit1.wav"),
		preload("res://BallHit2.wav"),
		preload("res://BallHit3.wav"),
		preload("res://BallHit4.wav")
	],
	"bloodsplosion": [
		preload("res://Bloodsplosion1.wav"),
		preload("res://Bloodsplosion2.wav"),
		preload("res://Bloodsplosion3.wav")
	],
	"card_hover": [
		preload("res://cardhover1.wav"),
		preload("res://cardhover2.wav"),
		preload("res://cardhover3.wav"),
		preload("res://cardhover4.wav")
	],
	"card_pick": [
		preload("res://Cardpick.wav"),
		preload("res://Cardpick2.wav"),
		preload("res://Cardpick3.wav"),
		preload("res://Cardpick4.wav")
	],
	"cat_death": [
		preload("res://catdeath1.wav"),
		preload("res://catdeath2.wav"),
		preload("res://catdeath3.wav"),
		preload("res://catdeath4.wav")
	],
	"cat_hit": [
		preload("res://cathit1.wav"),
		preload("res://cathit2.wav"),
		preload("res://cathit3.wav"),
		preload("res://cathit4.wav")
	],
	"cherry": [preload("res://cherry.wav")],
	"click": [preload("res://click.wav")],
	"donut_pick": [
		preload("res://DonutPickup1.wav"),
		preload("res://DonutPickup2.wav"),
		preload("res://DonutPickup3.wav")
	],
	"heal": [preload("res://Heal.wav")],
	"highscore": [preload("res://HighscoreJingle.wav")],
	"nut_explode": [
		preload("res://NutExplode.wav"),
		preload("res://NutExplode2.wav")
	],
	"player_hit": [
		preload("res://PlayerHit1.wav"),
		preload("res://PlayerHit2.wav"),
		preload("res://PlayerHit3.wav"),
		preload("res://PlayerHit4.wav"),
		preload("res://PlayerHit5.wav")
	],
	"reload": [preload("res://Reload.wav")],
	"shield": [preload("res://Shield.wav")],
	"shield_break": [preload("res://ShieldBreak.wav")],
	"shoot": [preload("res://Shoot.wav")],
	"skeleton_explosion": [
		preload("res://Skeleexplosion1.wav"),
		preload("res://Skeleexplosion2.wav"),
		preload("res://Skeleexplosion3.wav")
	],
	"ghost_death": [
		preload("res://ghostDeath1.wav"),
		preload("res://ghostDeath2.wav"),
		preload("res://ghostDeath3.wav")
	],
	"ghost_hit": [
		preload("res://ghosthit1.wav"),
		preload("res://ghosthit2.wav"),
		preload("res://ghosthit3.wav"),
		preload("res://ghosthit4.wav")
	],
	"sticky_boom": [preload("res://stickyBoom.wav")]
}
var music_player: AudioStreamPlayer
var current_music: String = ""
const MAX_SFX_PLAYERS: int = 16
var sfx_players: Array[AudioStreamPlayer] = []
var last_sound_times: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(MAX_SFX_PLAYERS):
		var player := AudioStreamPlayer.new()
		add_child(player)
		sfx_players.append(player)

func play_sfx(sound_name: String) -> void:
	var variants: Array = sounds.get(sound_name, [])
	if variants.is_empty():
		return
	var now := Time.get_ticks_msec()
	if sound_name == "ball_hit":
		var last_time: int = last_sound_times.get(sound_name, 0)
		if now - last_time < 65:
			return
		last_sound_times[sound_name] = now
	for player in sfx_players:
		if not player.playing:
			player.stream = variants.pick_random()
			player.volume_db = -2.0
			player.play()
			return

func play_music(file_name: String, volume_db: float = -15.0) -> void:
	if current_music == file_name and is_instance_valid(music_player):
		if music_player.playing:
			return
	if is_instance_valid(music_player):
		music_player.stop()
		music_player.queue_free()
	current_music = file_name
	var stream := load("res://" + file_name) as AudioStreamOggVorbis
	if stream == null:
		return
	stream.loop = true
	music_player = AudioStreamPlayer.new()
	music_player.stream = stream
	music_player.volume_db = volume_db
	add_child(music_player)
	music_player.play()
