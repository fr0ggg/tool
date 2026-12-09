-- DENTISTA (stella D, arma): le trapanate normali restano. Al primo colpo e poi ogni 12, "APRA LA
-- BOCCA!": il trapano ronza fortissimo ("VVVZZZ!") e attorno a te si accende un cerchio; chi c'e' dentro
-- si spaventa ("AAAH!") e scappa all'indietro. Poi il dentista punta il nemico piu' vicino (cerchio
-- argento sotto di lui) e gli mette un APPARECCHIO d'acciaio: un anello lucido con i dentini che gli
-- resta attorno alla testa, lo rende lento e lo fa borbottare "MMMF!". Alla fine l'apparecchio salta
-- via con un "PING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local MINT = Color3.fromRGB(150, 240, 220)

	local function braces(u, t, item, w, k)
		S.show("label", t, { tx = "MMMF!", c = STEEL })
		S.hitOne(u, t, 6 * k, { fx = item.fx, knock = 5, slow = 3, bag = w })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 2.6), color = STEEL, mat = "Metal", life = 3.4 })
		local teeth = {}
		for i = 1, 4 do
			teeth[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.35), color = Color3.fromRGB(250, 250, 245), life = 3.4 })
		end
		local mm = 0
		S.loop(function(dt, tt)
			if not (t.alive and t.root and ring.Parent) or tt > 3 then
				if ring.Parent then
					S.say(ring, "PING!", STEEL, 0.6)
					S.fly(ring, ring.Position, ring.Position + UP * 4 + Vector3.new(2, 0, 1), 0.5, 2, function()
						S.remove(ring)
					end, 2)
				end
				for i = 1, 4 do
					S.remove(teeth[i])
				end
				return false
			end
			local head = G.pos(t) + UP * ((t.height or 5) * 0.35 + 0.8)
			ring.CFrame = CFrame.new(head) * CFrame.Angles(0, tt * 2, math.pi / 2)
			for i = 1, 4 do
				local a = tt * 2 + i * math.pi / 2
				teeth[i].CFrame = CFrame.new(head + Vector3.new(math.cos(a) * 1.3, 0, math.sin(a) * 1.3))
			end
			if tt > mm then
				mm = tt + 1
				S.say(head + UP, "MMMF!", STEEL, 0.6)
			end
			return true
		end, 4)
	end

	local function drill(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MINT)
		local R = 7
		S.say(u.model, "VVVZZZ!", c, 0.8)
		S.show("glyphs", u, { tx = "Z", c = c, mode = "burst" })
		local center = S.ground(G.pos(u))
		S.warn(center, R, 0.6, c)
		-- la punta del trapano che gira fortissimo davanti a te
		local bit = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.35, 0.35), color = STEEL, mat = "Metal", neon = false, life = 0.8 })
		S.anim(0.7, function(a)
			if bit.Parent and u.alive and u.root then
				local d = S.dir(u, ps.aim)
				local p = G.pos(u) + d * 2.4 + UP * 0.8
				bit.CFrame = S.face(p, d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 60, 0, 0)
			end
		end)
		S.seq({
			-- paura: tutti scappano all'indietro
			{ 0.6, function()
				if not u.alive then
					return
				end
				local list = S.targets(u.team, center, R)
				for i = 1, #list do
					S.show("label", list[i].u, { tx = "AAAH!", c = c })
				end
				S.hit(u, center, R, 3 * k, { fx = item.fx, knock = 55, bag = w })
				S.fx("pulse", { c = c, pos = center, r = R })
			end },
			-- l'apparecchio sul piu' vicino
			{ 0.9, function()
				if not u.alive then
					return
				end
				local t = S.enemy(u, 22)
				if not t then
					return
				end
				local spot = S.ground(G.pos(t))
				S.warn(spot, 3, 0.6, STEEL)
				S.say(u.model, "APRA LA BOCCA!", STEEL, 0.9)
				G.after(0.6, function()
					if not (u.alive and t.alive) then
						return
					end
					local d = G.pos(t) - spot
					if Vector3.new(d.X, 0, d.Z).Magnitude <= 3 + (t.radius or 1) then
						S.fx("beamhit", { c = STEEL, pos = G.pos(t) + UP })
						braces(u, t, item, w, k)
					else
						S.show("label", spot + UP * 3, { tx = "SCAPPATO!", c = STEEL })
					end
				end, "dentista")
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 12 ~= 1 then
				return false
			end
			return drill(ps, item, w)
		end,
	}
end
