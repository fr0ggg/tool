-- PADELLA (stella C, arma): le padellate normali restano. Al primo colpo e poi ogni terzo, "PADELLATA!":
-- sopra la tua testa compare una padella gigante che si alza all'indietro tremando, e davanti a te si
-- accende il cerchio. Poi cala di piatto: "DONG!", la padella vibra (anelli che si allargano dal punto
-- del colpo) e chi c'era sotto resta stordito con tre uccellini gialli che gli girano attorno alla testa
-- ("cip cip!"). Se la padella cade a vuoto rimbalza per terra con un "DOING..." e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BIRD = Color3.fromRGB(255, 220, 60)
	local BEAK = Color3.fromRGB(255, 140, 40)
	local RING = Color3.fromRGB(255, 250, 220)

	-- tre uccellini che girano sopra la testa del nemico
	local function birds(o, secs)
		local list = {}
		for i = 1, 3 do
			local body = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.6, 0.7), color = BIRD, life = secs + 0.2 })
			local beak = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.2, 0.35), color = BEAK, life = secs + 0.2 })
			local wing = S.part({ size = Vector3.new(0.9, 0.08, 0.35), color = BIRD, life = secs + 0.2 })
			list[i] = { body, beak, wing }
		end
		S.say(G.pos(o) + UP * 4, "cip cip!", BIRD, 1)
		S.anim(secs, function(a)
			if not o.alive then
				return
			end
			local head = G.pos(o) + UP * (2.8 + (o.height or 0) * 0.1)
			for i = 1, 3 do
				local ang = a * secs * 7 + i * math.pi * 2 / 3
				local p = head + Vector3.new(math.cos(ang) * 1.6, math.sin(a * 25 + i) * 0.2, math.sin(ang) * 1.6)
				local fwd = Vector3.new(-math.sin(ang), 0, math.cos(ang))
				local cf = CFrame.lookAt(p, p + fwd)
				local b = list[i]
				if b[1].Parent then
					b[1].CFrame = cf
					b[2].CFrame = cf * CFrame.new(0, 0, -0.45)
					b[3].CFrame = cf * CFrame.Angles(0, 0, math.sin(a * 60 + i) * 0.6)
				end
			end
		end, function()
			for i = 1, 3 do
				for j = 1, 3 do
					S.remove(list[i][j])
				end
			end
		end)
	end

	local function bigPan(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or Color3.fromRGB(40, 40, 45)
		local dir = S.dir(u, ps.aim)
		local spot = S.ground(G.pos(u) + dir * 5.5)
		local r = 4.5
		item.ready = math.max(item.ready or 0, G.now() + 1.3)
		S.say(u.model, "PADELLATA!", RING, 0.8)
		S.warn(spot, r, 0.7, BIRD)
		local pan = S.prop("pan", "pan", { c, item.colors[2] or c }, 4.5)
		S.remove(pan, 3)
		-- si alza dietro la testa tremando (0,7 s), poi cala sul cerchio
		S.anim(0.7, function(a)
			if not (pan.Parent and u.alive and u.root) then
				return
			end
			local p = G.pos(u) + UP * (4 + 2 * a) - dir * (1.5 * a)
			local shake = math.sin(a * 50) * 0.08 * a
			S.place(pan, S.face(p, dir) * CFrame.Angles(math.rad(70) * a + shake, 0, shake))
		end, function()
			if not pan.Parent then
				return
			end
			local from = S.cf(pan)
			S.anim(0.14, function(a)
				if pan.Parent then
					local p = from.Position:Lerp(spot + UP * 0.6, a)
					S.place(pan, S.face(p, dir) * CFrame.Angles(math.rad(70) - math.rad(160) * a, 0, 0))
				end
			end, function()
				if not (u.alive and pan.Parent) then
					S.remove(pan)
					return
				end
				local n, list = S.hit(u, spot, r, 14 * k, { knock = 8, fx = item.fx, bag = w })
				S.show("ring", spot + UP * 0.5, { c = RING, r = r * 2, n = 3 })
				S.show("label", spot + UP * 4, { tx = "DONG!", c = RING })
				S.shake(spot, 1)
				-- la padella vibra
				local base = S.cf(pan)
				S.anim(0.5, function(a)
					if pan.Parent then
						S.place(pan, base * CFrame.Angles(math.sin(a * 70) * 0.12 * (1 - a), 0, 0))
					end
				end, function()
					S.fade(pan, 0.4)
				end)
				for i = 1, math.min(n, 4) do
					local o = list[i].u
					S.status(o, "stun", 1.4, 1, u)
					birds(o, 1.6)
				end
				if n == 0 then
					S.say(spot + UP * 2, "DOING...", RING, 0.8)
					S.fly(pan, spot + UP * 0.6, spot + dir * 3 + UP * 0.6, 0.45, 2)
				end
			end)
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return bigPan(ps, item, w)
		end,
	}
end
