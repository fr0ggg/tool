-- SMILODONTE (stella D, creatura): la tigre preistorica arriva chiusa in un blocco di ghiaccio che si crepa e
-- scoppia ("CRACK!"): lei si scrolla di dosso i pezzi. In battaglia si impenna e pianta i due dentoni nel
-- terreno: due crepe corrono a zig-zag verso il nemico (le righe si accendono prima) e dove si
-- incontrano la terra salta in aria con una fila di sassi appuntiti: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(180, 230, 255)
	local BONE = Color3.fromRGB(245, 235, 210)
	local CRACK = Color3.fromRGB(40, 30, 25)

	local function stab(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
		local h = math.clamp(me.height or 3, 2, 10)
		S.hold(me, 2.6)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local side = Vector3.new(-dir.Z, 0, dir.X)
		-- i due dentoni (cunei) davanti al muso: si alzano e poi calano piantandosi in terra
		local fangs = {}
		for i = 1, 2 do
			fangs[i] = S.part({ shape = "Wedge", size = Vector3.new(0.35, h * 0.5, 0.5), color = item.colors[2] or BONE, life = 2.6 })
		end
		local mouth = me.pos + dir * ((me.radius or 1.5) + 0.6)
		S.say(model, "GRRRAAH!", BONE, 0.8)
		S.pose(model, "LegFL", CFrame.Angles(math.rad(-60), 0, 0), 0.3)
		S.pose(model, "LegFR", CFrame.Angles(math.rad(-60), 0, 0), 0.3)
		S.anim(0.75, function(a)
			local y = (a < 0.7) and (h * 0.6 + a * h * 0.5) or (h * 0.95 - (a - 0.7) / 0.3 * h * 0.95)
			for i = 1, 2 do
				if fangs[i].Parent then
					local p = mouth + side * ((i == 1) and -0.6 or 0.6) + UP * math.max(y, h * 0.2)
					fangs[i].CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(math.pi, 0, 0)
				end
			end
		end)
		-- le righe delle due crepe (avviso), poi le crepe che corrono
		local goal = S.ground(G.pos(t))
		local len = (goal - mouth).Magnitude
		for i = 1, 2 do
			local sgn = (i == 1) and -1 or 1
			local pts = { mouth + side * sgn * 0.6 }
			for j = 1, 4 do
				local f = j / 4
				local off = (j < 4) and sgn * ((j % 2 == 1) and 2.2 or 0.8) or 0
				pts[j + 1] = S.ground(mouth:Lerp(goal, f) + side * off)
			end
			for j = 1, 4 do
				local a0, b0 = pts[j], pts[j + 1]
				S.part({ size = Vector3.new(0.4, 0.06, (b0 - a0).Magnitude), cf = CFrame.lookAt((a0 + b0) / 2 + UP * 0.05, (b0 + UP * 0.05)), color = c, neon = true, transp = 0.5, life = 0.75 })
				G.after(0.75 + j * 0.08, function()
					S.part({ size = Vector3.new(0.7, 0.12, (b0 - a0).Magnitude), cf = CFrame.lookAt((a0 + b0) / 2 + UP * 0.06, (b0 + UP * 0.06)), color = CRACK, mat = "Slate", life = 1.6 })
					S.fx("thud", { pos = b0, r = 1.5 })
				end, "smilodonte")
			end
		end
		S.warn(goal, 3.5, 1.1, c)
		S.seq({
			{ 0.75, function()
				S.fx("quake", { pos = mouth, r = 8 })
				S.show("shake", mouth, { r = 20, size = 0.8 })
			end },
			{ 1.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("spikes", { pos = goal, r = 3.5, c = Color3.fromRGB(150, 130, 110) })
				S.fx("uproot", { pos = goal, r = 3.5 })
				S.show("label", goal + UP * 4, { tx = "CRAC!", c = c })
				S.hit(me, goal, 3.5, 10 * k, { knock = 15, up = 60, fx = item.fx, bag = rec })
				if len > 8 then
					S.hit(me, mouth:Lerp(goal, 0.5), 2.2, 3 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
				end
			end },
			{ 1.6, function()
				S.fade(fangs[1], 0.3)
				S.fade(fangs[2], 0.3)
				if model.Parent then
					S.pose(model, "LegFL", CFrame.new(), 0.3)
					S.pose(model, "LegFR", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for i = 1, #rec.units do
				local me = rec.units[i]
				if me.model and me.model.Parent then
					local h = math.clamp(me.height or 3, 2, 10)
					local r = math.clamp((me.radius or 1.5) * 2.4, 3, 12)
					S.hold(me, 1.2)
					local block = S.part({ size = Vector3.new(r, h * 1.2, r), cf = CFrame.new(me.pos + UP * h * 0.6), color = ICE, mat = "Ice", transp = 0.35, life = 1.3 })
					S.say(me.pos + UP * (h + 1), "crk... crk...", ICE, 0.9)
					S.anim(0.9, function(a)
						if block.Parent then
							block.CFrame = CFrame.new(me.pos + UP * h * 0.6) * CFrame.Angles(0, math.sin(a * 50) * 0.04 * a, 0)
						end
					end, function()
						S.remove(block)
						S.show("props", me.pos + UP * h * 0.6, { mode = "box", c = ICE, n = 10, r = r, size = 0.8 })
						S.show("label", me.pos + UP * (h + 1), { tx = "CRACK!", c = ICE })
						S.say(me.model, "BRRR!", ICE, 0.7)
						-- si scrolla: il muso oscilla di qua e di la'
						local f0 = me.facing
						S.anim(0.5, function(a)
							if me.alive and f0 then
								local wob = math.sin(a * 40) * 0.5 * (1 - a)
								me.facing = (f0 + Vector3.new(-f0.Z, 0, f0.X) * wob).Unit
							end
						end)
					end)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 26,
				pause = 2.2,
				fn = function(me, t)
					return stab(me, t, rec)
				end,
			}
		end,
	}
end
