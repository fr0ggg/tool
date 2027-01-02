--[[
	RigAnimator: animazione procedurale di un personaggio.
	Scrive direttamente Motor6D.Transform a ogni frame (dopo l'Animator),
	quindi non serve caricare nessuna animazione su Roblox.

	Lo spostamento nello spazio passa dal giunto radice: l'HumanoidRootPart
	resta fermo (ancorato dal server) e il corpo viene mosso solo visivamente.
]]

local RigAnimator = {}

local rad = math.rad

local MOTORS = {
	W = "Waist",
	N = "Neck",
	RS = "RightShoulder",
	RE = "RightElbow",
	RW = "RightWrist",
	LS = "LeftShoulder",
	LE = "LeftElbow",
	LW = "LeftWrist",
	RH = "RightHip",
	RK = "RightKnee",
	RA = "RightAnkle",
	LH = "LeftHip",
	LK = "LeftKnee",
	LA = "LeftAnkle",
	G = "EclipseGrip",
	G2 = "EclipseGrip2",
}

local IDENTITY = CFrame.new()

function RigAnimator.new(character)
	local self = {}

	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local motors = {}
	local rootMotor = nil

	local list = character:GetDescendants()
	for i = 1, #list do
		local d = list[i]
		if d:IsA("Motor6D") then
			if hrp and (d.Part0 == hrp or d.Part1 == hrp) then
				rootMotor = d
			else
				motors[d.Name] = d
			end
		end
	end

	local isR15 = false
	if humanoid and humanoid.RigType == Enum.HumanoidRigType.R15 then
		isR15 = true
	end

	self.character = character
	self.humanoid = humanoid
	self.hrp = hrp
	self.isR15 = isR15
	self.valid = hrp ~= nil and rootMotor ~= nil

	function self.register(name, motor)
		motors[name] = motor
	end

	function self.part(name)
		return character:FindFirstChild(name)
	end

	-- la mano destra (R15) o il braccio destro (R6)
	function self.rightHand()
		return character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	end

	function self.leftHand()
		return character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")
	end

	-- centro del busto, per camera ed effetti
	function self.center()
		local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
		if torso then
			return torso.Position
		end
		if hrp then
			return hrp.Position
		end
		return Vector3.new(0, 0, 0)
	end

	function self.alive()
		if not character.Parent or not hrp or not hrp.Parent then
			return false
		end
		if rootMotor == nil or rootMotor.Parent == nil then
			return false
		end
		return true
	end

	-- rootCF = dove dovrebbe trovarsi l'HumanoidRootPart (mondo)
	-- pose   = tabella giunto -> {x, y, z} in gradi (+ Gcf / G2cf: CFrame delle impugnature)
	function self.apply(rootCF, pose)
		if not self.alive() then
			return
		end
		local c0 = rootMotor.C0
		local t = c0:Inverse() * hrp.CFrame:Inverse() * rootCF * c0
		if isR15 then
			local ro = pose.Ro
			if ro then
				t = t * CFrame.fromEulerAnglesYXZ(rad(ro[1]), rad(ro[2]), rad(ro[3]))
			end
		end
		rootMotor.Transform = t
		if not isR15 then
			-- R6: i giunti hanno assi diversi, muovo solo il corpo intero
			local grip = motors.EclipseGrip
			if grip and grip.Parent and pose.Gcf then
				grip.Transform = pose.Gcf
			end
			local grip2 = motors.EclipseGrip2
			if grip2 and grip2.Parent and pose.G2cf then
				grip2.Transform = pose.G2cf
			end
			return
		end
		for key, name in pairs(MOTORS) do
			local m = motors[name]
			local r = pose[key]
			if m and r and m.Parent then
				m.Transform = CFrame.fromEulerAnglesYXZ(rad(r[1]), rad(r[2]), rad(r[3]))
			end
		end
		-- impugnature: rotazione gia' pronta (vedi Cutscene)
		local grip = motors.EclipseGrip
		if grip and grip.Parent and pose.Gcf then
			grip.Transform = pose.Gcf
		end
		local grip2 = motors.EclipseGrip2
		if grip2 and grip2.Parent and pose.G2cf then
			grip2.Transform = pose.G2cf
		end
	end

	function self.reset()
		if rootMotor and rootMotor.Parent then
			rootMotor.Transform = IDENTITY
		end
		for _, m in pairs(motors) do
			if m.Parent then
				m.Transform = IDENTITY
			end
		end
	end

	return self
end

return RigAnimator
