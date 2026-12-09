-- DISSUASORE (stella Q, uproot): strappi il paletto dal marciapiede e glielo pianti in testa, come sempre.
-- In piu' attorno al nemico spuntano dal selciato TRE paletti con la catenella bianca e rossa: "TUC! TUC!
-- TUC! ZONA PEDONALE!". I paletti si mettono a girargli attorno sempre piu' stretti e la catenella si
-- attorciglia (il cerchio e' l'avviso): "ATTORCIGLIA...". Quando e' tesa al massimo la catenella si sgancia,
-- "SDENG!": i paletti schizzano via e il nemico gira come una trottola che si srotola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(60, 60, 68)
	local YELLOW = Color3.fromRGB(250, 200, 40)
	local RED = Color3.fromRGB(220, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local N = 3

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cD = item.colors[1] or DARK
			local cY = item.colors[2] or YELLOW
			local c = G.fxColor(item.fx, cY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.6
				local poles, bands, caps, links = {}, {}, {}, {}
				for i = 1, N do
					poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.9, 0.9), color = cD, mat = "Metal", life = L })
					bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.95, 0.95), color = cY, neon = true, life = L })
					caps[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cD, mat = "Metal", life = L })
					links[2 * i - 1] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = RED, life = L })
					links[2 * i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = WHITE, life = L })
				end
				-- y: uscita da terra; ang/spd: giro attorno; r: quanto sono larghi; sag: la catenella pende
				local st = { y = { -4, -4, -4 }, ang = 0, spd = 0, r = 5.5, sag = 1.2, chain = true, fly = 0 }
				S.loop(function(dt, t)
					if not poles[1].Parent then
						return false
					end
					st.ang = st.ang + st.spd * dt
					local tops = {}
					for i = 1, N do
						local a = st.ang + i * 2 * math.pi / N
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local B = P + out * (st.r + st.fly * 9) + UP * (st.y[i] + st.fly * 5)
						local tilt = CFrame.Angles(0, 0, math.pi / 2 + st.fly * 6)
						poles[i].CFrame = CFrame.new(B + UP * 1.5) * tilt
						bands[i].CFrame = poles[i].CFrame * CFrame.new(0.8, 0, 0)
						caps[i].CFrame = poles[i].CFrame * CFrame.new(1.6, 0, 0)
						tops[i] = B + UP * 2.7
					end
					for i = 1, N do
						local a, b = tops[i], tops[i % N + 1]
						local m = (a + b) / 2 - UP * st.sag
						if st.chain then
							bar(links[2 * i - 1], a, m, 0.25)
							bar(links[2 * i], m, b, 0.25)
						end
						links[2 * i - 1].Transparency = st.chain and 0 or 1
						links[2 * i].Transparency = st.chain and 0 or 1
					end
					return S.alive(rec)
				end, L)
				for i = 1, N do
					G.after((i - 1) * 0.12, function()
						S.anim(0.2, function(a)
							st.y[i] = -4 * (1 - S.ease.back(a))
						end)
						S.show("label", P + UP * (5 + i), { tx = "TUC!", c = cY, size = 0.6 })
					end, "dissuasore tuc")
				end
				S.warn(P, 5.5, 0.9, c)
				S.seq({
					{ 0.4, function()
						S.say(P + UP * 9, "ZONA PEDONALE!", cY, 0.8)
					end },
					{ 0.6, function()
						S.say(P + UP * 7, "ATTORCIGLIA...", WHITE, 0.8)
						S.anim(0.9, function(a)
							st.spd = 2 + a * 8
							st.r = 5.5 - 2.5 * a
							st.sag = 1.2 * (1 - a)
						end)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 4, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						S.show("label", P + UP * 5, { tx = "STRETTO!", c = RED, size = 0.9 })
						S.warn(P, 4.5, 0.9, c)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.chain = false
						st.spd = 0
						S.anim(0.5, function(a)
							st.fly = a
						end)
						S.show("label", P + UP * 7, { tx = "SDENG!", c = cY, size = 1.4 })
						S.fx("pulse", { c = c, pos = P, r = 5 })
						local n, list = S.hit(u, P, 4.5, 9 * k, { knock = 24, up = 14, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1, 1, u)
						end
						S.show("glyphs", P + UP * 4, { tx = "@", c = WHITE, mode = "swirl", n = 4, r = 2 })
					end },
					{ 2.5, function()
						for i = 1, N do
							S.fade(poles[i], 0.35)
							S.fade(bands[i], 0.35)
							S.fade(caps[i], 0.35)
						end
					end },
				})
			end, "dissuasore")
		end,
	}
end
