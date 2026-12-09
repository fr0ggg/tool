-- DESIDERIO (stella R, buff): vita piena e un pizzico di forza in piu', come sempre. In piu' attorno alla
-- tua testa girano TRE STELLINE DEI DESIDERI. La prima scoppia: "UNO: VITA!", la seconda: "DUE: FORZA!".
-- La terza ci pensa un attimo... "TRE: UN BEL VOLO PER LUI!": vola dal nemico, si allarga sotto i suoi
-- piedi e diventa un TAPPETO ELASTICO a forma di stella (il cerchio e' l'avviso), "TOC!". La stella si
-- abbassa tutta molle sotto di lui, "BOIIIN...", e poi lo spara in cielo tra i brillantini: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local LIGHT = Color3.fromRGB(255, 250, 200)
	local NPT = 5

	local function wish(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cL = item.colors[2] or LIGHT
		local c = G.fxColor(item.fx, cG)
		local L = 3.4
		local small = {}
		for i = 1, 3 do
			small[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cG, neon = true, life = L })
		end
		-- la stella grande: un disco e cinque punte piatte
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = cG, neon = true, transp = 1, life = L })
		local pts = {}
		for i = 1, NPT do
			pts[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1, 1), color = cG, transp = 1, life = L })
		end
		local st = { gone = 0, star = nil, r = 0, dip = 0 }
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			local head = G.pos(u) + UP * 4
			for i = 1, 3 do
				if i > st.gone and small[i].Parent then
					local a = t * 4 + i * 2.1
					small[i].CFrame = CFrame.new(head + Vector3.new(math.cos(a) * 2.2, 0.3 * math.sin(t * 3 + i), math.sin(a) * 2.2))
				end
			end
			if st.star then
				local r = math.max(0.1, st.r)
				local base = CFrame.new(st.star + UP * (0.25 - st.dip)) * CFrame.Angles(0, t * 0.8, 0)
				disc.Size = Vector3.new(0.4, r * 1.6, r * 1.6)
				disc.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, NPT do
					local a = i * 2 * math.pi / NPT
					pts[i].Size = Vector3.new(0.4, r * 0.9, r * 1.4)
					pts[i].CFrame = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r * 1.35) * CFrame.Angles(math.pi / 2, 0, 0)
				end
			end
			return true
		end, L)
		S.show("label", G.pos(u) + UP * 7, { tx = "TRE DESIDERI!", c = cG, size = 1 })
		local function popWish(i, text)
			st.gone = i
			S.say(u.model, text, cG, 0.7)
			S.show("sparkle", S.cf(small[i]).Position, { c = cL, n = 5 })
			S.remove(small[i])
		end
		S.seq({
			{ 0.3, function()
				popWish(1, "UNO: VITA!")
			end },
			{ 0.6, function()
				popWish(2, "DUE: FORZA!")
				S.show("ring", G.pos(u), { c = cG, r = 3 })
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				st.gone = 3
				S.say(u.model, "TRE: UN BEL VOLO PER LUI!", cL, 1)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
				st.P = P
				S.warn(P, 3.8, 1.15, c)
				S.fly(small[3], S.cf(small[3]).Position, P + UP * 0.5, 0.5, 5, function()
					S.remove(small[3])
					st.star = P
					disc.Transparency = 0
					for i = 1, NPT do
						pts[i].Transparency = 0
					end
					S.anim(0.25, function(a)
						st.r = 2.4 * S.ease.back(a)
					end)
				end)
			end },
			{ 1.45, function()
				if st.P and u.alive then
					S.show("label", st.P + UP * 4, { tx = "TOC!", c = cG, size = 0.9 })
					S.hit(u, st.P, 3.8, 3 * k, { knock = 0, fx = item.fx, bag = bag })
					S.say(st.P + UP * 6, "BOIIIN...", cL, 0.6)
					S.anim(0.45, function(a)
						st.dip = 0.9 * S.ease.out(a)
					end)
				end
			end },
			{ 1.95, function()
				if not (st.P and u.alive) then
					return
				end
				S.anim(0.15, function(a)
					st.dip = 0.9 - 1.8 * a
				end)
				S.show("label", st.P + UP * 8, { tx = "BOING!", c = cG, size = 1.5 })
				S.show("sparkle", st.P + UP * 4, { c = cL, n = 12 })
				S.hit(u, st.P, 3.8, 9 * k, { knock = 8, up = 30, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.fade(disc, 0.35)
				for i = 1, NPT do
					S.fade(pts[i], 0.35)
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
			G.after(0.05, function()
				wish(ps, item)
			end, "desiderio")
		end,
	}
end
