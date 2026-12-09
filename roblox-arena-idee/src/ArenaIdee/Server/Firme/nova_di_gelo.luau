-- NOVA DI GELO (stella H, forza): l'onda di gelo che respinge tutti resta. Al primo colpo e poi ogni 3
-- l'onda fa l'ECO: lontano, tutto attorno a te, otto cristalli di ghiaccio spuntano da terra e brillano
-- ("...E RITORNO!", il grande cerchio azzurro e' l'avviso). Poi tornano indietro tutti insieme verso di te
-- come un anello che si stringe: chi viene preso si congela e viene trascinato verso il centro, dove i
-- cristalli si scontrano con un "CRASH!" di schegge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local N = 8

	local function echo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		local O = S.ground(G.pos(u))
		local R0 = 22 * math.clamp(item.size or 1, 0.8, 1.3)
		local hid = CFrame.new(O - UP * 6)
		local cr = {}
		for i = 1, N do
			cr[i] = S.part({ cf = hid, size = Vector3.new(1.2, 3.2, 1.2), color = c, mat = "Glass", transp = 0.15, life = 3 })
		end
		local seen = {}
		local function put(r, rise, spin)
			for i = 1, N do
				local a = i * 2 * math.pi / N + spin
				local p = O + Vector3.new(math.cos(a), 0, math.sin(a)) * r
				if cr[i].Parent then
					cr[i].CFrame = CFrame.new(p + UP * (1.6 * rise - 1.6 + 1.2)) * CFrame.Angles(0, a, math.rad(15))
				end
			end
		end
		S.warn(O, R0, 0.8, c)
		S.show("ring", O, { c = c, r = R0 })
		S.loop(function(dt, t)
			if not u.alive then
				for i = 1, N do
					S.fade(cr[i], 0.3)
				end
				return false
			end
			if t < 0.8 then
				put(R0, math.min(1, t / 0.3), 0)
				if t >= 0.3 and not seen.said then
					seen.said = true
					S.say(u.model, "...E RITORNO!", c, 0.8)
				end
				return true
			end
			local a = math.min(1, (t - 0.8) / 0.6)
			local r = R0 * (1 - a * a) + 1.5 * a * a
			put(r, 1, a * 1.2)
			local list = S.targets(u.team, O, r + 2)
			for i = 1, #list do
				local v = list[i].u
				local vp = G.pos(v)
				local flat = Vector3.new(vp.X - O.X, 0, vp.Z - O.Z).Magnitude
				if not seen[v] and flat >= r - 2.5 then
					seen[v] = true
					S.hitOne(u, v, 7 * k, { knock = 0, freeze = 0.8, fx = item.fx, bag = w })
					local inward = G.flatDir(vp, O)
					G.knock(v, inward * math.min(40, flat * 2) + UP * 8)
				end
			end
			if a >= 1 then
				S.show("label", O + UP * 5, { tx = "CRASH!", c = c, size = 1.2 })
				S.fx("nova", { c = c, pos = O, r = 6 })
				for i = 1, N do
					local p = cr[i]
					if p.Parent then
						local ang = i * 2 * math.pi / N
						S.fly(p, p.Position, S.ground(O + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 7), 0.5, 4, nil, 1)
						S.fade(p, 0.6)
					end
				end
				return false
			end
			return true
		end, 2)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 3 == 1 then
				echo(ps, item, w)
			end
		end,
	}
end
