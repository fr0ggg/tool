-- CAPPELLO (stella S, throw): il cappello lanciato come un boomerang parte come sempre. In piu' accanto al
-- nemico atterra una bombetta gigante a testa in giu' che trema tutta: "COSA C'E' DENTRO?". Dal cappello
-- esce una catena, anello dopo anello, sempre piu' su... e in cima spunta un'ANCORA! L'ancora piomba sul
-- nemico (il cerchio avvisa): "PATAPUNF!". Il cappello chiede "ANCORA?" e la rifa', piu' forte: "ANCORA!!".
-- Poi si risucchia la catena come uno spaghetto, "SLURP!", e fa l'inchino: "TA-DA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local BAND = Color3.fromRGB(170, 40, 50)
	local IRON = Color3.fromRGB(110, 115, 125)
	local NL = 8
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function bez(a, c, b, t)
		return a:Lerp(c, t):Lerp(c:Lerp(b, t), t)
	end

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cH = item.colors[1] or BLACK
		local cB = item.colors[2] or BAND
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 80))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = d:Cross(UP).Unit
		local H = S.ground(P + side * 6 - d * 1)
		local L = 4
		local crown = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 3, 3), color = cH, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.1, 3.1), color = cB, life = L })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 4.8, 4.8), color = cH, life = L })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.6, 2.6), color = Color3.new(0, 0, 0), life = L })
		local anc = {}
		local AS = { Vector3.new(0.6, 4, 0.6), Vector3.new(2.8, 0.45, 0.45), Vector3.new(2.6, 0.55, 0.55), Vector3.new(2.6, 0.55, 0.55), Vector3.new(1, 1, 1) }
		for i = 1, 5 do
			anc[i] = S.part({ size = AS[i], shape = (i == 5) and "Ball" or nil, color = IRON, mat = "Metal", transp = 1, life = L })
		end
		local links = {}
		for i = 1, NL do
			links[i] = S.part({ size = Vector3.new(0.25, 0.55, 1.1), color = IRON, mat = "Metal", transp = 1, life = L })
		end
		local st = { hp = U + UP * 3, w = 0, wob = false, R = nil, tilt = 0, M = H }
		S.loop(function(dt, t)
			if not crown.Parent then
				return false
			end
			local w = st.w
			if st.wob then
				w = math.sin(t * 28) * 0.12
			end
			local HC = CFrame.new(st.hp) * CFrame.Angles(w, 0, w * 0.6)
			crown.CFrame = HC * CFrame.new(0, 1.3, 0) * V
			band.CFrame = HC * CFrame.new(0, 2.15, 0) * V
			brim.CFrame = HC * CFrame.new(0, 2.65, 0) * V
			hole.CFrame = HC * CFrame.new(0, 2.8, 0) * V
			st.M = (HC * CFrame.new(0, 2.8, 0)).Position
			if st.R then
				local R = st.R
				local F = CFrame.lookAt(R, R + d) * CFrame.Angles(0, 0, st.tilt)
				anc[5].CFrame = F
				anc[1].CFrame = F * CFrame.new(0, -2.4, 0)
				anc[2].CFrame = F * CFrame.new(0, -1, 0)
				anc[3].CFrame = F * CFrame.new(-1, -4, 0) * CFrame.Angles(0, 0, 0.6)
				anc[4].CFrame = F * CFrame.new(1, -4, 0) * CFrame.Angles(0, 0, -0.6)
				local far = (R - st.M).Magnitude > 0.3
				for i = 1, NL do
					local p = st.M:Lerp(R, (i - 0.5) / NL)
					if far then
						links[i].CFrame = CFrame.lookAt(p, R, d) * CFrame.Angles(0, 0, (i % 2) * math.pi / 2)
					else
						links[i].CFrame = CFrame.new(p)
					end
				end
			end
			return u.alive
		end, L)
		local function anchorVis(tr)
			for i = 1, 5 do
				anc[i].Transparency = tr
			end
			for i = 1, NL do
				links[i].Transparency = tr
			end
		end
		local function moveR(t, to, ctrl, done)
			local from = st.R
			S.anim(t, function(a)
				local q = a * a
				st.R = ctrl and bez(from, ctrl, to, q) or from:Lerp(to, S.ease.out(a))
			end, done)
		end
		local p0 = st.hp
		S.anim(0.4, function(a)
			st.hp = p0:Lerp(H, a) + UP * 8 * a * (1 - a)
			st.w = a * math.pi * 2
		end, function()
			st.w = 0
			S.show("label", H + UP * 5, { tx = "TUNF!", c = cH, size = 0.8 })
			S.fx("poof", { c = cB, pos = H + UP, r = 3 })
		end)
		local P2 = P
		local RT = P + UP * 4.3
		S.seq({
			{ 0.45, function()
				st.wob = true
				S.say(brim, "COSA C'E' DENTRO?", cB, 0.8)
			end },
			{ 0.75, function()
				st.R = st.M
				anchorVis(0)
				moveR(0.55, H + UP * 13)
			end },
			{ 1.05, function()
				st.wob = false
				S.say(anc[5], "UN'ANCORA?!", c, 0.7)
				S.warn(P, 4.5, 0.85, c)
			end },
			{ 1.45, function()
				moveR(0.45, RT, P + UP * 15)
				S.anim(0.45, function(a)
					st.tilt = -0.5 * math.sin(a * math.pi)
				end)
			end },
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PATAPUNF!", c = c, size = 1.1 })
				S.fx("quake", { pos = P, r = 6 })
				S.hit(u, P, 4.5, 8 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 2.15, function()
				if e and e.alive and (G.pos(e) - H).Magnitude < 16 then
					P2 = S.ground(G.pos(e))
				end
				S.say(brim, "ANCORA?", cB, 0.6)
				S.warn(P2, 5.5, 0.85, c)
				moveR(0.4, H + UP * 13)
			end },
			{ 2.6, function()
				moveR(0.4, P2 + UP * 4.3, P2 + UP * 17)
			end },
			{ 3.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P2 + UP * 7, { tx = "ANCORA!!", c = c, size = 1.4 })
				S.fx("crater", { pos = P2, r = 5 })
				S.shake(P2, 4)
				S.hit(u, P2, 5.5, 10 * k, { knock = 14, up = 26, fx = item.fx, bag = rec })
			end },
			{ 3.2, function()
				S.say(brim, "SLURP!", cH, 0.5)
				moveR(0.3, st.M)
			end },
			{ 3.5, function()
				anchorVis(1)
				st.R = nil
				S.say(brim, "TA-DA!", c, 0.6)
				S.show("sparkle", H + UP * 3, { c = c, n = 10 })
				local h0 = st.hp
				S.anim(0.3, function(a)
					st.hp = h0 + UP * 3 * a
					st.w = -a * math.pi
				end)
				for _, p in ipairs({ crown, band, brim, hole }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "cappello")
		end,
	}
end
