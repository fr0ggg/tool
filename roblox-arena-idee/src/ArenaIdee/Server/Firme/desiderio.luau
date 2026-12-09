-- DESIDERIO (stella R, buff): vita piena e un pizzico di forza in piu', come sempre. In piu' attorno alla
-- tua testa girano TRE STELLINE DEI DESIDERI. La prima scoppia: "UNO: VITA!", la seconda: "DUE: FORZA!".
-- E la terza? "TRE: ALTRI CENTO DESIDERI!". La stellina vola sopra il nemico e si divide in tre, "PLIN!",
-- poi in nove, "PLIN PLIN PLIN!"... sono troppe e non stanno piu' su: "TROPPI!", e gli piovono addosso
-- tutte insieme (il cerchio dorato avvisa).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local LIGHT = Color3.fromRGB(255, 250, 200)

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
		local L = 3.3
		local small = {}
		for i = 1, 3 do
			small[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cG, neon = true, life = L })
		end
		-- le nove stelline figlie (nascoste finche' la terza non si divide)
		local kids = {}
		for i = 1, 9 do
			kids[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = (i % 2 == 0) and cL or cG, neon = true, transp = 1, life = L })
		end
		-- gone: quante stelline hanno lasciato la testa; split: 0 una, 1 tre, 2 nove; top: dove galleggiano
		local st = { gone = 0, split = 0, top = nil, fall = 0, P = nil, e = nil, locked = false }
		S.loop(function(dt, t)
			if not kids[1].Parent then
				return false
			end
			local head = G.pos(u) + UP * 4
			for i = 1, 3 do
				if i > st.gone and small[i].Parent then
					local a = t * 4 + i * 2.1
					small[i].CFrame = CFrame.new(head + Vector3.new(math.cos(a) * 2.2, 0.3 * math.sin(t * 3 + i), math.sin(a) * 2.2))
				end
			end
			-- la nuvola di stelline segue il nemico finche' non compare il cerchio
			if st.e and st.e.alive and not st.locked and st.P then
				st.P = S.ground(G.pos(st.e))
				st.top = st.P + UP * 8
			end
			if st.split > 0 and st.top then
				for i = 1, 9 do
					local g = math.floor((i - 1) / 3)
					local a1 = g * 2.09 + t * 1.5
					local p
					if st.split == 1 then
						p = st.top + Vector3.new(math.cos(a1) * 1.6, 0, math.sin(a1) * 1.6)
					else
						local a2 = a1 + ((i - 1) % 3) * 2.09 + t * 3
						p = st.top + Vector3.new(math.cos(a1) * 2.4 + math.cos(a2) * 1.1, 0.3 * math.sin(t * 6 + i), math.sin(a1) * 2.4 + math.sin(a2) * 1.1)
					end
					if st.fall > 0 then
						local land = st.P + Vector3.new(p.X - st.top.X, 0, p.Z - st.top.Z) * 1.2 + UP * 0.5
						p = p:Lerp(land, st.fall * st.fall)
					end
					kids[i].CFrame = CFrame.new(p)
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
			{ 0.25, function()
				popWish(1, "UNO: VITA!")
			end },
			{ 0.5, function()
				popWish(2, "DUE: FORZA!")
				S.show("ring", G.pos(u), { c = cG, r = 3 })
			end },
			{ 0.7, function()
				if not u.alive then
					return
				end
				st.gone = 3
				S.say(u.model, "TRE: ALTRI CENTO DESIDERI!", cL, 0.9)
				local e = S.enemy(u, 55)
				st.e = e
				st.P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
				st.top = st.P + UP * 8
				S.fly(small[3], S.cf(small[3]).Position, st.top, 0.35, 3)
			end },
			{ 1.05, function()
				if not (st.P and u.alive) then
					return
				end
				S.remove(small[3])
				st.split = 1
				for i = 1, 9 do
					if i % 3 == 1 then
						kids[i].Transparency = 0
					end
				end
				S.show("label", st.top + UP * 2, { tx = "PLIN!", c = cG, size = 0.9 })
			end },
			{ 1.35, function()
				if not st.P then
					return
				end
				st.split = 2
				for i = 1, 9 do
					kids[i].Transparency = 0
				end
				st.locked = true
				S.warn(st.P, 4, 0.65, c)
				S.show("label", st.top + UP * 2.5, { tx = "PLIN PLIN PLIN!", c = cL, size = 1 })
				S.show("sparkle", st.top, { c = cL, n = 8 })
			end },
			{ 1.65, function()
				if not (st.P and u.alive) then
					return
				end
				S.say(st.top + UP * 1.5, "TROPPI!", cG, 0.6)
				S.anim(0.35, function(a)
					st.fall = a
				end)
			end },
			{ 2.0, function()
				if not (st.P and u.alive) then
					return
				end
				S.show("label", st.P + UP * 6, { tx = "PIOGGIA DI DESIDERI!", c = cG, size = 1.3 })
				S.show("sparkle", st.P + UP * 2, { c = cL, n = 14 })
				S.shake(st.P, 0.5)
				S.hit(u, st.P, 4, 9 * k, { knock = 10, up = 16, fx = item.fx, bag = bag })
				for i = 1, 9 do
					S.fade(kids[i], 0.3)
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
