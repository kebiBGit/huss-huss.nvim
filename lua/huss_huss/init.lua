local M = {}

local players = {
	{ "mpv", "--no-video", "--really-quiet" },
	{ "ffplay", "-nodisp", "-autoexit", "-loglevel", "quiet" },
	{ "cvlc", "--play-and-exit", "--no-video", "--quiet" },
}

local init_file = debug.getinfo(1, "S").source:sub(2)
local plugin_dir = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(init_file)))

local config = {
	sound_dir = vim.fs.joinpath(plugin_dir, "assets/sounds/huss-huss-huss.mp3"),
	image_dir = vim.fs.joinpath(plugin_dir, "assets/images/huss-huss-huss.png"),
	image_width = 5,
	image_height = 2,
}

local player
local key_namespace
local active = false
local commands_created = false

local function get_player()
	for _, candidate in ipairs(players) do
		if vim.fn.executable(candidate[1]) == 1 then


			return candidate
		end
	end
	vim.notify("Huss Huss: no compatible audio player was found.", vim.log.levels.ERROR)
end

local function play_sound()
	if not player then
		return
	end

	local command = vim.list_extend(vim.deepcopy(player), { config.sound_dir })
	vim.fn.jobstart(command, { detach = true })
end

local function draw_image()
	if not vim.ui or not vim.ui.img or not vim.ui.img.set then
		vim.notify("Huss Huss: vim.ui.img is unavailable.", vim.log.levels.ERROR)
		return
	end

	local cursor_position = vim.api.nvim_win_get_cursor(0)
	local screen_position = vim.fn.screenpos(0, cursor_position[1], cursor_position[2] + 1)
	if screen_position.row == 0 or screen_position.col == 0 then
		return
	end

	local image_row = math.max(1, screen_position.row - config.image_height)
	local image_id = vim.ui.img.set(vim.fn.readblob(config.image_dir), {
		row = image_row,
		col = screen_position.col,
		width = config.image_width,
		height = config.image_height,
	})

	local movements = { -2, 4, -4 }
	local function animate(step, current_col)
		if step > #movements then
			vim.ui.img.del(image_id)
			return
		end

		local new_col = math.max(1, current_col + movements[step])
		vim.ui.img.set(image_id, { row = image_row, col = new_col })
		vim.defer_fn(function()
			animate(step + 1, new_col)
		end, 150)
	end

	vim.defer_fn(function()
		animate(1, screen_position.col)
	end, 150)
end

local function enable(silent)
	if active then
		return
	end

	key_namespace = key_namespace or vim.api.nvim_create_namespace("huss_huss")
	vim.on_key(function(key, typed)
		if key == "\r" and typed == "\r" and vim.api.nvim_get_mode().mode:sub(1, 1) == "i" then
			vim.schedule(function()
				if not active then
					return
				end

				play_sound()
				draw_image()
			end)
		end
	end, key_namespace)
	active = true
	if not silent then
		vim.notify("Huss Huss: Enabled!", vim.log.levels.INFO)
	end
end

function M.enable()
	enable(false)
end

function M.disable()
	if not active then
		return
	end

	vim.on_key(nil, key_namespace)
	active = false
	vim.notify("Huss Huss: Disabled!", vim.log.levels.INFO)
end

function M.setup(user_config)
	user_config = user_config or {}

	for name in pairs({ sound_dir = true, image_dir = true }) do
		if user_config[name] ~= nil then
			if type(user_config[name]) ~= "string" then
				vim.notify(("Huss Huss: %s must be a string."):format(name), vim.log.levels.ERROR)
			else
				local path = vim.fn.expand(user_config[name])
				if vim.fn.filereadable(path) == 0 then
					vim.notify(("Huss Huss: %s is not a valid path."):format(name), vim.log.levels.ERROR)
				else
					config[name] = path
				end
			end
		end
	end

	for name in pairs({ image_width = true, image_height = true }) do
		if user_config[name] ~= nil then
			local value = user_config[name]
			if type(value) ~= "number" or value < 1 or value % 1 ~= 0 then
				vim.notify(("Huss Huss: %s must be a positive integer."):format(name), vim.log.levels.ERROR)
			else
				config[name] = value
			end
		end
	end

	if user_config.sound_command ~= nil then
		player = nil
		if type(user_config.sound_command) ~= "table" or #user_config.sound_command == 0 then
			vim.notify("Huss Huss: sound_command must be a non-empty list of arguments.", vim.log.levels.ERROR)
		elseif vim.fn.executable(user_config.sound_command[1]) == 0 then
			vim.notify("Huss Huss: sound_command executable was not found.", vim.log.levels.ERROR)
		else
			player = vim.deepcopy(user_config.sound_command)
		end
	end

	if user_config.sound_command == nil then
		player = get_player()
	end

	if not commands_created then
		vim.api.nvim_create_user_command("HussHussEnable", M.enable, {
			desc = "Enable Huss Huss sound and animation",
		})
		vim.api.nvim_create_user_command("HussHussDisable", M.disable, {
			desc = "Disable Huss Huss sound and animation",
		})
		commands_created = true
	end

	enable(true)
end

return M
