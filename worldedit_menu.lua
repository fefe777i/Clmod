-- worldedit_menu.lua
-- Клиентское меню для WorldEdit: выбрал блок из списка (с поиском) -> "Поставить //s"
-- Открывается командой в чате ".we" (локально перехватывается, на сервер не уходит)

local we_blocks = {
	"default:stone", "default:cobble", "default:mossycobble", "default:stonebrick",
	"default:desert_stone", "default:desert_stonebrick", "default:sandstone",
	"default:sandstonebrick", "default:obsidian", "default:obsidian_glass",
	"default:dirt", "default:dirt_with_grass", "default:dirt_with_dry_grass",
	"default:dirt_with_snow", "default:sand", "default:desert_sand",
	"default:silver_sand", "default:gravel", "default:clay", "default:brick",
	"default:wood", "default:junglewood", "default:pine_wood", "default:acacia_wood",
	"default:aspen_wood", "default:glass", "default:tree", "default:jungletree",
	"default:pine_tree", "default:acacia_tree", "default:aspen_tree",
	"default:leaves", "default:jungleleaves", "default:pine_needles",
	"default:acacia_leaves", "default:aspen_leaves", "default:cactus",
	"default:papyrus", "default:torch", "default:water_source",
	"default:river_water_source", "default:lava_source", "default:ice",
	"default:snow", "default:snowblock", "default:mese", "default:meselamp",
	"default:coalblock", "default:steelblock", "default:copperblock",
	"default:bronzeblock", "default:goldblock", "default:diamondblock",
	"default:tinblock", "default:nyancat", "default:nyancat_rainbow",
	"default:chest", "default:chest_locked", "default:furnace",
	"default:bookshelf", "default:ladder_wood", "default:fence_wood",
	"default:gate_wood_closed", "wool:white", "wool:black", "wool:grey",
	"wool:red", "wool:orange", "wool:yellow", "wool:green", "wool:cyan",
	"wool:blue", "wool:magenta", "wool:pink", "wool:brown", "wool:dark_green",
	"wool:dark_grey", "wool:violet"
}

local filtered_blocks = we_blocks
local selected_block = we_blocks[1]
local search_text = ""

local function build_formspec()
	local list_text = table.concat(filtered_blocks, ",")
	if list_text == "" then
		list_text = "Ничего не найдено"
	end

	return table.concat({
		"size[8,9]",
		"label[0.3,0.2;Меню WorldEdit]",
		"field[0.3,0.9;5.5,0.8;search;;", core.formspec_escape(search_text), "]",
		"field_close_on_enter[search;false]",
		"button[5.9,0.75;1.8,0.8;we_search;Найти]",
		"textlist[0.3,1.9;7.4,5.0;blocklist;", list_text, ";1;false]",
		"label[0.3,7.1;Выбран: ", core.formspec_escape(tostring(selected_block)), "]",
		"button[0.3,7.7;3.6,0.9;we_set;Поставить //s]",
		"button[4.1,7.7;3.6,0.9;we_close;Закрыть]"
	})
end

local function filter_blocks()
	filtered_blocks = {}
	local query = search_text:lower()

	for _, name in ipairs(we_blocks) do
		if query == "" or name:lower():find(query, 1, true) then
			filtered_blocks[#filtered_blocks + 1] = name
		end
	end

	if filtered_blocks[1] then
		selected_block = filtered_blocks[1]
	end
end

core.register_on_formspec_input(function(formname, fields)
	if formname ~= "we_menu:main" then
		return
	end

	if fields.search ~= nil then
		search_text = fields.search
	end

	if fields.we_search or fields.key_enter_field == "search" then
		filter_blocks()
		core.show_formspec("we_menu:main", build_formspec())
		return
	end

	if fields.blocklist then
		local event = core.explode_textlist_event(fields.blocklist)
		if (event.type == "CHG" or event.type == "DCL") and filtered_blocks[event.index] then
			selected_block = filtered_blocks[event.index]
			core.show_formspec("we_menu:main", build_formspec())
		end
		return
	end

	if fields.we_set then
		if selected_block then
			-- выделение точек (//pos1, //pos2) должно быть сделано заранее,
			-- тут только отправляется команда постановки блока
			core.send_chat_message("//s " .. selected_block)
		end
		return
	end
end)

core.register_on_sending_chat_message(function(message)
	if message == ".we" then
		filtered_blocks = we_blocks
		search_text = ""
		core.show_formspec("we_menu:main", build_formspec())
		return true -- не отправлять ".we" на сервер
	end
end)
