-- RACCHETTONI (stella K, melee): i colpi "toc toc" coi racchettoni da spiaggia restano. Al primo colpo e poi
-- ogni quarto, sopra il nemico spunta un racchettone volante con la pallina: "PALLA!". La pallina rimbalza fra
-- la sua testa e il racchettone, "1!", "2!", "3!" (cerchio d'avviso), poi il racchettone sale, prende la
-- rincorsa e la stampa giu' a tutta forza sulla testa del nemico: "TAAAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(225, 190, 130)
	local RED = Color3.fromRGB(220, 50, 45)
	local BALL = Color3.fromRGB(240, 255, 90)

	local function rally(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local life = 3.2
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.2, 3.2), color = cW, mat = "Wood", life = life })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.5, 3.5), color = cR, life = life })
		local grip = S.part({ size = Vector3.new(0.45, 0.35, 1.8), color = cR, life = life })
		local ball = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = BALL, life = life })
		local HEAD, TOP = 5, 10
		local st = { y = 15, tilt = 0, by = 15 }
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			-- la pallina: cade dal racchettone, rimbalza in testa, risale (tre volte)
			if t >= 0.8 and t < 2.0 then
				local s = (t - 0.8) / 0.2
				local seg = math.floor(s)
				local f = s - seg
				if seg % 2 == 0 then
					st.by = TOP - (TOP - HEAD) * f * f
				else
					st.by = HEAD + (TOP - HEAD) * (1 - (1 - f) * (1 - f))
				end
			elseif t < 0.8 then
				st.by = st.y - 0.6
			end
			local cf = S.face(P + UP * st.y, d) * CFrame.Angles(st.tilt, 0, 0)
			disc.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = cf * CFrame.new(0, -0.03, 0) * CFrame.Angles(0, 0, math.pi / 2)
			grip.CFrame = cf * CFrame.new(0, 0, 2.3)
			ball.CFrame = CFrame.new(P + UP * st.by)
			return t < life
		end, life)
		S.anim(0.5, function(a)
			st.y = 15 - (15 - TOP - 0.6) * S.ease.out(a)
		end)
		S.say(disc, "PALLA!", c, 0.7)
		S.warn(P, 3.2, 1.0, c)
		local words = { "1!", "2!", "3!" }
		for i = 1, 3 do
			G.after(0.6 + i * 0.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = words[i], c = cR, size = 0.6 + i * 0.15 })
				S.hit(u, P, 3.2, 2 * k, { knock = 0, up = 4, fx = item.fx, bag = w })
			end, "racchettoni toc")
		end
		S.seq({
			{ 1.9, function()
				-- rincorsa: il racchettone sale e si inclina all'indietro
				S.say(disc, "...E ADESSO?", cW, 0.5)
				S.warn(P, 3.6, 0.65, c)
				S.anim(0.4, function(a)
					st.y = TOP + 3 * S.ease.out(a)
					st.by = TOP + 4.2 * S.ease.out(a)
					st.tilt = -0.9 * a
				end)
			end },
			{ 2.4, function()
				local y0 = st.by
				S.anim(0.15, function(a)
					st.tilt = -0.9 + 1.8 * a
					st.by = y0 - (y0 - HEAD) * a
				end)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TAAAC!", c = cR, size = 1.4 })
				S.show("ring", P + UP * 0.3, { c = BALL, r = 3.6, dur = 0.35 })
				S.shake(P, 0.6)
				S.hit(u, P, 3.6, 8 * k, { knock = 30, up = 12, stun = 0.4, fx = item.fx, bag = w })
				S.fly(ball, ball.Position, S.ground(P + d * 6) + UP * 0.5, 0.5, 4, function()
					S.fade(ball, 0.2)
				end)
				S.fade(disc, 0.5)
				S.fade(rim, 0.5)
				S.fade(grip, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			rally(ps, item, w)
		end,
	}
end
