-- CHIACCHIERE (stella I, shoot): i dolcetti piatti a ventaglio restano. Al primo colpo e poi ogni quarto
-- parte una CHIACCHIERA GIGANTE che vola sopra il nemico e, come dice il nome, non sta zitta un attimo:
-- "BLA!" "BLA!" "BLA!", e a ogni chiacchiera scrolla giu' una nuvoletta di zucchero a velo (cerchietto
-- bianco) che rallenta. Poi si stufa di parlare e gli si spiaccica addosso di piatto: "CRUNCH!", e si
-- spezza in quattro pezzi croccanti che volano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(225, 170, 90)
	local SUGAR = Color3.fromRGB(255, 255, 252)

	local function chatter(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local dough = item.colors[1] or DOUGH
		local c = G.fxColor(item.fx, SUGAR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		local body = S.part({ size = Vector3.new(2.4, 0.35, 5), color = dough, mat = "Sand", life = L })
		local slit = S.part({ size = Vector3.new(0.5, 0.4, 1.8), color = Color3.fromRGB(150, 95, 45), life = L })
		local dust = S.part({ size = Vector3.new(2.2, 0.1, 4.6), color = item.colors[2] or SUGAR, transp = 0.35, mat = "Sand", life = L })
		local st = { pos = G.pos(u) + UP * 2, h = 7, wob = 1, spin = 0 }
		local function draw(t)
			local cf = S.face(st.pos, d) * CFrame.Angles(math.sin(t * 9) * 0.25 * st.wob, st.spin, math.sin(t * 6) * 0.3 * st.wob)
			body.CFrame = cf
			slit.CFrame = cf
			dust.CFrame = cf * CFrame.new(0, 0.2, 0)
		end
		local from = st.pos
		S.anim(0.45, function(a)
			st.pos = from:Lerp(P + UP * st.h, S.ease.out(a)) + UP * (4 * a * (1 - a))
		end)
		S.loop(function(dt, t)
			if not (u.alive and body.Parent) then
				S.remove(body)
				S.remove(slit)
				S.remove(dust)
				return false
			end
			draw(t)
			return true
		end, L)
		local cols = { dough, SUGAR, item.colors[3] or Color3.fromRGB(255, 200, 120) }
		for n = 1, 3 do
			S.seq({
				{ 0.45 + (n - 1) * 0.4, function()
					if not (u.alive and body.Parent) then
						return
					end
					local tgt = S.enemy(u, 45)
					local T = tgt and S.ground(G.pos(tgt)) or P
					st.pos = Vector3.new(T.X, P.Y + st.h, T.Z)
					S.show("label", st.pos + UP * (2 + n * 0.5), { tx = "BLA!", c = cols[n], size = 0.9 })
					S.show("smoke", st.pos - UP, { c = SUGAR, n = 4, r = 1.2 })
					S.warn(T, 2.6, 0.55, c)
					st.T = T
					G.after(0.55, function()
						if u.alive then
							S.show("sparkle", T + UP, { c = SUGAR, n = 6, r = 2 })
							S.hit(u, T, 2.6, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = w })
						end
					end, "chiacchiere zucchero")
				end },
			})
		end
		-- si stufa di parlare: spiaccicata
		S.seq({
			{ 1.75, function()
				if not (u.alive and body.Parent) then
					return
				end
				local T = st.T or P
				st.T = T
				S.warn(T, 3.5, 0.7, dough)
				S.say(st.pos + UP * 2, "...BASTA CHIACCHIERE!", dough, 0.8)
				local p0 = st.pos
				S.anim(0.5, function(a)
					st.pos = p0 + UP * (3 * a)
					st.wob = 1 - a
					st.spin = a * math.pi
				end)
			end },
			{ 2.45, function()
				if not (u.alive and body.Parent and st.T) then
					return
				end
				local T = st.T
				local p0 = st.pos
				S.anim(0.12, function(a)
					st.pos = p0:Lerp(T + UP * 0.4, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", T + UP * 6, { tx = "CRUNCH!", c = dough, size = 1.3 })
					S.fx("poof", { c = SUGAR, pos = T + UP, r = 3 })
					S.hit(u, T, 3.5, 8 * k, { knock = 15, up = 8, slow = 1.5, fx = item.fx, bag = w })
					for i = 1, 4 do
						local ang = i * 1.57 + 0.4
						local piece = S.part({ size = Vector3.new(1.1, 0.3, 2.2), color = dough, mat = "Sand", life = 1.2 })
						S.fly(piece, T + UP * 0.6, S.ground(T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 5) + UP * 0.2, 0.55, 3, nil, 1.5)
					end
					S.remove(body)
					S.remove(slit)
					S.remove(dust)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.blaT or -10) < 3 then
				return
			end
			w.blaT = G.now()
			chatter(ps, item, w)
		end,
	}
end
