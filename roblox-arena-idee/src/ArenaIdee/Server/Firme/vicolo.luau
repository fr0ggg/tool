-- VICOLO (stella K, buff): sparisci nel vicolo buio e corri piu' veloce, come sempre. In piu' fra te e il
-- nemico si alza una SCORCIATOIA: due muri di mattoni e in fondo un lampione che sfarfalla. Proprio dove
-- sta lui il vicolo si fa sempre piu' stretto, "STRETTO STRETTO...", i muri avanzano tremando (cerchio
-- d'avviso) e si chiudono: "SQUISH!". Poi rimbalzano indietro come una molla e lo sparano in aria
-- come un tappo: "PLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(150, 70, 50)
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
		local L = math.max(3, (P - B).Magnitude - 3)
		local face = S.face(B + d * (L / 2), d)
		local T = 3.2
		local st = { h = 0, gap = 3.3, C = P, shake = 0 }
		local walls, squeeze = {}, {}
		for i = 1, 2 do
			walls[i] = S.part({ size = Vector3.new(0.8, 6, L), color = cW, mat = "Brick", life = T })
			squeeze[i] = S.part({ size = Vector3.new(1.2, 6.5, 5), color = cW:Lerp(Color3.new(0, 0, 0), 0.15), mat = "Brick", life = T })
		end
		local post = S.part({ size = Vector3.new(0.35, 7, 0.35), color = Color3.fromRGB(30, 30, 35), mat = "Metal", life = T })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, neon = true, life = T })
		S.loop(function(dt, t)
			if not post.Parent then
				return false
			end
			local sq = S.face(st.C, d)
			local jit = math.sin(t * 50) * st.shake
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				walls[i].CFrame = face * CFrame.new(3.3 * s, st.h - 3, 0)
				squeeze[i].CFrame = sq * CFrame.new((st.gap + 0.6 + jit) * s, st.h * 6.5 / 6 - 3.25, 0)
			end
			local ecf = S.face(B + d * L, d) * CFrame.new(-2.6, 0, 0)
			post.CFrame = ecf * CFrame.new(0, st.h * 7 / 6 - 3.5, 0)
			lamp.CFrame = ecf * CFrame.new(1, st.h * 7 / 6 - 0.2, 0)
			lamp.Transparency = (math.sin(t * 40) > 0.4) and 0.8 or 0
			return true
		end, T)
		S.anim(0.35, function(a)
			st.h = 6 * S.ease.back(a)
		end)
		S.say(B + UP * 6, "SCORCIATOIA!", c, 0.9)
		S.part({ size = Vector3.new(4, 0.1, L), color = c, neon = true, transp = 0.55, life = 1, cf = face * CFrame.new(0, 0.12, 0) })
		S.warn(P, 3, 1.2, c)
		S.seq({
			-- i muri avanzano tremando; la mira si fissa qui
			{ 0.55, function()
				local Q = P
				if e.alive and (G.pos(e) - P).Magnitude < 8 then
					Q = S.ground(G.pos(e))
				end
				local from = st.C
				st.shake = 0.15
				S.say(Q + UP * 8, "STRETTO STRETTO...", c, 0.8)
				S.warn(Q, 3, 0.8, c)
				S.anim(0.6, function(a)
					st.C = from:Lerp(Q, math.min(1, a * 3))
					st.gap = 3.3 - 0.8 * a
				end)
			end },
			{ 1.2, function()
				st.shake = 0
				S.anim(0.12, function(a)
					st.gap = 2.5 - 1.5 * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", st.C + UP * 7, { tx = "SQUISH!", c = cW, size = 1.2 })
					S.shake(st.C, 0.5)
					S.fx("poof", { c = cW, pos = st.C + UP * 2, r = 2.5 })
					S.hit(u, st.C, 3, 7 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
					S.warn(st.C, 3, 0.75, c)
				end)
			end },
			{ 2.05, function()
				S.anim(0.25, function(a)
					st.gap = 1 + 3 * S.ease.elastic(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", st.C + UP * 6, { tx = "PLOP!", c = c, size = 1.3 })
				S.fx("pop", { c = c, pos = st.C + UP * 3, r = 3 })
				S.hit(u, st.C, 3, 5 * k, { knock = 6, up = 32, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.anim(0.4, function(a)
					st.h = 6 * (1 - a)
				end)
			end },
		})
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
