--!strict
-- Handles Zero-G (Chapters I & V) and Curved-Ring tidal gravity (Chapter III)
-- cleanly via a center-of-mass VectorForce on the character.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("PERIHELION_Shared")
local Net = require(Shared:WaitForChild("Net"))

local ZeroGController = {}

local currentMode: "Normal" | "ZeroG" | "Curved" = "Normal"
local gravityForce: VectorForce? = nil

local function getTotalMass(model: Model): number
	local total = 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and not d.Massless then
			total += d:GetMass()
		end
	end
	return total
end

local function updateForce(character: Model): ()
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end

	if not gravityForce or not gravityForce.Parent then
		local att = root:FindFirstChildOfClass("Attachment") or Instance.new("Attachment")
		att.Name = "PERIHELION_GravityAtt"
		att.Parent = root

		local vf = Instance.new("VectorForce")
		vf.Name = "PERIHELION_GravityComp"
		vf.Attachment0 = att
		vf.RelativeTo = Enum.ActuatorRelativeTo.World
		vf.ApplyAtCenterOfMass = true
		vf.Parent = root
		gravityForce = vf
	end

	local vf = gravityForce :: VectorForce
	local mass = getTotalMass(character)
	local g = Workspace.Gravity

	if currentMode == "ZeroG" then
		-- Compensate 68% of gravity for crisp tactical low-G leaps across drydock/debris
		vf.Enabled = true
		vf.Force = Vector3.new(0, mass * g * 0.68, 0)
	elseif currentMode == "Curved" then
		vf.Enabled = true
		vf.Force = Vector3.new(0, mass * g * 0.35, 0)
	else
		vf.Enabled = false
		vf.Force = Vector3.zero
	end
end

function ZeroGController.Start(character: Model): ()
	local ev = Net.GetEvent("GravityZoneChanged")
	ev.OnClientEvent:Connect(function(mode: "Normal" | "ZeroG" | "Curved")
		currentMode = mode
		updateForce(character)
	end)
	updateForce(character)
end

return ZeroGController
