@tool
extends "res://art_src/blockout.gd"
## Zone 5 annex check scene (slice-05-spec v0.3 4.4, 14.3 A6): the zone 1 street blockout exactly as rendered for the
## zone 1 panoramas (blockout.gd), the zone 4 garden (blockout_zone4.gd build_garden) and the zone 5 workshop annex
## with the path round it (blockout_zone5.gd build_annex). Not rendered into the game: art_src/render_zone4_check.gd
## draws masks of the annex (meta z4_mask "annex", the path "path") from the zone 1 viewpoints.


func build() -> void:
	super.build()
	preload("res://art_src/blockout_zone4.gd").new(self).build_garden()
	preload("res://art_src/blockout_zone5.gd").new(self).build_annex()
