@tool
extends "res://art_src/blockout.gd"
## Zone 4 maze check scene (slice-04-spec v0.4 4.4): the zone 1 street blockout exactly as rendered for the zone 1
## panoramas (blockout.gd) plus the zone 4 garden (blockout_zone4.gd build_garden: path, maze, plaza, chapel).
## Not rendered into the game: art_src/render_zone4_check.gd draws masks of the maze from the zone 1 viewpoints
## (GATE-1, ALLEY-1, ALLEY-2, PATH-1, PIER-1) to prove that nothing of it is visible there.


func build() -> void:
	super.build()
	preload("res://art_src/blockout_zone4.gd").new(self).build_garden()
