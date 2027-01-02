-- LAMPEGGIANTE (stella I, aura): blu e rosso che confondono e ti fanno sfrecciare restano. In piu' il
-- girofaro vola sopra il nemico e lo illumina a intermittenza: "VISTA DOPPIA!", dalla sua sagoma si staccano
-- un gemello BLU e un gemello ROSSO trasparenti che scivolano ai lati (il cerchio avvisa). Poi i due colori
-- si richiudono di scatto su di lui come le ante di un libro: "SCHIOCC!", lampo bicolore e via, frastornato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 90, 255)
	local RED = Color3.fromRGB(255, 40, 40)
	local DARK = Color3.fromRGB(35, 35, 40)

	-- un gemello colorato: busto e testa trasparenti
	local function ghost(c, sz, life)
		return {
			S.part({ size = Vector3.new(1.8, 2.6, 0.9) * sz, color = c, neon = true, transp = 0.55, life = life, shadow = false }),
			S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = c, neon = true, transp = 0.55, life = life, shadow = false }),
		}
	end

	local function put(g, pos, f, sz, tilt)
		local cf = S.face(pos, f) * CFrame.Angles(0, 0, tilt)
		if g[1].Parent then
			g[1].CFrame = cf * CFrame.new(0, 1.9 * sz, 0)
		end
		if g[2].Parent then
			g[2].CFrame = cf * CFrame.new(0, 3.9 * sz, 0)
		end
	end

	local function split(ps, item)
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
		local cB = item.colors[1] or BLUE
		local cR = item.colors[2] or RED
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local R = 4.5 * sz
		local L = 2.4
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6) * sz, color = DARK, life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = cB, neon = true, transp = 0.2, life = L })
		local from = G.pos(u) + UP * 3
		-- P = punto bloccato, gap = quanto si sono allontanati i gemelli (0..1)
		local st = { pos = from, ang = 0, P = nil, f = nil, gap = 0 }
		local gB, gR
		S.say(base, "WIU WIU!", cB, 0.6)
		S.loop(function(dt, t)
			if not base.Parent then
				return false
			end
			local tgt = st.P or S.ground(e.alive and G.pos(e) or from)
			local a = math.min(1, t / 0.45)
			st.pos = from:Lerp(tgt + UP * 8, a) + UP * (4 * math.sin(a * math.pi))
			st.ang = st.ang + dt * 8
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.ang, 0)
			base.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			dome.CFrame = cf * CFrame.new(0, 0.6 * sz, 0)
			dome.Color = (math.floor(t * 6) % 2 == 0) and cB or cR
			if gB and st.P then
				local side = Vector3.new(-st.f.Z, 0, st.f.X)
				local wob = math.sin(t * 14) * 0.15
				put(gB, st.P + side * (st.gap * 4 * sz), st.f, sz, wob * st.gap)
				put(gR, st.P - side * (st.gap * 4 * sz), st.f, sz, -wob * st.gap)
			end
			return t < L - 0.05
		end, L)
		-- i gemelli si staccano (da qui il bersaglio e' bloccato)
		G.after(0.5, function()
			if not (u.alive and base.Parent) then
				return
			end
			st.P = S.ground(e.alive and G.pos(e) or st.pos)
			local f = G.flatDir(G.pos(u), st.P)
			if f.Magnitude < 0.1 then
				f = Vector3.new(0, 0, -1)
			end
			st.f = f
			gB = ghost(cB, sz, L - 0.5)
			gR = ghost(cR, sz, L - 0.5)
			S.warn(st.P, R, 1, cR)
			S.show("label", st.P + UP * 7, { tx = "VISTA DOPPIA!", c = cB, size = 1.1 })
			S.anim(0.5, function(a)
				st.gap = S.ease.out(a)
			end)
			local list = S.targets(u.team, st.P, R)
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.2, 1, u)
			end
		end, "lampeggiante doppio")
		G.after(1.15, function()
			if not (u.alive and st.P) then
				return
			end
			S.say(dome, "BLU... ROSSO...", cR, 0.4)
			S.anim(0.3, function(a)
				st.gap = 1 - a * a
			end)
		end, "lampeggiante chiude")
		G.after(1.5, function()
			if not (u.alive and st.P) then
				return
			end
			local P = st.P
			S.show("label", P + UP * 7, { tx = "SCHIOCC!", c = cR, size = 1.4 })
			S.show("flash", P, { c = cB, r = 10 })
			S.flash(P + UP * 3, cR, R + 1)
			S.show("props", P + UP * 3, { mode = "ball", c = cB, c2 = cR, n = 8, size = 0.5 })
			local _, list = S.hit(u, P, R, 10 * k, { knock = 26, up = 8, stun = 0.8, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.5, 1, u)
			end
			for i = 1, 2 do
				S.remove(gB[i])
				S.remove(gR[i])
			end
			S.fade(base, 0.4)
			S.fade(dome, 0.4)
		end, "lampeggiante schiocco")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			split(ps, item)
		end,
	}
end
