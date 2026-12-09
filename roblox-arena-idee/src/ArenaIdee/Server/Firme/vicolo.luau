-- VICOLO (stella K, buff): sparisci nel vicolo buio e corri piu' veloce, come sempre. In piu' fra te e il
-- nemico si alza una SCORCIATOIA: due muri di mattoni stretti stretti, il selciato di sampietrini e in
-- fondo un lampione che sfarfalla sopra di lui (la corsia accesa e' l'avviso). Poi i sampietrini saltano
-- su uno dopo l'altro come un'onda, "TOC TOC TOC", e l'ultimo lo fa inciampare in aria: "INCIAMPO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(150, 70, 50)
	local STONE = Color3.fromRGB(95, 95, 100)
	local LAMP = Color3.fromRGB(255, 220, 140)

	local function alley(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or BRICK
		local c = G.fxColor(item.fx, LAMP)
		local B = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(B, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = math.clamp((P - B).Magnitude + 3, 8, 30)
		local mid = B + d * (L / 2)
		local face = S.face(mid, d)
		local T = 3.4
		local st = { h = 0 }
		local walls = {}
		for i = 1, 2 do
			walls[i] = S.part({ size = Vector3.new(0.8, 6, L), color = cW, mat = "Brick", life = T })
		end
		local post = S.part({ size = Vector3.new(0.35, 7, 0.35), color = Color3.fromRGB(30, 30, 35), mat = "Metal", life = T })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, neon = true, life = T })
		local n = math.clamp(math.floor(L / 2.5), 4, 10)
		local stones, sy = {}, {}
		for i = 1, n do
			stones[i] = S.part({ size = Vector3.new(2.2, 0.6, 1.8), color = item.colors[2] or STONE, mat = "Slate", life = T })
			sy[i] = 0
		end
		S.loop(function(dt, t)
			if not post.Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				walls[i].CFrame = face * CFrame.new(3.3 * s, st.h - 3, 0)
			end
			local ecf = S.face(P, d) * CFrame.new(-2.6, 0, 0)
			post.CFrame = ecf * CFrame.new(0, st.h * 7 / 6 - 3.5, 0)
			lamp.CFrame = ecf * CFrame.new(1, st.h * 7 / 6 - 0.2, 0)
			lamp.Transparency = (t < 1.4 and math.sin(t * 40) > 0.3) and 0.8 or 0
			for i = 1, n do
				local z = -L / 2 + (i - 0.5) * L / n
				stones[i].CFrame = face * CFrame.new(((i % 2) - 0.5) * 0.6, 0.1 + sy[i], z) * CFrame.Angles(sy[i] * 0.6, 0, 0)
			end
			return true
		end, T)
		S.anim(0.35, function(a)
			st.h = 6 * S.ease.back(a)
		end)
		S.say(B + UP * 6, "SCORCIATOIA!", c, 0.9)
		S.part({ size = Vector3.new(4, 0.1, L), color = c, neon = true, transp = 0.55, life = 1.3, cf = face * CFrame.new(0, 0.12, 0) })
		S.warn(P, 3.5, 1.1, c)
		-- l'onda di sampietrini
		local seen = {}
		G.after(1.0, function()
			if not u.alive then
				return
			end
			S.show("label", mid + UP * 6, { tx = "TOC TOC TOC", c = STONE, size = 0.9 })
			for i = 1, n do
				G.after((i - 1) * 0.6 / n, function()
					S.anim(0.3, function(a)
						sy[i] = 1.6 * math.sin(a * math.pi)
					end)
					if u.alive then
						local z = -L / 2 + (i - 0.5) * L / n
						local q = (face * CFrame.new(0, 0, z)).Position
						S.hit(u, q, 2.4, 4 * k, { knock = 2, fx = item.fx, bag = bag, skip = seen })
						for _, o in ipairs(S.targets(u.team, q, 2.4)) do
							seen[o.u] = true
						end
					end
				end, "vicolo sasso")
			end
		end, "vicolo onda")
		-- l'ultimo sampietrino schizza fino ai suoi piedi: la mira si fissa qui (cerchio nuovo)
		local Q = P
		G.after(1.15, function()
			if e.alive and (G.pos(e) - P).Magnitude < 10 then
				Q = S.ground(G.pos(e))
			end
			S.warn(Q, 3.5, 0.7, c)
		end, "vicolo mira")
		G.after(1.85, function()
			if not u.alive then
				return
			end
			S.show("label", Q + UP * 6, { tx = "INCIAMPO!", c = c, size = 1.2 })
			S.fx("thud", { pos = Q, r = 3 })
			S.hit(u, Q, 3.5, 6 * k, { knock = 14, up = 26, stun = 0.5, fx = item.fx, bag = bag })
		end, "vicolo inciampo")
		G.after(2.8, function()
			S.anim(0.4, function(a)
				st.h = 6 * (1 - a)
			end)
			for i = 1, n do
				S.fade(stones[i], 0.4)
			end
		end, "vicolo fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			alley(ps, item)
		end,
	}
end
