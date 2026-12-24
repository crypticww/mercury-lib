--[[
	Mercury loader for executors. Repo is the raw URL of the folder this file is in, ending in "/":

	local Repo = "https://raw.githubusercontent.com/<you>/<repo>/main/"
	local Library, ThemeManager, SaveManager = loadstring(game:HttpGet(Repo .. "loader.lua"))(Repo)
]]

local Repo = ...
assert(type(Repo) == "string" and Repo:match("^https://.+/$"), "Mercury loader: pass the raw repository URL, ending in /")

-- all three at once, so loading takes as long as the slowest file
local Downloads, Waiting = {}, 0
for _, Path in { "Library.lua", "addons/ThemeManager.lua", "addons/SaveManager.lua" } do
	Waiting += 1
	task.spawn(function()
		local Success, Source = pcall(game.HttpGet, game, Repo .. Path)
		Downloads[Path] = { Success = Success, Source = Source }
		Waiting -= 1
	end)
end
while Waiting > 0 do
	task.wait()
end

local function Import(Path)
	local Source = Downloads[Path].Source
	if not Downloads[Path].Success then
		error(`Mercury loader: could not download {Path}: {Source}`, 0)
	end
	local Chunk, Problem = loadstring(Source, "@Mercury/" .. Path)
	if not Chunk then
		error(`Mercury loader: {Path} is not valid Luau, check the URL: {Problem}`, 0)
	end
	return Chunk()
end

local Library = Import("Library.lua")
local ThemeManager = Import("addons/ThemeManager.lua")
local SaveManager = Import("addons/SaveManager.lua")
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

return Library, ThemeManager, SaveManager
