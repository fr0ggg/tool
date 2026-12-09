-- ZUPPA DI ZUCCA (stella T, buff): la vellutata tiepida che ti rimette in forze resta. In piu' dalla tua
-- scodella sale un nastro di vapore arancione, morbido e tiepido (non scotta!), che serpeggia fino al nemico e
-- gli gonfia sopra una MONGOLFIERA A FORMA DI ZUCCA (il cerchio e' l'avviso): "L'ARIA CALDA SALE!". Su, su,
-- lo solleva piano piano... finche' il picciolo salta via come un tappo, "POP!", la zucca si sgonfia a
-- zig-zag, "PFFFRRR!", e lui torna giu' con un "TUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PUMPKIN = Color3.fromRGB(245, 135, 35)
	local CREAM = Color3.fromRGB(250, 235, 200)
	local STEM = Color3.fromRGB(90, 140, 50)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local NS = 8

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			p.CFrame = CFrame.new(a)
			return
		end
		p.Size = Vector3.new(w, w, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, Vector3.new(1, 0, 0))
	end

	local function balloon(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PUMPKIN
		local cC = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local bowl = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.2, 2.2), color = cC, life = L })
		local soup = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.9, 1.9), color = cP, life = L })
		local puffs = {}
		for i = 1, NS do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cP:Lerp(cC, 0.4), transp = 1, life = L })
		end
		local globe = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cP, transp = 1, life = L })
		local rib = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cP:Lerp(Color3.new(0.6, 0.3, 0), 0.25), transp = 1, life = L })
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.5, 0.5), color = STEM, transp = 1, life = L })
		local ropes = {}
		for i = 1, 4 do
			ropes[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = cC, mat = "Fabric", transp = 1, life = L })
		end
		-- steam = nastro di vapore (0..1), inf = gonfiaggio, rise = salita, pop = sgonfiato
		local st = { steam = 0, inf = 0, rise = 0, pop = 0, popPos = nil, on = true }
		S.loop(function(dt, t)
			if not (st.on and bowl.Parent) then
				return false
			end
			local me = u.alive and G.pos(u) or P
			local B = me + side * 2.4 + UP * (1.5 + math.sin(t * 3) * 0.2)
			bowl.CFrame = CFrame.new(B)
			soup.CFrame = CFrame.new(B + UP * 0.35) * ROT
			local top = P + UP * (8 + 6 * st.rise)
			for i = 1, NS do
				local a = i / NS
				local q = B:Lerp(top, a) + UP * math.sin(a * math.pi) * 4 + side * math.sin(t * 4 + i) * 0.6
				local on = (st.steam >= a) and (st.inf < 1 or i > NS * st.inf)
				puffs[i].Transparency = on and 0.45 or 1
				local s = 0.8 + 0.5 * math.sin(t * 6 + i)
				puffs[i].Size = Vector3.new(s, s, s)
				puffs[i].CFrame = CFrame.new(q)
			end
			if st.inf > 0 then
				local G0 = st.popPos or top
				local sz = 7 * st.inf * (1 - 0.85 * st.pop)
				globe.Transparency = 0
				rib.Transparency = 0
				globe.Size = Vector3.new(sz, sz * 0.82, sz)
				rib.Size = Vector3.new(sz * 0.55, sz * 0.86, sz * 1.03)
				local wob = CFrame.Angles(math.sin(t * 3) * 0.06, t * 0.7, math.sin(t * 2.4) * 0.06)
				globe.CFrame = CFrame.new(G0) * wob
				rib.CFrame = CFrame.new(G0) * wob
				if st.pop < 0.01 then
					stem.Transparency = 0
					stem.CFrame = CFrame.new(G0 + UP * sz * 0.45) * ROT
				end
				local tie = P + UP * (2.5 + 6 * st.rise)
				for i = 1, 4 do
					local an = i * math.pi / 2 + t * 0.7
					local edge = G0 + Vector3.new(math.cos(an), 0, math.sin(an)) * sz * 0.35 - UP * sz * 0.3
					ropes[i].Transparency = (st.pop > 0) and 1 or 0
					rod(ropes[i], edge, tie, 0.12)
				end
			end
			return true
		end, L)
		S.say(bowl, "TIEPIDA, NON SCOTTA!", cP, 0.7)
		S.anim(0.6, function(a)
			st.steam = a
		end)
		S.seq({
			{ 0.6, function()
				S.say(P + UP * 9, "L'ARIA CALDA SALE!", cP, 0.9)
				S.warn(P, 3.5, 0.9, c)
				S.anim(0.5, function(a)
					st.inf = S.ease.back(a)
				end)
			end },
			{ 1.1, function()
				S.warn(P, 3.5, 0.9, c)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SU!", c = cP, size = 0.9 })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, up = 24, fx = item.fx, bag = bag })
				S.anim(0.8, function(a)
					st.rise = S.ease.out(a)
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SU, SU...", c = cP, size = 1 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 18, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				st.popPos = P + UP * 14
				S.show("label", st.popPos + UP * 4, { tx = "POP!", c = STEM, size = 1.2 })
				S.fly(stem, stem.Position, stem.Position + UP * 8 + side * 3, 0.5, 2, function()
					S.fade(stem, 0.2)
				end, 3)
				st.pop = 0.01
				S.warn(P, 4.5, 0.75, c)
				S.say(st.popPos, "PFFFRRR!", cC, 0.7)
			end },
			{ 2.35, function()
				S.anim(0.6, function(a)
					st.pop = a
					st.popPos = P + UP * (14 + 4 * a) + side * math.sin(a * 18) * 4 * a + d * 5 * a
				end)
			end },
			{ 3.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TUM!", c = cC, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 4.5, 7 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 3.15, function()
				st.on = false
				for _, p in ipairs({ bowl, soup, globe, rib, ropes[1], ropes[2], ropes[3], ropes[4] }) do
					S.fade(p, 0.3)
				end
				for i = 1, NS do
					S.fade(puffs[i], 0.3)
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
			G.after(0.15, function()
				balloon(ps, item)
			end, "zuppa_di_zucca")
		end,
	}
end
