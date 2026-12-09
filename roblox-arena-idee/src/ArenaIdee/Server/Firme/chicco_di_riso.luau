-- CHICCO DI RISO (stella P, transform): diventi piccolo come un chicco come sempre. In piu' sopra il nemico
-- spunta un chicco di riso gigante che comincia a RADDOPPIARSI: "UNO...", "DUE...", "QUATTRO...", "OTTO!",
-- e ogni volta il mucchio sospeso si fa piu' grosso (il cerchio a terra avvisa). A "SEDICI!!" il mucchio non
-- ci sta piu' in aria: "FRANA!", tutti i chicconi gli piovono addosso e rotolano via tutto attorno,
-- lasciandolo lento come se camminasse nel riso. Alla fine: "ABBONDANZA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RICE = Color3.fromRGB(250, 248, 238)
	local CREAM = Color3.fromRGB(240, 228, 195)
	local WAVES = { { 1, "UNO..." }, { 2, "DUE..." }, { 4, "QUATTRO..." }, { 8, "OTTO!" } }

	local function rain(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RICE
		local cC = item.colors[2] or CREAM
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 180))
		local P = S.ground(G.pos(e))
		local H = P + UP * 10
		local L = 3.3
		local grains = {}
		local st = { wob = 0, falling = false }
		S.loop(function(dt, t)
			if st.falling then
				return false
			end
			for i = 1, #grains do
				local g = grains[i]
				if g.p.Parent then
					g.p.CFrame = CFrame.new(H + g.off) * CFrame.Angles(g.rx + math.sin(t * 18 + i) * st.wob, g.ry, 0)
				end
			end
			return u.alive
		end, L)
		S.warn(P, 4.5, 1.75, c)
		for w = 1, #WAVES do
			local n, tx = WAVES[w][1], WAVES[w][2]
			S.seq({ { 0.1 + (w - 1) * 0.35, function()
				if not u.alive then
					return
				end
				local cnt = #grains
				for j = 1, n do
					local i = cnt + j
					local a = i * 2.4
					local r = 0.4 + math.sqrt(i) * 0.9
					local off = Vector3.new(math.cos(a) * r, (i % 3) * 0.7 - math.sqrt(i) * 0.4, math.sin(a) * r)
					local p = S.part({ size = Vector3.new(1.2, 1.2, 2.6), color = (i % 2 == 0) and cC or cR, mat = "SmoothPlastic", cf = CFrame.new(H + off), life = L })
					grains[i] = { p = p, off = off, rx = (i * 1.3) % 3, ry = (i * 0.7) % 3 }
				end
				st.wob = 0.03 * w
				S.show("label", H + UP * (3 + w * 0.5), { tx = tx, c = cC, size = 0.6 + w * 0.15 })
				S.fx("pop", { c = cR, pos = H, r = 1 + w })
			end } })
		end
		S.seq({
			{ 1.5, function()
				st.wob = 0.3
				S.show("label", H + UP * 6, { tx = "SEDICI!!", c = cR, size = 1.3 })
				S.show("props", H, { c = cR, n = 10, mode = "cyl", size = 0.6 })
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				st.falling = true
				S.say(H + UP * 4, "FRANA!", cC, 0.5)
				for i = 1, #grains do
					local g = grains[i]
					local out = Vector3.new(g.off.X, 0, g.off.Z)
					S.fly(g.p, g.p.Position, S.ground(P + out * 1.6) + UP * 0.6, 0.3 + (i % 4) * 0.04, 1, nil, 1)
				end
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 4.5 })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 11 * k, { knock = 12, fx = item.fx, bag = bag })
				for _, t in ipairs(S.targets(u.team, P, 4.5)) do
					S.status(t, "slow", 2)
				end
			end },
			{ 2.5, function()
				S.say(P + UP * 5, "ABBONDANZA!", cC, 0.5)
				for i = 1, #grains do
					S.fade(grains[i].p, 0.5)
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
				rain(ps, item)
			end, "chicco_di_riso")
		end,
	}
end
