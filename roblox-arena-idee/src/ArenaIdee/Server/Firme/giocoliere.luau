-- GIOCOLIERE (stella F, arma): le tre palline restano. Al primo colpo e poi ogni sesto fai la CASCATA:
-- sopra le tue mani le palline girano a otto sempre piu' veloci ("OPLA! OPLA!") mentre attorno al nemico
-- si accendono tre cerchi. Le lanci altissime e ricadono una per cerchio; poi il GRAN FINALE: una clava
-- da giocoliere vola girando dritta sul nemico ("TOC!", stordito) e tu fai l'inchino tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLUB = Color3.fromRGB(250, 250, 250)
	local STAR = Color3.fromRGB(255, 220, 80)

	local function cascade(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local cols = item.colors
		local foe = S.enemy(u, 40)
		local dir = foe and G.flatDir(G.pos(u), G.pos(foe)) or S.dir(u, ps.aim)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 16, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local n = math.clamp(3 + math.floor((item.count or 1) - 1), 3, 5)
		item.ready = math.max(item.ready or 0, G.now() + 2.8)
		-- le palline che girano a otto sopra le mani
		local balls = {}
		for i = 1, n do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cols[((i - 1) % 3) + 1] or STAR, life = 1.6 })
		end
		local thrown = false
		S.loop(function(dt, t)
			if thrown or not (u.alive and u.root) then
				return false
			end
			local p = u.root.Position + dir * 1.2
			local speed = 6 + t * 8
			for i = 1, n do
				local a = t * speed + i * math.pi * 2 / n
				local b = balls[i]
				if b.Parent then
					b.CFrame = CFrame.new(p + side * math.sin(a) * 1.4 + UP * (2.5 + math.abs(math.sin(a * 0.5)) * 2.5))
				end
			end
			return true
		end, 2)
		S.say(u.model, "OPLA! OPLA!", STAR, 0.9)
		local spots = {}
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3
			spots[i] = S.ground(P + (side * math.cos(a) + dir * math.sin(a)) * 2.5)
			S.warn(spots[i], 3, 0.9 + i * 0.15, cols[i] or STAR)
		end
		-- lancio in alto: una pallina per cerchio
		S.seq({ { 0.9, function()
			thrown = true
			for i = 1, n do
				local b = balls[i]
				local spot = spots[((i - 1) % 3) + 1]
				if b.Parent then
					S.fly(b, b.Position, spot + UP * 0.5, 0.45 + i * 0.12, 12, function()
						S.remove(b)
						if u.alive and i <= 3 then
							S.fx("pop", { pos = spot, r = 3, c = b.Color })
							S.hit(u, spot, 3, 4 * k, { knock = 15, fx = item.fx, bag = w })
						end
					end)
				end
			end
		end } })
		-- gran finale: la clava che gira
		S.seq({
			{ 1.6, function()
				if not (u.alive and u.root) then
					return
				end
				P = foe and foe.alive and S.ground(G.pos(foe)) or P
				S.say(u.model, "GRAN FINALE!", STAR, 0.7)
				S.warn(P, 3.5, 0.6, STAR)
			end },
			{ 2.2, function()
				if not (u.alive and u.root) then
					return
				end
				local club = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.5, 0.5), color = CLUB, life = 0.6 })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cols[1] or STAR, life = 0.6 })
				local from = G.pos(u) + UP * 1.5
				S.anim(0.25, function(a)
					local p = from:Lerp(P + UP * 1.5, a)
					local cf = CFrame.new(p) * CFrame.fromAxisAngle(side, a * 12)
					club.CFrame = cf
					knob.CFrame = cf * CFrame.new(1.2, 0, 0)
				end, function()
					S.remove(club)
					S.remove(knob)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 4, { tx = "TOC!", c = STAR })
					S.hit(u, P, 3.5, 5 * k, { knock = 25, stun = 0.8, fx = item.fx, bag = w })
					S.say(u.model, "TA-DAAN!", STAR, 0.8)
					S.show("confetti", G.pos(u) + UP * 3, { c = cols[1], c2 = cols[2], n = 20 })
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return cascade(ps, item, w)
		end,
	}
end
