-- PEPE (stella H, arma di forza): le zaffate normali restano. Al primo uso e poi ogni tre, sopra il nemico
-- si gonfia una nuvoletta di pepe nero con due occhietti che lacrimano (cerchio d'avviso). La nuvola tira
-- su col naso, "SNIFF... SNIFF...", e risucchia verso di se' chi le sta vicino. Poi non resiste piu':
-- "ETCIU'!" e starnutisce tutto all'infuori, spazzando via chi c'e' sotto tra una pioggia di grani di pepe.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PEPPER = Color3.fromRGB(55, 50, 50)
	local GREY = Color3.fromRGB(120, 115, 110)

	local function cloud(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cp = item.colors[1] or PEPPER
		local c = G.fxColor(item.fx, GREY)
		local P = S.ground(G.pos(e))
		local C = P + UP * 7
		local R = 9
		local puffs = {}
		local offs = { Vector3.new(0, 0, 0), Vector3.new(1.8, -0.3, 0.4), Vector3.new(-1.8, -0.2, -0.3), Vector3.new(0.3, 0.9, -1.2), Vector3.new(-0.4, -0.5, 1.4) }
		for i = 1, #offs do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = (i % 2 == 0) and cp or c, transp = 0.15, life = 2 })
		end
		local d = G.flatDir(P, G.pos(u))
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local eyes = {}
		for j = 1, 2 do
			eyes[j] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.new(1, 1, 1), life = 2 })
		end
		local st = { sc = 0.3 }
		local function put(t)
			for i = 1, #puffs do
				if puffs[i].Parent then
					puffs[i].Size = Vector3.new(3, 3, 3) * st.sc
					puffs[i].CFrame = CFrame.new(C + offs[i] * st.sc + UP * math.sin(t * 6 + i) * 0.2)
				end
			end
			for j = 1, 2 do
				if eyes[j].Parent then
					eyes[j].CFrame = CFrame.new(C + d * 1.5 * st.sc + side * (j - 1.5) * 1.1 * st.sc + UP * 0.4 * st.sc)
				end
			end
		end
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			put(t)
			return t < 1.3
		end, 1.4)
		S.warn(P, R, 1.1, c)
		S.anim(0.3, function(a)
			st.sc = 0.3 + 0.7 * S.ease.back(a)
		end)
		S.say(C + UP * 3, "SNIFF... SNIFF...", Color3.new(1, 1, 1), 0.9)
		-- inspira: si gonfia e risucchia (senza danni)
		S.seq({ { 0.5, function()
			S.anim(0.55, function(a)
				st.sc = 1 + 0.6 * a
			end)
			if not u.alive then
				return
			end
			local list = S.targets(u.team, P, R)
			for i = 1, #list do
				local t = list[i].u
				if t.alive then
					G.knock(t, G.flatDir(G.pos(t), P) * 25)
				end
			end
			S.show("beamto", C, { from = P + d * R, c = c })
		end }, { 1.1, function()
			if not u.alive then
				return
			end
			st.sc = 0.6
			S.show("label", C + UP * 3, { tx = "ETCIU'!", c = Color3.new(1, 1, 1), size = 1.4 })
			S.show("smoke", P, { c = cp, r = R })
			S.fx("force", { c = c, mode = "repel", pos = P, r = R, time = 0.5 })
			S.hit(u, P, R, 8 * k, { knock = 60, up = 15, fx = item.fx, bag = w })
			for i = 1, 6 do
				local ang = i * math.pi / 3
				local g = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cp, life = 1 })
				S.fly(g, C, S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R) + UP * 0.3, 0.5, 2)
			end
			for i = 1, #puffs do
				S.fade(puffs[i], 0.35)
			end
			for j = 1, 2 do
				S.fade(eyes[j], 0.35)
			end
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			cloud(ps, item, w)
		end,
	}
end
