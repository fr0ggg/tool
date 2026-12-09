-- MOTOSEGA (stella I, melee): i quattro tagli rumorosi restano. Al primo colpo e poi ogni cinque la
-- motosega ti scappa di mano, "BRRRUM!", e corre da sola in tondo attorno ai piedi del nemico come nei
-- cartoni: sul pavimento si disegna un cerchio tratteggiato (l'avviso) e salta su la segatura, "ZZZIIIP!".
-- Quando il cerchio si chiude il pezzo di pavimento ritagliato sprofonda e poi schizza su come un
-- tappo di spumante, "TAPPO!", sparando in aria il nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(225, 195, 140)
	local FLOOR = Color3.fromRGB(150, 115, 75)
	local NSEG = 12

	local function cut(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cO = item.colors[1] or Color3.fromRGB(240, 120, 30)
		local cL = G.fxColor(item.fx, Color3.fromRGB(255, 240, 120))
		local P = S.ground(G.pos(e))
		local R = 4.2 * sz
		local saw = S.prop("chainsaw", "", { cO, item.colors[2] or Color3.fromRGB(30, 30, 30), item.colors[3] or Color3.fromRGB(180, 185, 190) }, 3)
		S.remove(saw, 3.2)
		local segs = {}
		for i = 1, NSEG do
			local a0 = (i - 0.5) / NSEG * math.pi * 2
			local p = P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * R + UP * 0.1
			local tang = Vector3.new(-math.sin(a0), 0, math.cos(a0))
			segs[i] = S.part({ size = Vector3.new(0.25, 0.1, R * 0.32), color = cL, neon = true, transp = 1, life = 3.2, cf = CFrame.lookAt(p, p + tang) })
		end
		local plug = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 2 - 0.4, R * 2 - 0.4), color = FLOOR, mat = "WoodPlanks", transp = 1, life = 3.2 })
		local st = { ang = 0, y = 0, flip = 0, run = true }
		local start = G.pos(u)
		S.loop(function(dt, t)
			if not saw.Parent then
				return false
			end
			if st.run then
				local r = R * math.min(1, t / 0.25)
				local p = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * r + UP * 1.2
				if t < 0.25 then
					p = start:Lerp(p, t / 0.25)
				end
				local tang = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
				S.place(saw, CFrame.lookAt(p, p + tang) * CFrame.Angles(0, 0, math.sin(t * 50) * 0.08))
			end
			plug.CFrame = CFrame.new(P + UP * (0.2 + st.y)) * CFrame.Angles(st.flip, 0, math.pi / 2)
			return true
		end, 3.2)
		S.say(saw, "BRRRUM!", cO, 0.9)
		S.warn(P, R, 1.4, cL)
		S.anim(1.2, function(a)
			st.ang = a * math.pi * 2
			local n = math.floor(a * NSEG + 0.5)
			for i = 1, math.min(n, NSEG) do
				segs[i].Transparency = 0
			end
		end)
		S.seq({
			{ 0.55, function()
				S.show("label", P + UP * 6, { tx = "ZZZIIIP!", c = cO, size = 1.1 })
				S.show("props", P + UP * 0.5, { mode = "cube", c = DUST, n = 10, size = 0.25 })
			end },
			{ 0.9, function()
				if u.alive then
					S.hit(u, P, R, 2 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = w })
				end
			end },
			{ 1.3, function()
				st.run = false
				S.fly(saw, S.cf(saw).Position, G.pos(u) + UP * 2, 0.4, 3, function()
					S.remove(saw)
				end)
				plug.Transparency = 0
				S.anim(0.2, function(a)
					st.y = -0.8 * a
				end)
			end },
			{ 1.55, function()
				for i = 1, NSEG do
					S.remove(segs[i])
				end
				S.anim(0.5, function(a)
					st.y = -0.8 + 9 * math.sin(a * math.pi)
					st.flip = a * math.pi * 2
				end, function()
					S.fade(plug, 0.4)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TAPPO!", c = cL, size = 1.4 })
				S.show("confetti", P + UP * 2, { c = DUST, c2 = cO, n = 14 })
				S.shake(P, 0.6)
				S.hit(u, P, R, 8 * k, { knock = 6, up = 24, stun = 0.6, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			cut(ps, item, w)
		end,
	}
end
