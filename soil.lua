
local S = core.get_translator("farming")
local get_node = core.get_node
local registered_nodes = core.registered_nodes

-- default dry soil node

local dry_soil = "farming:soil"

-- Helper

local function add_farm_soil(base_item, dry_name, wet_name)

	if registered_nodes[base_item] then

		core.override_item(base_item, {
			soil = {
				base = base_item,
				dry = "farming:" .. (dry_name or "soil"),
				wet = "farming:" .. (wet_name or "soil_wet")
			}
		})
	end
end

-- add soil types to existing dirt blocks

add_farm_soil("default:dirt")
add_farm_soil("default:dirt_with_grass")
add_farm_soil("default:dirt_with_dry_grass")
add_farm_soil("default:dirt_with_rainforest_litter")
add_farm_soil("default:dirt_with_coniferous_litter")

-- savanna soil

if registered_nodes["default:dry_dirt"] then

	add_farm_soil("default:dry_dirt", "dry_soil", "dry_soil_wet")
	add_farm_soil("default:dry_dirt_with_dry_grass", "dry_soil", "dry_soil_wet")

	core.register_node("farming:dry_soil", {
		description = S("Savanna Soil"),
		tiles = {"default_dry_dirt.png^farming_soil.png", "default_dry_dirt.png"},
		drop = "default:dry_dirt",
		groups = {crumbly = 3, not_in_creative_inventory = 1, soil = 2, grassland = 1,
				field = 1},
		is_ground_content = false,
		sounds = default.node_sound_dirt_defaults(),
		soil = {
			base = "default:dry_dirt", dry = "farming:dry_soil",
			wet = "farming:dry_soil_wet"
		}
	})

	core.register_node("farming:dry_soil_wet", {
		description = S("Wet Savanna Soil"),
		tiles = {
			"default_dry_dirt.png^farming_soil_wet.png",
			"default_dry_dirt.png^farming_soil_wet_side.png"
		},
		drop = "default:dry_dirt",
		groups = {crumbly = 3, not_in_creative_inventory = 1, soil = 3, grassland = 1,
				field = 1},
		is_ground_content = false,
		sounds = default.node_sound_dirt_defaults(),
		soil = {
			base = "default:dry_dirt", dry = "farming:dry_soil",
			wet = "farming:dry_soil_wet"
		}
	})

	dry_soil = "farming:dry_soil"
end

-- normal soil

core.register_node("farming:soil", {
	description = S("Soil"),
	tiles = {"default_dirt.png^farming_soil.png", "default_dirt.png"},
	drop = "default:dirt",
	groups = {crumbly = 3, not_in_creative_inventory = 1, soil = 2, grassland = 1,
			field = 1},
	is_ground_content = false,
	sounds = default.node_sound_dirt_defaults(),
	soil = {
		base = "default:dirt", dry = "farming:soil", wet = "farming:soil_wet"
	}
})

-- wet soil

core.register_node("farming:soil_wet", {
	description = S("Wet Soil"),
	tiles = {
		"default_dirt.png^farming_soil_wet.png",
		"default_dirt.png^farming_soil_wet_side.png"
	},
	drop = "default:dirt",
	groups = {crumbly = 3, not_in_creative_inventory = 1, soil = 3, grassland = 1,
			field = 1},
	is_ground_content = false,
	sounds = default.node_sound_dirt_defaults(),
	soil = {
		base = "default:dirt", dry = "farming:soil", wet = "farming:soil_wet"
	}
})

-- sand is not soil, change existing sand-soil to use dry soil

core.register_alias("farming:desert_sand_soil", dry_soil)
core.register_alias("farming:desert_sand_soil_wet", dry_soil .. "_wet")

-- if water near soil then change to wet soil

core.register_abm({
	label = "Soil changes",
	nodenames = {"group:field"},
	interval = 15,
	chance = 4,
	catch_up = false,

	action = function(pos, node)

		local def = registered_nodes[node.name]
		local soil = def and def.soil

		if not soil or not soil.wet or not soil.base or not soil.dry then return end

		local above = get_node({x = pos.x, y = pos.y + 1, z = pos.z}).name
		local above_def = registered_nodes[above]

		local plant = core.get_item_group(above, "plant") ~= 0
		local growing = core.get_item_group(above, "growing") ~= 0

		-- what's on top of soil, if solid/not plant change soil to dirt
		if above_def and above_def.walkable and not plant and not growing then

			if node.name ~= soil.base then
				core.set_node(pos, {name = def.soil.base})
			end

			return
		end

		-- check if water is within 3 nodes
		if core.find_node_near(pos, 3, {"group:water"}) then

			-- only change if it's not already wet soil
			if node.name ~= soil.wet then
				core.set_node(pos, {name = def.soil.wet})
			end

			return
		end

		-- dont change soil near unloaded areas (possible chance of water)
		if core.find_node_near(pos, 3, {"ignore"}) then return end

		if node.name == soil.wet then

			core.set_node(pos, {name = soil.dry})

		-- if crop or seed found don't turn into base soil
		elseif node.name == soil.dry and not plant and not growing then
			core.set_node(pos, {name = soil.base})
		end
	end
})

-- those darn weeds

if core.settings:get_bool("farming_disable_weeds") ~= true then

	local chance = tonumber(core.settings:get("farming_weeds_chance")) or 70

	core.register_abm({
		nodenames = {"group:field"},
		neighbors = {"air"},
		interval = 50,
		chance = chance,
		catch_up = false,

		action = function(pos, node)

			if core.find_node_near(pos, 8, {"farming:scarecrow_bottom"}) then
				return
			end

			pos.y = pos.y + 1

			if get_node(pos).name == "air" then
				core.set_node(pos, {name = "farming:weed", param2 = 10})
			end
		end
	})
end

