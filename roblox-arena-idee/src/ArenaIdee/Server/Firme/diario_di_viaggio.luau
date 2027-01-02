-- DIARIO DI VIAGGIO (stella R, buff): rileggi i bei ricordi e via ogni brutto stato, come sempre. In piu'
-- il diario si apre davanti a te, "DOVE ANDIAMO?", e sotto il nemico si stende la ROSA DEI VENTI delle
-- vecchie mappe (il cerchio e' l'avviso), con ai quattro punti quattro nuvolette paffute. Soffiano a turno,
-- "NORD!", "EST!", "SUD!", "OVEST!", e lo sballottano di qua e di la' come una barchetta; alla fine
-- soffiano tutte insieme verso l'alto: "GIRO DEL MONDO!", e lui vola su in un turbine di venti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COVER = Color3.fromRGB(140, 90, 55)
	local PAPER = Color3.fromRGB(245, 235, 205)
	local CLOUD = Color3.fromRGB(250, 250, 255)
	local CHEEK = Color3.fromRGB(255, 160, 180)
	local INK = Color3.fromRGB(70, 110, 190)
	local NAMES = { "NORD!", "EST!", "SUD!", "OVEST!" }

	local function winds(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or COVER
		local cP = item.colors[2] or PAPER
		local c = G.fxColor(item.fx, INK)
		local L = 3.2
		local covers = {}
		for i = 1, 2 do
			covers[i] = S.part({ size = Vector3.new(1.7, 2.2, 0.16), color = cC, life = L })
		end
		local inner = S.part({ size = Vector3.new(3.1, 2, 0.08), color = cP, life = L })
		local st = { o = 0 }
		S.loop(function()
			if not (inner.Parent and u.root) then
				return false
			end
			local base = u.root.CFrame * CFrame.new(0, 1.2, -2.6) * CFrame.Angles(0, math.pi, 0)
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				covers[i].CFrame = base * CFrame.Angles(0, sg * (1 - st.o) * 1.45, 0) * CFrame.new(sg * 0.85, 0, 0)
			end
			inner.CFrame = base * CFrame.new(0, 0, -0.1)
			inner.Transparency = 1 - st.o
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.o = S.ease.back(a)
		end)
		S.say(u.model, "DOVE ANDIAMO?", cC, 0.8)
		local function close()
			S.fade(covers[1], 0.3)
			S.fade(covers[2], 0.3)
			S.fade(inner, 0.3)
		end
		local e = S.enemy(u, 50)
		if not e then
			G.after(1, close, "diario via")
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- le quattro direzioni: nord (oltre il nemico), est, sud (verso di te), ovest
		local dirs = { d, side, -d, -side }
		local R = 6
		local rose = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = cP, life = L, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		local arms = {
			S.part({ size = Vector3.new(0.6, 0.12, 1), color = Color3.fromRGB(200, 50, 50), life = L }),
			S.part({ size = Vector3.new(1, 0.12, 0.6), color = INK, life = L }),
		}
		local faces = {}
		for i = 1, 4 do
			faces[i] = {
				S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.2), color = CLOUD, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = CHEEK, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = CHEEK, life = L }),
			}
		end
		-- s = apertura della rosa, puff[i] = guance gonfie della nuvola i
		local rs = { s = 0, puff = { 0, 0, 0, 0 } }
		S.loop(function(dt, t)
			if not rose.Parent then
				return false
			end
			local r = R * rs.s
			rose.Size = Vector3.new(0.15, math.max(0.2, r * 1.6), math.max(0.2, r * 1.6))
			arms[1].Size = Vector3.new(0.6, 0.12, math.max(0.2, r * 2))
			arms[2].Size = Vector3.new(math.max(0.2, r * 2), 0.12, 0.6)
			local cf = S.face(P + UP * 0.15, d)
			arms[1].CFrame = cf
			arms[2].CFrame = cf
			for i = 1, 4 do
				local f = faces[i]
				local p = P + dirs[i] * (r + 1.5) + UP * (2.6 + math.sin(t * 3 + i) * 0.2)
				local look = CFrame.lookAt(p, P + UP * 2.6)
				local g = 1 + 0.35 * rs.puff[i]
				f[1].Size = Vector3.new(2.6, 2, 2.2) * g * rs.s
				f[1].CFrame = look
				f[2].CFrame = look * CFrame.new(-0.8 * g, -0.2, -0.9 * g)
				f[3].CFrame = look * CFrame.new(0.8 * g, -0.2, -0.9 * g)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			rs.s = S.ease.back(a)
		end)
		S.warn(P, 4.5, 1.95, c)
		local function puff(i, at)
			G.after(at - 0.25, function()
				S.anim(0.25, function(a)
					rs.puff[i] = a
				end)
			end, "diario guance")
			G.after(at, function()
				rs.puff[i] = 0
				if not u.alive then
					return
				end
				local from = P + dirs[i] * (R + 1.5) + UP * 2
				S.show("label", from + UP * 2.5, { tx = NAMES[i], c = c, size = 0.9 })
				S.fx("cone", { c = CLOUD, dir = -dirs[i], from = from, range = R + 3 })
				local _, list = S.hit(u, P, 4.5, 2.5 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					local v = list[j].u
					if v.alive then
						G.knock(v, -dirs[i] * 14)
					end
				end
			end, "diario soffio")
		end
		for i = 1, 4 do
			puff(i, 0.95 + (i - 1) * 0.3)
		end
		G.after(1.7, function()
			S.warn(P, 4.5, 0.6, c)
			for i = 1, 4 do
				rs.puff[i] = 1
			end
		end, "diario tutte")
		G.after(2.3, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = "GIRO DEL MONDO!", c = c, size = 1.3 })
			S.fx("vortex", { c = CLOUD, pos = P, r = 4.5, time = 0.8 })
			S.hit(u, P, 4.5, 7 * k, { knock = 6, up = 30, fx = item.fx, bag = bag })
			S.say(u.model, "BEL VIAGGIO!", cC, 0.7)
			S.anim(0.3, function(a)
				st.o = 1 - a
			end)
		end, "diario finale")
		G.after(2.75, function()
			close()
			S.fade(rose, 0.3)
			S.fade(arms[1], 0.3)
			S.fade(arms[2], 0.3)
			for i = 1, 4 do
				for j = 1, 3 do
					S.fade(faces[i][j], 0.3)
				end
			end
		end, "diario via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				winds(ps, item)
			end, "diario_di_viaggio")
		end,
	}
end
