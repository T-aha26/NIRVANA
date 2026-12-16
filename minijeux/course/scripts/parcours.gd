extends RefCounted
## Level layout, in flat coordinates. Edit these values to change the course.
## Nothing is random: the same run happens every time.

const DEPART := Vector2(120, 1900)
const ARRIVEE := Rect2(760, -280, 240, 160)

# Walkable floor. Everything else is black and blocks the player.
const SOLS: Array[Rect2] = [
	Rect2(0, 1200, 240, 800),
	Rect2(0, 960, 1000, 240),
	Rect2(760, 0, 240, 960),
	Rect2(640, -320, 480, 320),
]

# Fixed obstacles.
const OBSTACLES: Array[Rect2] = [
	Rect2(0, 1600, 90, 60),
	Rect2(150, 1380, 90, 60),
	Rect2(340, 960, 60, 90),
	Rect2(580, 1110, 60, 90),
	Rect2(760, 680, 90, 60),
	Rect2(910, 460, 90, 60),
	Rect2(760, 240, 90, 60),
]

# Projectiles: [start, end, travel time in seconds, start phase from 0 to 1]
const PROJECTILES := [
	[Vector2(120, 1200), Vector2(120, 1780), 2.4, 0.0],
	[Vector2(120, 1200), Vector2(120, 1780), 2.4, 0.5],
	[Vector2(990, 1080), Vector2(130, 1080), 3.2, 0.2],
	[Vector2(990, 1080), Vector2(130, 1080), 3.2, 0.7],
	[Vector2(880, 0), Vector2(880, 940), 3.0, 0.0],
	[Vector2(880, 0), Vector2(880, 940), 3.0, 0.33],
	[Vector2(880, 0), Vector2(880, 940), 3.0, 0.66],
]
