local RunService = game:GetService("RunService")

-- Set these to the published Place IDs for your experience.
local LOBBY_PLACE_ID = 0
local MAIN_WORLD_PLACE_ID = 0

-- "Lobby", "Quests", or nil to use the current Place ID in Studio.
local STUDIO_PREVIEW: ("Lobby" | "Quests")? = "Lobby"

local function getMenu(placeId: number)
	local menuName
	if RunService:IsStudio() and STUDIO_PREVIEW then
		menuName = STUDIO_PREVIEW
	elseif placeId > 0 and placeId == LOBBY_PLACE_ID then
		menuName = "Lobby"
	elseif placeId > 0 and placeId == MAIN_WORLD_PLACE_ID then
		menuName = "Quests"
	else
		return nil
	end

	local module = script:FindFirstChild(menuName)
	if not module or not module:IsA("ModuleScript") then
		warn("VioletPanel: PlaceMenus is missing the " .. menuName .. " ModuleScript.")
		return nil
	end

	return require(module)
end

return getMenu
