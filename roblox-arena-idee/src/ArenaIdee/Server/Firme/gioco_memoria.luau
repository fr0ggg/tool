-- MEMORY (stella O, aura): chi ti sta vicino dimentica cosa stava facendo e si addormenta, come sempre.
-- In piu' attorno al nemico spuntano da terra sei CARTE coperte, in cerchio. Se ne girano due: "MELA"...
-- "PERA"... "NO!", si rigirano. Altre due: "GATTO"... "GATTO"... "COPPIA!": le due carte si illuminano
-- (il cerchio avvisa) e volano una contro l'altra chiudendosi sul nemico come due mani che applaudono,
-- "CLAC!". Lui si scorda pure di stare sveglio: "ZZZ...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local GOLD = Color3.fromRGB(255, 215, 80)

	local function play(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(110, 190, 255)
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local R = 5
		local L = 2.8
		local cards = {}
		for i = 1, 6 do
			local an = (i - 1) * math.pi / 3
			local pos = P + Vector3.new(math.cos(an) * R, 0, math.sin(an) * R)
			cards[i] = { p = S.part({ size = Vector3.new(2.2, 3.2, 0.15), color = cA, life = L }), pos = pos, rot = 0, y = -3.5, home = pos }
		end
		local st = { on = true }
		S.loop(function()
			if not (st.on and cards[1].p.Parent) then
				return false
			end
			for i = 1, 6 do
				local cd = cards[i]
				local look = G.flatDir(cd.pos, P)
				cd.p.CFrame = S.face(cd.pos + UP * (1.7 + cd.y), look) * CFrame.Angles(0, cd.rot, 0)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			for i = 1, 6 do
				cards[i].y = -3.5 * (1 - S.ease.back(a))
			end
		end)
		S.say(u.model, "MEMORY!", cA, 0.6)
		local function flip(i, word, back)
			local cd = cards[i]
			S.anim(0.2, function(a)
				cd.rot = math.pi * a
				if a > 0.5 and cd.p.Parent then
					cd.p.Color = back and cA or cW
				end
			end, function()
				if not back then
					S.show("label", cd.pos + UP * 4.2, { tx = word, c = cA, size = 0.6 })
				end
				cd.rot = back and 0 or math.pi
			end)
		end
		G.after(0.4, function()
			flip(1, "MELA")
			flip(4, "PERA")
		end, "memory giro 1")
		G.after(0.85, function()
			S.say(P + UP * 5, "NO!", Color3.fromRGB(255, 80, 80), 0.5)
			flip(1, nil, true)
			flip(4, nil, true)
		end, "memory rigira")
		G.after(1.1, function()
			flip(2, "GATTO")
			flip(5, "GATTO")
		end, "memory giro 2")
		local lock
		G.after(1.35, function()
			if not u.alive then
				return
			end
			lock = e.alive and (G.pos(e) - P).Magnitude < R and S.ground(G.pos(e)) or P
			S.say(P + UP * 5, "COPPIA!", GOLD, 0.6)
			S.warn(lock, 2.6, 0.65, c)
			for _, i in ipairs({ 2, 5 }) do
				cards[i].p.Material = Enum.Material.Neon
				cards[i].p.Color = GOLD
			end
		end, "memory coppia")
		G.after(2.0, function()
			if not (u.alive and lock) then
				return
			end
			local a0, b0 = cards[2].pos, cards[5].pos
			S.anim(0.15, function(a)
				cards[2].pos = a0:Lerp(lock, a * 0.9)
				cards[5].pos = b0:Lerp(lock, a * 0.9)
			end, function()
				S.show("label", lock + UP * 5.5, { tx = "CLAC!", c = GOLD, size = 1.2 })
				S.fx("pop", { c = GOLD, pos = lock + UP * 2, r = 2 })
				local _, list = S.hit(u, lock, 2.6, 9 * k, { knock = 8, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "sleep", 1.2)
					S.show("glyphs", list[j].u, { tx = "ZZZ", c = cA, n = 5, mode = "rise" })
				end
				for i = 1, 6 do
					S.fade(cards[i].p, 0.5)
				end
			end)
		end, "memory clac")
		G.after(L, function()
			st.on = false
		end, "memory stop")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			play(ps, item)
		end,
	}
end
