-- STRADA ROMANA (stella T, move): corri dritto e lontanissimo, come sempre. In piu' sotto il nemico la
-- strada si lastrica da sola: otto lastroni di pietra piovono giu' uno dopo l'altro, "CLAC! CLAC! CLAC!",
-- e si incastrano tra i due cordoli (la strada che si accende e' l'avviso). Poi fa la SCHIENA D'ASINO,
-- come le strade antiche che fanno scolare la pioggia: si inarca nel mezzo e lui scivola di lato nel
-- fosso, "SCIUUU!". Dal fosso spunta la pietra miliare, "MIGLIO I", che lo sbalza in aria: "SEMPRE DRITTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 145, 135)
	local DARK = Color3.fromRGB(95, 90, 85)
	local GOLD = Color3.fromRGB(255, 200, 80)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or STONE
		local c2 = item.colors[2] or DARK
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local F = S.face(P, d)
		local L = 3.8
		local stones = {}
		for i = 1, 8 do
			stones[i] = { a = 0, p = S.part({ size = Vector3.new(2.9, 0.6, 3.3), color = (i % 3 == 0) and c2 or c1, mat = "Slate", life = L }) }
		end
		local curbs = {}
		for i = 1, 2 do
			curbs[i] = S.part({ size = Vector3.new(0.7, 0.9, 14), color = c2, mat = "Slate", life = L })
		end
		local stele = S.part({ shape = "Cylinder", size = Vector3.new(5, 1.6, 1.6), color = c1, mat = "Slate", life = L })
		-- arch: schiena d'asino (0..1); curbY: cordoli che salgono; steleY/steleP: pietra miliare
		local st = { arch = 0, curbY = -1, steleY = -6, steleP = P, shake = 0 }
		S.loop(function(dt, t)
			if not stele.Parent then
				return false
			end
			for i = 1, 8 do
				local s = stones[i]
				local col = (i % 2 == 0) and 1 or -1
				local z = -5.1 + math.floor((i - 1) / 2) * 3.4
				local drop = (1 - s.a) * 7
				-- le due file si alzano in mezzo e si inclinano verso i fossi ai lati
				s.p.CFrame = F * CFrame.new(0, 0.3 + st.arch * 1.6, z) * CFrame.Angles(0, 0, -col * st.arch * 0.45)
					* CFrame.new(col * 1.5, drop, 0) * CFrame.Angles(drop * 0.3, 0, 0)
			end
			curbs[1].CFrame = F * CFrame.new(-3.4, st.curbY, 0)
			curbs[2].CFrame = F * CFrame.new(3.4, st.curbY, 0)
			local wob = math.sin(t * 40) * 0.15 * st.shake
			stele.CFrame = CFrame.new(st.steleP + UP * (st.steleY + 2.5) + sd * wob) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.curbY = -1 + 1.45 * a
		end)
		S.warn(P, 4.5, 1.4, c)
		for i = 1, 8 do
			G.after(0.05 + i * 0.08, function()
				S.anim(0.22, function(a)
					stones[i].a = a * a
				end)
				if i == 1 or i == 4 or i == 8 then
					S.show("label", P + UP * (4 + i * 0.3), { tx = "CLAC!", c = c1, size = 0.8 })
				end
			end, "strada_romana")
		end
		S.seq({
			{ 0.9, function()
				S.say(P + UP * 5, "SCHIENA D'ASINO!", c, 0.8)
				for i = 1, 8 do
					stones[i].p.Material = Enum.Material.Neon
				end
			end },
			{ 1.3, function()
				S.anim(0.25, function(a)
					st.arch = S.ease.back(a)
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + sd * 4 + UP * 4, { tx = "SCIUUU!", c = c, size = 1.1 })
				S.show("smoke", P + sd * 4, { c = c1, n = 5 })
				-- il colpo parte dal lato opposto: la spinta lo porta nel fosso
				S.hit(u, P - sd * 3.5, 5.5, 7 * k, { knock = 26, up = 6, fx = item.fx, bag = bag })
				for i = 1, 8 do
					stones[i].p.Material = Enum.Material.Slate
				end
			end },
			{ 1.8, function()
				if e.alive and (G.pos(e) - P).Magnitude < 25 then
					st.steleP = S.ground(G.pos(e))
				else
					st.steleP = S.ground(P + sd * 6)
				end
				S.warn(st.steleP, 3.2, 0.65, c)
				st.shake = 1
				S.anim(0.3, function(a)
					st.steleY = -6 + 2.5 * a
				end)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				st.shake = 0
				S.anim(0.18, function(a)
					st.steleY = -3.5 + 3.5 * S.ease.back(a)
				end)
				S.show("label", st.steleP + UP * 7, { tx = "MIGLIO I", c = GOLD, size = 1.2 })
				S.fx("uproot", { pos = st.steleP, r = 3 })
				S.hit(u, st.steleP, 3.2, 8 * k, { knock = 8, up = 34, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				S.say(stele, "SEMPRE DRITTO!", GOLD, 0.9)
				S.anim(0.4, function(a)
					st.arch = 1 - a
				end)
			end },
			{ 3.3, function()
				for i = 1, 8 do
					S.fade(stones[i].p, 0.4)
				end
				S.fade(curbs[1], 0.4)
				S.fade(curbs[2], 0.4)
				S.fade(stele, 0.4)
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
				go(ps, item)
			end, "strada_romana")
		end,
	}
end
