-- MAMMUT (stella B): il mammut alza la proboscide ("BAAOOOH!") e avanza con tre passi pesanti che fanno
-- tremare il suolo: ogni passo lascia un'impronta di ghiaccio (prima pallida, poi lucida) su cui chi passa
-- scivola via. Poi abbassa la testa (davanti a lui si accende il cerchio d'avviso) e usa le zanne curve
-- come una pala: chi e' davanti viene raccolto e lanciato in aria all'indietro, sopra la sua groppa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local FUR = Color3.fromRGB(150, 100, 60)

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 7, 4, 16)
		local c = G.fxColor(item.fx, ICE)
		me.busy = true
		me.dash = nil
		S.hold(me, 4.2)
		local function done()
			me.busy = nil
			S.release(me)
			if model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.3)
			end
		end
		local f = G.flatDir(me.pos, G.pos(t))
		me.facing = f
		-- 1) proboscide alzata e barrito
		S.pose(model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.3)
		S.say(model, "BAAOOOH!", c, 0.9)
		S.show("glyphs", model, { tx = "!", c = c, n = 3, dur = 0.6, mode = "burst" })
		-- impronte di ghiaccio: si accendono dopo 0,5 s e fanno scivolare
		local prints = {}
		local slipped = {}
		local side = Vector3.new(-f.Z, 0, f.X)
		S.loop(function(dt, tm)
			if not S.alive(rec) then
				for i = 1, #prints do
					S.remove(prints[i].p)
				end
				return false
			end
			local now = G.now()
			local any = false
			for i = 1, #prints do
				local pr = prints[i]
				if pr.p.Parent then
					any = true
					local live = now - pr.born >= 0.5
					pr.p.Transparency = live and 0.15 or 0.65
					if live then
						for _, e in ipairs(G.targets(me.team, pr.pos, 2.2)) do
							local o = e.u
							if not slipped[o] then
								slipped[o] = true
								S.hitOne(me, o, 3 * k, { knock = 0, slow = 1.5, bag = rec })
								local dir = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5)
								if dir.Magnitude < 0.1 then
									dir = side
								end
								G.knock(o, dir.Unit * 50 + UP * 12)
								S.say(G.pos(o) + UP * 3, "SCIVOLA!", c, 0.7)
								G.after(1.5, function()
									slipped[o] = nil
								end, "impronte")
							end
						end
					end
				end
			end
			return any or tm < 1.5
		end, 6)
		-- 2) tre passi pesanti
		for i = 0, 2 do
			G.after(0.35 + i * 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				local to = S.ground(from + f * 2.5)
				S.anim(0.25, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a))
						me.hover = math.sin(a * math.pi) * 0.6
					end
				end, function()
					if not me.alive then
						return
					end
					me.hover = 0
					S.fx("quake", { pos = me.pos, r = h })
					S.say(model, "TUMM", FUR, 0.3)
					local fp = S.ground(me.pos + side * ((i % 2 == 0) and 1 or -1) * h * 0.3)
					local p = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.6, 2.6), cf = CFrame.new(fp + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Ice", transp = 0.65, life = 4 })
					prints[#prints + 1] = { p = p, pos = fp, born = G.now() }
				end)
			end, "passi")
		end
		local scoopAt
		S.seq({
			-- 3) testa giu': cerchio d'avviso davanti
			{ 1.45, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				me.facing = t.alive and G.flatDir(me.pos, G.pos(t)) or f
				scoopAt = S.ground(me.pos + me.facing * (h * 0.6 + 3))
				S.warn(scoopAt, 5, 0.7, c)
				S.pose(model, "Head", CFrame.Angles(math.rad(35), 0, 0), 0.6)
				S.say(model, "HMMMF...", FUR, 0.6)
			end },
			-- 4) la pala di zanne: su e all'indietro
			{ 2.15, function()
				if not (me.alive and S.alive(rec) and scoopAt) then
					done()
					return
				end
				S.pose(model, "Head", CFrame.Angles(math.rad(-50), 0, 0), 0.12)
				S.fx("uproot", { pos = scoopAt, r = 4 })
				S.show("props", scoopAt, { c = Color3.fromRGB(240, 250, 255), n = 10, mode = "cube" })
				local _, list = S.hit(me, scoopAt, 5, 10 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					G.knock(o, -me.facing * 45 + UP * 75)
					S.status(o, "slow", 2, 0.5, me)
				end
				S.show("label", scoopAt + UP * 4, { tx = #list > 0 and "SCOOP!" or "SWOOSH", c = c })
			end },
			{ 2.8, function()
				if me.alive and model.Parent then
					S.say(model, "PRUU-UH!", c, 0.6)
				end
				done()
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.5,
				next = G.now() + 1,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
