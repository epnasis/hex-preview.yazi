-- ~/.config/yazi/plugins/hex-preview.yazi/main.lua

local M = {}

-- Helper to get MIME type
local function get_mime(url)
	local child = Command("file")
		:args({ "-bL", "--mime-type", tostring(url) })
		:stdout(Command.PIPED)
		:stderr(Command.PIPED)
		:spawn()

	if not child then
		return "unknown"
	end

	local output, _ = child:read_line()
	child:start_kill()
	
	if output then
		return output:gsub("[\r\n]", "")
	else
		return "unknown"
	end
end

-- Helper to spawn the best available hex tool
-- Returns: child_process, tool_name
local function spawn_hex_tool(url)
	local url_str = tostring(url)
	local child

	-- 1. Try hevi
	child = Command("hevi")
		:arg("--color")
		:arg(url_str)
		:stdout(Command.PIPED)
		:stderr(Command.PIPED)
		:spawn()
	if child then return child, "hevi" end

	-- 2. Try xxd
	child = Command("xxd")
		:arg(url_str)
		:stdout(Command.PIPED)
		:stderr(Command.PIPED)
		:spawn()
	if child then return child, "xxd" end

	-- 3. Try hexdump
	child = Command("hexdump")
		:arg("-C")
		:arg(url_str)
		:stdout(Command.PIPED)
		:stderr(Command.PIPED)
		:spawn()
	if child then return child, "hexdump" end

	return nil, nil
end

function M:peek(job)
	local url = job.file.url
	local area = job.area
	local skip = job.skip
	
	local mime_type = get_mime(url)
	local child, tool_name = spawn_hex_tool(url)

	if not child then
		ya.preview_widgets(job, {
			ui.Text("No suitable hex tool found (hevi, xxd, or hexdump required)."):area(area)
		})
		return
	end

	local lines = {}
	local header_height = 2 -- MIME line + empty line
	
	-- Handle Header (MIME Type)
	local content_lines_needed = area.h
	
	if skip < header_height then
		if skip == 0 then
			table.insert(lines, "MIME-Type: " .. mime_type)
			table.insert(lines, "") -- Empty line separator
			content_lines_needed = content_lines_needed - 2
		elseif skip == 1 then
			table.insert(lines, "") -- Only empty line visible
			content_lines_needed = content_lines_needed - 1
		end
	end

	-- Calculate how many lines to skip from the child process output
	local child_skip = 0
	if skip >= header_height then
		child_skip = skip - header_height
	end

	-- Read from child process
	local i = 0
	local collected = 0
	
	repeat
		local line, event = child:read_line()
		if event ~= 0 then break end -- EOF or error

		i = i + 1
		if i > child_skip then
			-- Remove trailing newlines
			local clean_line = line:match("^(.-)\r?\n?$")
			table.insert(lines, clean_line)
			collected = collected + 1
		end
	until collected >= content_lines_needed

	child:start_kill()

	local content = table.concat(lines, "\n")
	
	-- Tab replacement (copied from hevi.yazi/main.lua)
	local tab_size = (rt and rt.preview and rt.preview.tab_size) or 4
	content = content:gsub("\t", string.rep(" ", tab_size))

	ya.preview_widgets(job, {
		ui.Text(content):area(area)
	})
end

function M:seek(job)
    -- Delegate to default code seeker if available, otherwise just simple seek
    -- Since we depend on custom rendering, we rely on the peek function being called again with new skip value.
    -- Yazi handles the 'skip' update, we just need to ensure we don't break sync.
    -- The hevi.yazi pugin delegates to "code". We will do the same to be safe.
	local h = cx.active.current.hovered
	if h and h.url == job.file.url then
		local step = math.floor(job.units * job.area.h / 10)
		ya.manager_emit("peek", { 
			math.max(0, cx.active.preview.skip + step), 
			only_if = job.file.url, 
			upper_bound = true 
		})
	end
end

return M
