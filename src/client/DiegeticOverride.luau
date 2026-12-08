--!strict
-- Strips arcade HUD clutter (health bars, floating crosshairs, pings)
-- while preserving XSF's gun customization screen and binding ADS DoF.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local LightingController = require(script.Parent:WaitForChild("LightingController"))

local DiegeticOverride = {}

local SUPPRESSED_GUI_NAMES: { [string]: boolean } = {
	XSF_Crosshair = true,
	Crosshair = true,
	XSF_HUD = true,
	HUD = true,
	XSF_Pings = true,
	Pings = true,
}

local function suppressIfArcadeGui(inst: Instance): ()
	if inst:IsA("ScreenGui") and SUPPRESSED_GUI_NAMES[inst.Name] then
		inst.Enabled = false
	end
end

function DiegeticOverride.Start(): ()
	-- Hide default Roblox health bar for zero-clutter bodycam immersion.
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	end)

	local player = Players.LocalPlayer
	if player then
		local playerGui = player:WaitForChild("PlayerGui")
		for _, child in ipairs(playerGui:GetChildren()) do
			suppressIfArcadeGui(child)
		end
		playerGui.ChildAdded:Connect(function(child: Instance)
			suppressIfArcadeGui(child)
			-- Re-check after a frame in case XSF sets Enabled = true right after parenting.
			task.defer(suppressIfArcadeGui, child)
		end)
	end

	-- Bind Right Mouse Button (ADS) to dynamic DepthOfField tightening.
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			LightingController.SetAdsFocus(true)
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			LightingController.SetAdsFocus(false)
		end
	end)
end

return DiegeticOverride
