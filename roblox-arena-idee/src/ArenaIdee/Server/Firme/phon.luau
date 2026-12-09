-- PHON (stella D, raggio): al primo uso e poi ogni 2 il phon ti vola accanto e parte "VRRRRR!" con la
-- barra del CALORE che sale. Davanti si accendono i cerchi del getto, poi soffia aria bollente a
-- folate: chi e' preso viene spinto indietro e i capelli gli si gonfiano come una nuvola di zucchero
-- filato. Quando la barra e' piena il phon trema, diventa rosso ("TROPPO CALDO!") e salta sul
-- nemico: sotto di lui il cerchio, poi "PFFUUSH!" in una nuvola di vapore.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOT = Color3.fromRGB(255, 120, 60)
	local FLUFF = Color3.fromRGB(255, 225, 240)
	local STEAM = Color3.fromRGB(240, 245, 250)

	local function blow(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local hot = G.fxColor(item.fx, HOT)
		local dir = S.dir(u, ps.aim)
		local dryer = S.model(item, { height = 2.4 })
		S.remove(dryer, 4.5)
		local heat, flying = 0, false
		local hair = {}
		local function nozzle()
			return u.root.Position + UP * 2 + Vector3.new(-dir.Z, 0, dir.X) * 2 + dir * 1.5
		end
		S.loop(function(dt, t)
			if not (dryer.Parent and u.alive and u.root) then
				return false
			end
			if not flying then
				local j = Vector3.new(math.sin(t * 60), math.cos(t * 47), 0) * heat * 0.25
				S.place(dryer, CFrame.lookAt(nozzle() + j, nozzle() + j + dir))
			end
			-- i capelli gonfi seguono la testa di chi e' stato preso
			for o, h in pairs(hair) do
				if o.alive and h.Parent then
					h.CFrame = CFrame.new(G.pos(o) + UP * (2.6 + h.Size.Y * 0.3))
				end
			end
			return true
		end, 4.5)
		S.say(dryer, "VRRRRR!", hot, 1)
		S.show("meter", dryer, { tx = "CALORE", c = hot, dur = 2.4 })
		for i = 1, 3 do
			S.warn(S.ground(nozzle() + dir * i * 6), 2 + i, 0.6, hot)
		end
		-- 5 folate (dopo l'avviso)
		for n = 1, 5 do
			G.after(0.6 + (n - 1) * 0.4, function()
				if not (u.alive and dryer.Parent) then
					return
				end
				heat = n / 5
				local from = nozzle()
				S.fx("cone", { c = hot:Lerp(Color3.new(1, 1, 1), 0.4), dir = dir, from = from, range = 20 })
				S.cone(u, from, dir, 20, 40, 2 * k, { knock = 28, fx = item.fx, bag = w })
				local list = G.targets(u.team, from, 20)
				for i = 1, #list do
					local o = list[i].u
					if G.flatDir(from, G.pos(o)):Dot(dir) > 0.94 then
						local h = hair[o]
						if not h then
							h = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.2, 1.5), color = FLUFF, mat = "Fabric", life = 4 })
							hair[o] = h
						end
						local s = 1.5 + n * 0.6
						h.Size = Vector3.new(s, s * 0.8, s)
					end
				end
			end, "phon")
		end
		G.after(2.6, function()
			if not (u.alive and dryer.Parent) then
				return
			end
			S.show("tint", dryer, { c = Color3.fromRGB(255, 40, 30), dur = 1.2 })
			S.say(dryer, "TROPPO CALDO!", hot, 1)
			local t = G.nearestEnemy(u.team, G.pos(u), 24)
			local land = S.ground(t and G.pos(t) or (G.pos(u) + dir * 12))
			S.warn(land, 4.5, 0.8, hot)
			flying = true
			S.fly(dryer, S.cf(dryer).Position, land + UP * 1.5, 0.8, 7, function()
				if u.alive then
					S.boom(u, land + UP, 4.5, 8 * k, { knock = 50, up = 30, fx = item.fx, bag = w, c = STEAM })
				end
				S.show("smoke", land, { c = STEAM, c2 = hot, n = 12, r = 5 })
				S.show("label", land + UP * 4, { tx = "PFFUUSH!", c = hot, size = 1.4 })
				for _, h in pairs(hair) do
					S.fade(h, 0.8)
				end
				S.remove(dryer)
			end, 3)
		end, "phon")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return blow(ps, item, w)
		end,
	}
end
