-- FURIA ANIMALE (stella T, transform): diventi una bestia veloce e forte, come sempre. In piu' in testa ti
-- spuntano delle ORECCHIE che cambiano animale ogni momento, "POP!", e con loro la mossa: ORECCHIE DA GATTO,
-- "MIAO!", e una zampata rosa sul nemico; ORECCHIE DA CONIGLIO, "TUMP TUMP!", e una zampona morbida batte
-- per terra sotto di lui; ORECCHIE DA LEONE con la criniera, e un ruggito da cartone animato, "GRAAAU!", che lo
-- spinge via (ogni mossa ha il suo cerchio d'avviso). Alla fine le orecchie spariscono: "...MIAO?"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 190)
	local WHITE = Color3.fromRGB(250, 248, 245)
	local LION = Color3.fromRGB(230, 160, 50)
	local MANE = Color3.fromRGB(170, 90, 30)
	-- forma delle orecchie per ogni animale: grandezza, distanza, colore
	local EARS = {
		{ size = Vector3.new(0.5, 0.9, 0.9), x = 0.6, y = 0.5, c = Color3.fromRGB(90, 90, 100), tx = "MIAO!" },
		{ size = Vector3.new(0.35, 2.2, 0.6), x = 0.4, y = 1.1, c = WHITE, tx = "TUMP TUMP!" },
		{ size = Vector3.new(0.7, 0.7, 0.4), x = 0.75, y = 0.35, c = LION, tx = "GRAAAU!" },
	}

	local function fury(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, LION)
		local L = 3.6
		local ears = {
			S.part({ shape = "Wedge", size = EARS[1].size, color = EARS[1].c, life = L }),
			S.part({ shape = "Wedge", size = EARS[1].size, color = EARS[1].c, life = L }),
		}
		local mane = {}
		for i = 1, 8 do
			mane[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = MANE, mat = "Fabric", transp = 1, life = L })
		end
		local st = { kind = 1, pop = 1, mane = 0 }
		S.loop(function()
			if not (ears[1].Parent and u.alive and u.root) then
				return false
			end
			local head = u.root.CFrame * CFrame.new(0, 2.4, 0)
			local e = EARS[st.kind]
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				ears[i].Size = e.size * st.pop
				ears[i].Color = e.c
				ears[i].CFrame = head * CFrame.new(sx * e.x, e.y * st.pop + 0.4, 0) * CFrame.Angles(0, 0, -sx * 0.2)
			end
			for i = 1, 8 do
				local a = i * math.pi / 4
				mane[i].Transparency = 1 - st.mane
				mane[i].CFrame = head * CFrame.new(math.cos(a) * 1.3, -0.4 + math.sin(a) * 1.3, 0.3)
			end
			return true
		end, L)
		local function swap(kind)
			st.kind = kind
			S.anim(0.25, function(a)
				st.pop = S.ease.back(a)
			end)
			S.show("label", G.pos(u) + UP * 6, { tx = "POP!", c = EARS[kind].c, size = 0.7 })
			S.say(u.model, EARS[kind].tx, EARS[kind].c, 0.6)
		end
		local function target()
			local e = S.enemy(u, 45)
			return e and S.ground(G.pos(e))
		end
		swap(1)
		local P1, P2, P3
		S.seq({
			-- 1: gatto, zampata
			{ 0.1, function()
				P1 = u.alive and target()
				if P1 then
					S.warn(P1, 3, 0.6, c)
				end
			end },
			{ 0.7, function()
				if not (u.alive and P1) then
					return
				end
				local d = G.flatDir(G.pos(u), P1)
				local side = Vector3.new(-d.Z, 0, d.X)
				local paw = S.part({ shape = "Ball", size = Vector3.new(2, 1, 2), color = PINK, life = 0.6 })
				S.anim(0.2, function(a)
					if paw.Parent then
						paw.CFrame = CFrame.new(P1 + UP * 2 + side * (3 - 6 * a))
					end
				end, function()
					S.fade(paw, 0.3)
				end)
				S.show("label", P1 + UP * 5, { tx = "ZAMPATA!", c = PINK, size = 0.9 })
				S.hit(u, P1, 3, 3 * k, { knock = 8, fx = item.fx, bag = bag })
			end },
			-- 2: coniglio, zampona che batte
			{ 0.9, function()
				swap(2)
				P2 = u.alive and target()
				if P2 then
					S.warn(P2, 3.5, 0.75, c)
				end
			end },
			{ 1.65, function()
				if not (u.alive and P2) then
					return
				end
				local foot = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.2, 4), color = WHITE, mat = "Fabric", life = 0.9, cf = CFrame.new(P2 + UP * 6) })
				S.anim(0.12, function(a)
					if foot.Parent then
						foot.CFrame = CFrame.new(P2 + UP * (6 - 5.4 * a))
					end
				end, function()
					S.fade(foot, 0.5)
				end)
				S.fx("thud", { pos = P2, r = 3.5 })
				S.show("label", P2 + UP * 5, { tx = "TUMP!", c = WHITE, size = 1 })
				S.hit(u, P2, 3.5, 4 * k, { knock = 6, up = 18, fx = item.fx, bag = bag })
			end },
			-- 3: leone, ruggito
			{ 1.9, function()
				swap(3)
				S.anim(0.3, function(a)
					st.mane = a
				end)
				P3 = u.alive and target()
				if P3 then
					S.warn(P3, 4, 0.8, c)
				end
			end },
			{ 2.7, function()
				if not (u.alive and P3) then
					return
				end
				local from = G.pos(u)
				local d = G.flatDir(from, P3)
				S.show("label", G.pos(u) + UP * 7, { tx = "GRAAAU!", c = LION, size = 1.5 })
				S.show("ring", G.pos(u) + UP, { c = LION, r = 8 })
				S.fx("cone", { c = c, dir = d, from = from, range = (P3 - from).Magnitude + 4 })
				S.shake(from, 0.6)
				S.hit(u, P3, 4, 7 * k, { knock = 35, up = 8, fx = item.fx, bag = bag })
			end },
			{ 3.1, function()
				S.anim(0.3, function(a)
					st.pop = 1 - a
					st.mane = 1 - a
				end)
				if u.alive then
					S.say(u.model, "...MIAO?", PINK, 0.6)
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
			fury(ps, item)
		end,
	}
end
