-- BENTO (stella S, buff): il pranzo al sacco che cura te e gli alleati vicini resta. In piu' sotto il nemico
-- si apre una SCATOLA DEL PRANZO gigante tutta srotolata a croce, con una pallina di riso, una frittatina,
-- un broccolo e un pomodorino sulle quattro ante: "PRANZO PRONTO!". Le ante si richiudono di scatto
-- attorno a lui (il cerchio e' l'avviso), il coperchio cade sopra, "IMPACCHETTATO!", e la scatola trema.
-- Poi "BUON APPETITO!": il coperchio salta via, le ante si spalancano e lui schizza in aria col pranzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 40)
	local BLACK = Color3.fromRGB(30, 25, 25)
	local FOOD = {
		{ Color3.fromRGB(250, 250, 245), "Ball" },
		{ Color3.fromRGB(250, 215, 80), "Block" },
		{ Color3.fromRGB(70, 160, 60), "Ball" },
		{ Color3.fromRGB(230, 60, 50), "Ball" },
	}
	local SZ = 6

	local function go(ps, item)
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
		local cR = item.colors[1] or RED
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local N = { d, side, -d, -side }
		local L = 3.1
		local bottom = S.part({ size = Vector3.new(SZ, 0.4, SZ), color = cB, life = L, cf = CFrame.fromMatrix(P + UP * 0.2, side, UP) })
		local lid = S.part({ size = Vector3.new(SZ + 0.4, 0.5, SZ + 0.4), color = cR, life = L, transp = 1 })
		local flaps, food = {}, {}
		for i = 1, 4 do
			flaps[i] = S.part({ size = Vector3.new(SZ, 0.4, SZ), color = (i % 2 == 0) and cR or cB, life = L })
			food[i] = S.part({ shape = FOOD[i][2], size = Vector3.new(1.4, 1.4, 1.4), color = FOOD[i][1], life = L })
		end
		-- ang = apertura delle ante (0 a terra, 1 dritte), grow = crescita, fy = cibo in volo (nil = sull'anta)
		local st = { ang = 0, grow = 0, fy = {}, lid = nil }
		S.loop(function(dt, t)
			if not bottom.Parent then
				return false
			end
			local s = SZ * st.grow
			for i = 1, 4 do
				local n = N[i]
				local th = st.ang * math.pi / 2
				local hinge = P + n * (s / 2) + UP * 0.2
				local pos = hinge + n * math.cos(th) * (s / 2) + UP * math.sin(th) * (s / 2)
				local nrm = UP * math.cos(th) - n * math.sin(th)
				flaps[i].Size = Vector3.new(math.max(0.1, s), 0.4, math.max(0.1, s))
				flaps[i].CFrame = CFrame.fromMatrix(pos, n:Cross(UP), nrm)
				if not st.free then
					food[i].CFrame = CFrame.new(st.fy[i] or (pos + nrm * 0.9)) * CFrame.Angles(t * 2, t * 3, 0)
				end
			end
			if st.lid then
				lid.CFrame = CFrame.fromMatrix(st.lid, side, UP)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(P + UP * 5, "PRANZO PRONTO!", cR, 0.7)
		S.warn(P, 3.6, 1.05, c)
		S.seq({
			{ 1.0, function()
				S.anim(0.25, function(a)
					st.ang = a * a
				end)
				for i = 1, 4 do
					local from = food[i].Position
					S.anim(0.4, function(a)
						st.fy[i] = from:Lerp(P + UP * (SZ + 1.5) + N[i] * 1.2, a) + UP * (3 * math.sin(a * math.pi))
					end)
				end
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "IMPACCHETTATO!", c = cR, size = 1.2 })
				S.hit(u, P, 3.6, 8 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
				lid.Transparency = 0
				S.anim(0.2, function(a)
					st.lid = P + UP * (SZ + 6 - 6 * a * a)
				end, function()
					S.shake(P, 0.4)
				end)
			end },
			{ 1.5, function()
				S.warn(P, 3.6, 0.6, c)
				S.anim(0.6, function(a)
					st.lid = P + UP * (SZ + 0.2 + math.abs(math.sin(a * math.pi * 6)) * 0.4)
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "BUON APPETITO!", c = Color3.fromRGB(255, 220, 90), size = 1.2 })
				S.show("confetti", P + UP * 4, { c = cR, n = 12 })
				S.hit(u, P, 3.6, 5 * k, { knock = 8, up = 30, fx = item.fx, bag = bag })
				local from = st.lid
				S.anim(0.5, function(a)
					st.lid = from + UP * 10 * S.ease.out(a) + d * 3 * a
				end)
				S.anim(0.15, function(a)
					st.ang = 1 - a
				end)
				st.free = true
				for i = 1, 4 do
					S.fly(food[i], food[i].Position, S.ground(P + N[i] * 7) + UP * 0.7, 0.5, 4)
				end
			end },
			{ 2.65, function()
				for i = 1, 4 do
					S.fade(flaps[i], 0.35)
					S.fade(food[i], 0.35)
				end
				S.fade(bottom, 0.35)
				S.fade(lid, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "bento")
		end,
	}
end
