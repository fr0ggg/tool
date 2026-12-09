-- TABELLONE DELLE PARTENZE (stella P, aura): le lettere che girano e confondono i nemici restano. In piu'
-- dietro al nemico si alza un TABELLONE nero e giallo: le palette girano "CLAC-CLAC-CLAC!" e la meta cambia
-- di continuo, "ISOLA DEI CALZINI... MONTE PANETTONE... LAGO DEL BRODINO...", mentre per terra il cerchio
-- avvisa. Poi la scritta si ferma su "PARTITO!" e tutte le palette si staccano e gli piovono addosso a
-- capriole: "CLAC CLAC CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(20, 20, 24)
	local YEL = Color3.fromRGB(255, 210, 40)
	local DEST = { "ISOLA DEI CALZINI", "MONTE PANETTONE", "LAGO DEL BRODINO", "VALLE DEI PISOLINI", "PARTITO!" }

	local function board(ps, item)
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
		local cK = item.colors[1] or BLACK
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cY)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local Bc = P + d * 5
		local st = { y = -9, spin = 1 }
		local frame = S.part({ size = Vector3.new(12, 5.4, 0.6), color = cK, life = L })
		local legL = S.part({ size = Vector3.new(0.5, 6, 0.5), color = cK, mat = "Metal", life = L })
		local legR = S.part({ size = Vector3.new(0.5, 6, 0.5), color = cK, mat = "Metal", life = L })
		local tiles = {}
		for r = 1, 2 do
			for i = 1, 6 do
				tiles[#tiles + 1] = { p = S.part({ size = Vector3.new(1.5, 1.8, 0.2), color = (i % 2 == 0) and cY or Color3.fromRGB(45, 45, 50), life = L }), x = -4.4 + (i - 1) * 1.76, y = (r == 1) and 1.2 or -1.2, ph = i * 0.7 + r }
			end
		end
		S.loop(function(dt, t)
			if not frame.Parent then
				return false
			end
			local base = S.face(Bc + UP * (9 + st.y), -d)
			frame.CFrame = base
			legL.CFrame = base * CFrame.new(-5, -5.5, 0)
			legR.CFrame = base * CFrame.new(5, -5.5, 0)
			for i = 1, #tiles do
				local tl = tiles[i]
				if not tl.free then
					tl.p.CFrame = base * CFrame.new(tl.x, tl.y, -0.4) * CFrame.Angles(st.spin * (t * 14 + tl.ph), 0, 0)
				end
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.y = -9 + 9 * S.ease.back(a)
		end)
		S.fx("build", { c = cY, pos = Bc, r = 4 })
		S.show("label", Bc + UP * 14, { tx = "CLAC-CLAC-CLAC!", c = cY, size = 0.8 })
		for i = 1, 4 do
			G.after(0.25 + (i - 1) * 0.4, function()
				if frame.Parent then
					S.say(Bc + UP * 12.5, DEST[i] .. "...", cY, 0.4)
				end
			end, "tabellone meta")
		end
		G.after(0.9, function()
			S.warn(P, 4.5, 1.3, c)
			S.say(P + UP * 6, "???", Color3.fromRGB(230, 120, 255), 0.8)
		end, "tabellone avviso")
		G.after(1.85, function()
			if not (u.alive and frame.Parent) then
				return
			end
			st.spin = 0
			S.say(Bc + UP * 12.5, DEST[5], Color3.fromRGB(255, 70, 50), 1)
			S.show("label", Bc + UP * 15, { tx = "DIN!", c = cY, size = 0.9 })
		end, "tabellone partito")
		G.after(2.15, function()
			if not (u.alive and frame.Parent) then
				return
			end
			for i = 1, #tiles do
				local tl = tiles[i]
				tl.free = true
				local from = tl.p.Position
				local to = P + Vector3.new(math.random(-25, 25) / 10, 0.4, math.random(-25, 25) / 10)
				S.fly(tl.p, from, to, 0.4 + (i % 4) * 0.04, 3, nil, 2)
			end
		end, "tabellone palette")
		G.after(2.65, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "CLAC CLAC CLAC!", c = c, size = 1.2 })
			S.show("props", P + UP * 2, { mode = "wedge", c = cY, n = 6, size = 0.5 })
			S.hit(u, P, 4.5, 9 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = bag })
		end, "tabellone colpo")
		G.after(3.1, function()
			S.fade(frame, 0.4)
			S.fade(legL, 0.4)
			S.fade(legR, 0.4)
			for i = 1, #tiles do
				S.fade(tiles[i].p, 0.3)
			end
		end, "tabellone via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				board(ps, item)
			end, "tabellone_partenze")
		end,
	}
end
