-- SONNAMBULO (stella I, trasformazione): diventi un fantasma che passa attraverso tutto come sempre. In piu'
-- dal tuo sonno esce il tuo doppio sognante, in pigiama e berretto da notte, che cammina a occhi chiusi
-- con le braccia tese verso il nemico ("ZZZ...") e lo urta due volte: "TUMP! ...SCUSI...". Poi parla nel
-- sonno, "ANCORA CINQUE MINUTI...", e gli crolla addosso come sul materasso: "PATAPUM!", e chi c'e' sotto
-- si addormenta un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(245, 210, 185)
	local DARK = Color3.fromRGB(40, 40, 60)
	local POM = Color3.fromRGB(255, 255, 255)

	local function dreamer(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local pj = item.colors[1] or Color3.fromRGB(140, 200, 255)
		local cap = item.colors[2] or Color3.fromRGB(240, 240, 255)
		local c = G.fxColor(item.fx, pj)
		local spec = {
			{ Vector3.new(2, 3.2, 1.2), Vector3.new(0, 1.8, 0), pj },
			{ Vector3.new(1.7, 1.7, 1.7), Vector3.new(0, 4.2, 0), SKIN, "Ball" },
			{ Vector3.new(1.1, 0.12, 0.1), Vector3.new(0, 4.3, -0.85), DARK },
			{ Vector3.new(1.6, 1.4, 1.6), Vector3.new(0, 5.4, 0.15), cap, "Wedge" },
			{ Vector3.new(0.6, 0.6, 0.6), Vector3.new(0, 5.9, 0.95), POM, "Ball" },
			{ Vector3.new(0.5, 0.5, 2.2), Vector3.new(-0.8, 3, -1.2), pj },
			{ Vector3.new(0.5, 0.5, 2.2), Vector3.new(0.8, 3, -1.2), pj },
		}
		local parts = {}
		for i = 1, #spec do
			parts[i] = S.part({ size = spec[i][1], color = spec[i][3], shape = spec[i][4], transp = (i == 1) and 0.25 or 0, life = 3.4 })
		end
		local d = S.dir(u, ps.aim)
		local st = { pos = S.ground(G.pos(u) + Vector3.new(-d.Z, 0, d.X) * 2.5), d = d, fall = 0, walk = 0 }
		S.loop(function(dt, t)
			if not parts[1].Parent then
				return false
			end
			local bob = math.abs(math.sin(t * 9)) * 0.35 * st.walk
			local sway = math.sin(t * 4.5) * 0.12 * st.walk
			local base = S.face(st.pos + UP * bob, st.d) * CFrame.Angles(0, 0, sway) * CFrame.Angles(-st.fall, 0, 0)
			for i = 1, #spec do
				parts[i].CFrame = base * CFrame.new(spec[i][2])
			end
			return true
		end, 3.4)
		S.show("glyphs", parts[2], { tx = "ZZZ", c = cap, n = 6 })
		S.say(parts[2], "ZZZ...", cap, 0.8)
		local function walkTo(to, time)
			local from = st.pos
			local dd = G.flatDir(from, to)
			if dd.Magnitude > 0.5 then
				st.d = dd
			end
			st.walk = 1
			S.anim(time, function(a)
				st.pos = from:Lerp(to, a)
			end, function()
				st.walk = 0
			end)
		end
		local function target(back)
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (st.pos + st.d * 12))
			local dd = G.flatDir(st.pos, P)
			if dd.Magnitude < 0.5 then
				dd = st.d
			end
			walkTo(P - dd * back, 0.6)
			return P
		end
		-- due urti a occhi chiusi
		for n = 1, 2 do
			local t0 = 0.1 + (n - 1) * 0.75
			local key = "b" .. n
			S.seq({
				{ t0, function()
					if not u.alive then
						return
					end
					st[key] = target(1.4)
					S.warn(st[key], 3, 0.6, c)
				end },
				{ t0 + 0.6, function()
					if not (st[key] and u.alive) then
						return
					end
					S.anim(0.2, function(a)
						st.fall = math.sin(a * math.pi) * 0.35
					end)
					S.show("label", st[key] + UP * 6, { tx = "TUMP!", c = pj, size = 0.9 })
					S.say(parts[2], "...SCUSI...", cap, 0.5)
					S.hit(u, st[key], 3, 3 * k, { knock = 14, fx = item.fx, bag = bag })
				end },
			})
		end
		-- parla nel sonno e crolla come sul materasso
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.P3 = target(2.4)
				S.warn(st.P3, 4.5, 0.85, c)
				S.show("bubble", parts[2], { tx = "ANCORA CINQUE MINUTI...", c = cap })
			end },
			{ 2.25, function()
				if not (st.P3 and u.alive) then
					return
				end
				S.anim(0.2, function(a)
					st.fall = (math.pi / 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", st.P3 + UP * 6, { tx = "PATAPUM!", c = cap, size = 1.3 })
					S.show("smoke", st.P3, { c = Color3.fromRGB(230, 230, 240), n = 8 })
					S.shake(st.P3, 0.6)
					local _, list = S.hit(u, st.P3, 4.5, 6 * k, { knock = 8, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "sleep", 1.2, 1, u)
					end
				end)
			end },
			{ 2.9, function()
				for i = 1, #parts do
					S.fade(parts[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			dreamer(ps, item)
		end,
	}
end
