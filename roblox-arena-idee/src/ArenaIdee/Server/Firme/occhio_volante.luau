-- OCCHIO VOLANTE (stella H, summon): l'occhio galleggia e spara i raggi rallentanti come sempre, ma ogni
-- tanto si ferma e la pupilla diventa una SPIRALE ipnotica che gira ("GUARDAMI... GUARDAMI..."). Per terra
-- si accende il cono del suo sguardo: chi ci resta dentro si confonde e viene tirato verso l'occhio, poi
-- la palpebra si chiude di colpo e si riapre: "BLINK!", un lampo viola che respinge tutti lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 80, 255)
	local LID = Color3.fromRGB(230, 170, 160)

	local function hypno(me, t, rec)
		if me.hypno or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or VIOLET)
		me.hypno = true
		S.hold(me, 2.2)
		local d = G.flatDir(me.pos, G.pos(t))
		me.facing = d
		local H = S.height(me.model)
		local RANGE, DEG = 22, 55
		local eyeAt = me.pos + UP * (H * 0.55) + d * (H * 0.45)
		-- la spirale: un disco bianco con quattro bracci che girano
		local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.6, 2.6), color = Color3.fromRGB(250, 250, 250), neon = true, life = 2 })
		local arms = {}
		for i = 1, 4 do
			arms[i] = S.part({ size = Vector3.new(0.12, 0.25, 0.6 + i * 0.25), color = c, neon = true, life = 2 })
		end
		local lid = S.part({ shape = "Ball", size = Vector3.new(3, 0.2, 3), color = item.colors[1] or LID, life = 2 })
		S.say(me.model, "GUARDAMI... GUARDAMI...", c, 1.2)
		S.fx("cone", { c = c, dir = d, from = S.ground(me.pos), range = RANGE })
		for i = 1, 3 do
			S.warn(S.ground(me.pos + d * (i * 6)), 2 + i, 1.3, c)
		end
		local spin, lidOpen = 0, 0
		S.loop(function(dt, tt)
			if not (me.alive and disk.Parent) or tt > 1.9 then
				return false
			end
			spin = spin + dt * 9
			local base = CFrame.lookAt(eyeAt, eyeAt + d)
			disk.CFrame = base * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 4 do
				local a = spin + i * math.pi / 2
				arms[i].CFrame = base * CFrame.Angles(0, 0, a) * CFrame.new(0, (0.2 + i * 0.2), -0.1) * CFrame.Angles(0, math.pi / 2, 0)
			end
			-- la palpebra: chiusa tra 1,2 e 1,45 s
			local closed = (tt > 1.2 and tt < 1.45) and 1 or 0
			lidOpen = lidOpen + (closed - lidOpen) * math.min(1, dt * 25)
			lid.Size = Vector3.new(3, 0.2 + lidOpen * 2.8, 3)
			lid.CFrame = base * CFrame.new(0, 1.6 - lidOpen * 1.5, -0.2)
			return true
		end, 2)
		-- confusi e tirati verso l'occhio
		G.after(0.7, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("ring", eyeAt, { c = c, r = 5, n = 2 })
			local list = S.targets(me.team, me.pos, RANGE)
			for i = 1, #list do
				local x = list[i].u
				local to = G.flatDir(me.pos, G.pos(x))
				if to:Dot(d) >= math.cos(math.rad(DEG / 2)) then
					S.status(x, "confuse", 1.5, 1, me)
					G.knock(x, -to * 35 + UP * 5)
					S.show("glyphs", x, { tx = "@", c = c, n = 6 })
				end
			end
		end, "occhio_volante")
		G.after(1.45, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.flash(eyeAt, c, 10)
			S.show("label", eyeAt + UP * 3, { tx = "BLINK!", c = c, size = 1.2 })
			S.fx("cone", { c = c, dir = d, from = S.ground(me.pos), range = RANGE })
			S.cone(me, me.pos, d, RANGE, DEG, 11 * k, { knock = 45, up = 10, slow = 1.5, fx = item.fx, bag = rec })
			S.fade(disk, 0.3)
			S.fade(lid, 0.3)
			for i = 1, 4 do
				S.fade(arms[i], 0.3)
			end
		end, "occhio_volante")
		G.after(2.2, function()
			me.hypno = nil
		end, "occhio_volante")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 20,
				pause = 1.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return hypno(me, t, rec)
				end,
			}
		end,
	}
end
