---@class (exact) poisonbloom.Colors
---@field rosewater string
---@field flamingo string
---@field pink string
---@field mauve string
---@field red string
---@field maroon string
---@field peach string
---@field yellow string
---@field green string
---@field teal string
---@field sky string
---@field sapphire string
---@field blue string
---@field lavender string
---@field text string
---@field subtext1 string
---@field subtext0 string
---@field overlay2 string
---@field overlay1 string
---@field overlay0 string
---@field surface2 string
---@field surface1 string
---@field surface0 string
---@field base string
---@field mantle string
---@field crust string

---@class (exact) poisonbloom.Palette
---@field dark poisonbloom.Colors
---@field light poisonbloom.Colors

---@type poisonbloom.Palette
local poisonbloom = {
	dark = {
		rosewater = '#b4c2da',
		flamingo = '#c9a6bd',
		pink = '#ceb9d9',
		mauve = '#b89dc8',
		red = '#c8939c',
		maroon = '#dab4ba',
		peach = '#c6ad9f',
		yellow = '#c6bf9f',
		green = '#90c1ac',
		teal = '#afd4c5',
		sky = '#95bec6',
		sapphire = '#b5d3d9',
		blue = '#93a6c8',
		lavender = '#b4c2da',
		text = '#c9cdd4',
		subtext1 = '#b3b8c2',
		subtext0 = '#9ca3b0',
		overlay2 = '#737b8b',
		overlay1 = '#6a7282',
		overlay0 = '#606876',
		surface2 = '#363f4e',
		surface1 = '#22262e',
		surface0 = '#14161b',
		base = '#080808',
		mantle = '#0e0f12',
		crust = '#050505',
	},
	light = {
		rosewater = '#384d71',
		flamingo = '#874c74',
		pink = '#643c7a',
		mauve = '#794e92',
		red = '#8d4c57',
		maroon = '#763a44',
		peach = '#7b5742',
		yellow = '#695f39',
		green = '#386955',
		teal = '#2a5443',
		sky = '#3b666e',
		sapphire = '#2c525a',
		blue = '#496088',
		lavender = '#384d71',
		text = '#31363f',
		subtext1 = '#3d424d',
		subtext0 = '#484e5b',
		overlay2 = '#60697b',
		overlay1 = '#707a8f',
		overlay0 = '#848d9f',
		surface2 = '#b6bac3',
		surface1 = '#cacdd3',
		surface0 = '#dddfe3',
		base = '#f5f5f5',
		mantle = '#ebedef',
		crust = '#e3e5e8',
	},
}

return poisonbloom
