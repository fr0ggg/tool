-- GOLEM (stella B): all'arrivo sei sassi si staccano dal terreno attorno al cerchio, volano dentro al
-- golem e lui si alza dalla terra con le rune accese. In battaglia alterna due mosse:
--  - BRACCIO-MACIGNO: carica il braccio indietro, se lo stacca (il braccio sparisce) e lo scaglia come un
--    macigno sul cerchio segnato; poi il macigno rotola indietro e il braccio "ricresce" con un CLACK.
--  - PESTONE: alza la gamba e pesta: una fila di colonne di pietra spunta una dopo l'altra verso il
--    nemico (ogni colonna ha il suo cerchio) e lo lancia in aria, poi le colonne sprofondano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 125, 120)
	local RUNE = Color3.fromRGB(110, 220, 255)

	-- le parti attaccate a un giunto (per far "sparire" il braccio)
	local function jointParts(model, name)
		local motor = nil
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("Motor6D") and d.Name == name then
				motor = d
				break
			end
		end
		if not motor or not motor.Part1 then
			return {}
		end
		local out = {}
		local roots = { motor.Part1 }
		local seen = {}
		local all = model:GetDescendants()
		while #roots > 0 do
			local j = table.remove(roots)
			if not seen[j] then
				seen[j] = true
				for _, d in ipairs(all) do
					if (d:IsA("Weld") or d:IsA("Motor6D")) and d.Part0 == j and d.Part1 then
						if d:IsA("Motor6D") then
							roots[#roots + 1] = d.Part1
						elseif d.Part1.Transparency < 1 then
							out[#out + 1] = { d.Part1, d.Part1.Transparency }
						end
					end
				end
			end
		end
		return out
	end

	local function armThrow(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 7, 4, 18)
		local rock = item.colors[1] or STONE
		local rune = item.colors[3] or RUNE
		S.hold(me, 3.6)
		local function done()
			me.busy = nil
			S.release(me)
		end
		local f = G.flatDir(me.pos, G.pos(t))
		me.facing = f
		local side = Vector3.new(-f.Z, 0, f.X)
		-- carica il braccio indietro
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-70), 0, 0), 0.35)
		S.say(model, "GRRR-CRACK!", rune, 0.8)
		local at = S.ground(G.pos(t))
		local B = math.clamp(h * 0.35, 2.5, 6)
		S.warn(at, B * 0.5 + 2.5, 0.9, Color3.fromRGB(255, 120, 60))
		local arm = jointParts(model, "ArmR")
		S.seq({
			{ 0.4, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				-- il braccio si stacca: sparisce dal corpo e diventa un macigno
				for i = 1, #arm do
					if arm[i][1].Parent then
						arm[i][1].Transparency = 1
					end
				end
				local shoulder = me.pos + UP * (h * 0.75) + side * (h * 0.3)
				S.fx("poof", { pos = shoulder, r = 2, c = rock })
				local boulder = S.part({ size = Vector3.new(B, B * 1.3, B), cf = CFrame.new(shoulder), color = rock, mat = "Slate", life = 3.4 })
				local glow = S.part({ size = Vector3.new(B * 0.3, B * 1.32, B * 0.3), cf = CFrame.new(shoulder), color = rune, neon = true, life = 3.4 })
				S.pose(model, "ArmR", CFrame.Angles(math.rad(60), 0, 0), 0.15)
				S.anim(0.5, function(a)
					if glow.Parent and boulder.Parent then
						glow.CFrame = boulder.CFrame * CFrame.new(0, 0, -B * 0.4)
					end
				end)
				S.fly(boulder, shoulder, at + UP * (B * 0.5), 0.55, 7, function()
					if not S.alive(rec) then
						S.remove(boulder)
						S.remove(glow)
						return
					end
					S.fx("crater", { pos = at, r = B })
					S.shake(at, 1.6)
					S.hit(me, at, B * 0.5 + 2.5, 12 * k, { knock = 55, up = 20, fx = item.fx, bag = rec })
					S.show("label", at + UP * 5, { tx = "SBONK!", c = rune })
					glow.CFrame = boulder.CFrame * CFrame.new(0, 0, -B * 0.4)
					-- il macigno rotola indietro e il braccio ricresce
					S.seq({ { 0.7, function()
						if not (boulder.Parent and me.alive) then
							S.remove(boulder)
							S.remove(glow)
							for i = 1, #arm do
								if arm[i][1].Parent then
									arm[i][1].Transparency = arm[i][2]
								end
							end
							done()
							return
						end
						S.remove(glow)
						local back = me.pos + UP * (h * 0.75) + side * (h * 0.3)
						S.fly(boulder, boulder.Position, back, 0.6, 2, function()
							S.remove(boulder)
							for i = 1, #arm do
								if arm[i][1].Parent then
									arm[i][1].Transparency = arm[i][2]
								end
							end
							if model.Parent then
								S.pose(model, "ArmR", CFrame.new(), 0.2)
								S.say(model, "CLACK!", rune, 0.6)
								S.show("tint", model, { c = rune, dur = 0.5 })
							end
							done()
						end, -3)
					end } })
				end, 2)
			end },
		})
	end

	local function stomp(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 7, 4, 18)
		local rock = item.colors[2] or STONE
		local rune = item.colors[3] or RUNE
		S.hold(me, 3)
		local f = G.flatDir(me.pos, G.pos(t))
		me.facing = f
		local dist = math.clamp((G.pos(t) - me.pos).Magnitude + 3, 8, 26)
		local N = 5
		local spots = {}
		for i = 1, N do
			spots[i] = S.ground(me.pos + f * (h * 0.4 + dist * i / N))
			S.warn(spots[i], 2.8, 0.75 + i * 0.12, rune)
		end
		S.pose(model, "LegR", CFrame.Angles(math.rad(70), 0, 0), 0.4)
		S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(40)), 0.4)
		S.say(model, "HUUUMPF...", rune, 0.7)
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					me.busy = nil
					S.release(me)
					return
				end
				S.pose(model, "LegR", CFrame.new(), 0.08)
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.fx("quake", { pos = me.pos, r = h + 4, big = true })
				S.say(model, "BOOOM!", rune, 0.7)
				local seen = {}
				for i = 1, N do
					G.after(0.05 + i * 0.12, function()
						if not S.alive(rec) then
							return
						end
						local sp = spots[i]
						local H = 3 + i * 0.8
						local col = S.part({ size = Vector3.new(2.6, H, 2.6), cf = CFrame.new(sp - UP * H * 0.5) * CFrame.Angles(0, i, 0), color = rock, mat = "Slate", life = 2.4 })
						S.fx("uproot", { pos = sp, r = 2 })
						S.anim(0.15, function(a)
							if col.Parent then
								col.CFrame = CFrame.new(sp + UP * (H * (a - 0.5))) * CFrame.Angles(0, i, 0)
							end
						end)
						local _, list = S.hit(me, sp, 2.8, 8 * k, { knock = 20, up = 60, skip = seen, bag = rec })
						for j = 1, #list do
							seen[list[j].u] = true
						end
						G.after(1.2, function()
							if col.Parent then
								local cf = col.CFrame
								S.anim(0.5, function(a)
									if col.Parent then
										col.CFrame = cf - UP * (H * a)
									end
								end, function()
									S.remove(col)
								end)
							end
						end, "colonne")
					end, "colonne")
				end
			end },
			{ 1.8, function()
				me.busy = nil
				S.release(me)
			end },
		})
	end

	return {
		onSpawn = function(rec)
			-- si forma: i sassi del terreno volano dentro al golem (niente danni)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local h = math.clamp(me.height or 7, 4, 18)
					local c = rec.item.colors[1] or STONE
					local h0 = me.hover or 0
					S.hold(me, 1.5)
					me.hover = h0 - h
					for i = 1, 6 do
						local ang = i * math.pi / 3
						local from = S.ground(me.pos + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (h * 0.9 + 3))
						local s = 1 + (i % 3) * 0.5
						local r = S.part({ size = Vector3.new(s, s, s), cf = CFrame.new(from), color = c, mat = "Slate", life = 1.6 })
						S.fx("uproot", { pos = from, r = 1.5 })
						G.after(0.1 * i, function()
							if r.Parent then
								S.fly(r, from, me.pos + UP * (h * 0.5), 0.6, 4, function()
									S.remove(r)
									S.fx("poof", { pos = me.pos + UP * (h * 0.5), r = 1.5, c = c })
								end, 1)
							end
						end, "golem")
					end
					S.anim(1.3, function(a)
						if me.alive then
							me.hover = h0 - h * (1 - S.ease.out(a))
						end
					end, function()
						if me.alive and me.model then
							S.say(me.model, "GROOOM!", RUNE, 1)
							S.show("tint", me.model, { c = RUNE, dur = 0.8 })
						end
					end)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 3.2,
				next = G.now() + 1.8,
				fn = function(me, t)
					if me.busy or not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					me.busy = true
					me.dash = nil
					me.gm = (me.gm or 0) + 1
					if me.gm % 2 == 1 then
						armThrow(me, t, rec)
					else
						stomp(me, t, rec)
					end
					return true
				end,
			}
		end,
	}
end
