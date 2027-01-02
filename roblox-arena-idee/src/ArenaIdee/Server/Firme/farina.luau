-- FARINA (stella J, bomb): si fa la pasta in casa! Il sacco di farina vola sopra il nemico, si rovescia e
-- attorno a lui versa la FONTANA di farina, un anello bianco come sulla spianatoia (il cerchio e' l'avviso).
-- "E ORA L'UOVO!": un uovo gigante si rompe sul bordo, "CIAC!", e il tuorlo scivola al centro e gli
-- incolla i piedi.
-- "IMPASTA!": i bordi della fontana crollano tutti verso il centro in una nuvola bianca enorme; chi c'e'
-- dentro resta tutto infarinato, non vede piu' niente e gira a vuoto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local BEIGE = Color3.fromRGB(220, 200, 160)
	local SHELL = Color3.fromRGB(250, 240, 220)
	local YOLK = Color3.fromRGB(255, 190, 30)
	local NR = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cW = item.colors[1] or WHITE
			local cB = item.colors[2] or BEIGE
			local c = G.fxColor(item.fx, cB)
			local R = math.clamp(((item.p and item.p.radius) or 13) * 0.5, 5, 8) * sz
			local sack = S.model(item, { height = 3 * sz })
			S.remove(sack, 3)
			local pos = S.ground(G.pos(u) + S.dir(u) * 4)
			S.place(sack, CFrame.new(pos))
			S.say(sack, "PASTA IN CASA!", cB, 0.7)
			local L = 3.4
			local ring = {}
			for i = 1, NR do
				ring[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cW, mat = "Sand", transp = 1, life = L })
			end
			local egg = S.part({ shape = "Ball", size = Vector3.new(2.4, 3, 2.4) * sz, color = SHELL, transp = 1, life = L })
			local yolk = S.part({ shape = "Ball", size = Vector3.new(3.4, 0.5, 3.4) * sz, color = YOLK, transp = 1, life = L })
			-- h = altezza dei bordi, r = raggio dell'anello (si stringe quando crolla)
			local st = { h = 0, r = R, P = nil }
			S.loop(function(dt, t)
				if not ring[1].Parent then
					return false
				end
				if st.P then
					for i = 1, NR do
						local a = i * math.pi * 2 / NR
						local p = st.P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
						ring[i].Size = Vector3.new(2.6 * sz, math.max(0.2, st.h), 2.6 * sz)
						ring[i].CFrame = CFrame.new(p + UP * st.h * 0.3)
					end
				end
				return true
			end, L)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and sack.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				st.P = P
				-- il sacco vola sopra di lui e si rovescia
				S.fly(sack, pos, P + UP * 6, 0.4, 3, function()
					if sack.Parent then
						S.place(sack, CFrame.new(P + UP * 6) * CFrame.Angles(math.pi * 0.8, 0, 0))
					end
				end)
				S.warn(P, R, 1.3, c)
				S.seq({
					{ 0.4, function()
						for i = 1, NR do
							ring[i].Transparency = 0
						end
						S.show("smoke", P + UP * 3, { c = cW, n = 6, r = R * 0.6 })
						S.anim(0.4, function(a)
							st.h = 2.2 * S.ease.back(a)
						end)
					end },
					{ 0.75, function()
						if sack.Parent then
							S.fade(sack, 0.3)
						end
						S.say(P + UP * 8, "E ORA L'UOVO!", YOLK, 0.6)
						egg.Transparency = 0
						st.E = P - G.flatDir(pos, P) * st.r
						S.fly(egg, st.E + UP * 16, st.E + UP * 3, 0.55, 0)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						egg.Transparency = 1
						yolk.Transparency = 0
						local E = st.E or P
						S.anim(0.2, function(a)
							yolk.CFrame = CFrame.new(E:Lerp(P, a) + UP * (0.25 + 2 * (1 - a)))
						end)
						S.show("label", E + UP * 5, { tx = "CIAC!", c = YOLK, size = 1.1 })
						S.show("props", E + UP * 3, { mode = "wedge", c = SHELL, n = 6, size = 0.6 })
						local _, list = S.hit(u, P, 3.5 * sz, 5 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1)
						end
						S.warn(P, R, 0.75, c)
						S.show("meter", P + UP * 7, { tx = "IMPASTA", c = cW, dur = 0.75 })
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- i bordi crollano verso il centro
						S.anim(0.2, function(a)
							st.r = R * (1 - 0.8 * a)
						end)
						S.show("label", P + UP * 8, { tx = "IMPASTA!", c = cW, size = 1.4 })
						S.fx("cloud", { c = cW, pos = P + UP * 2, r = R, time = 2 })
						S.fx("poof", { c = cW, pos = P + UP * 2, r = R })
						S.shake(P, 0.5)
						local _, list = S.hit(u, P, R, 9 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
						for i = 1, #list do
							local t = list[i].u
							S.status(t, "confuse", 1.6, 1, u)
							S.show("tint", t, { c = cW, dur = 1.8 })
						end
					end },
					{ 2.5, function()
						for i = 1, NR do
							S.fade(ring[i], 0.4)
						end
						S.fade(yolk, 0.5)
						S.show("smoke", P + UP * 3, { c = cW, n = 8, r = R * 0.7 })
					end },
				})
			end, "farina")
		end,
	}
end
