-- CAMPANELLO DELLA RECEPTION (stella P, aura): DIN DIN DIN e tutti restano storditi ad aspettare, come
-- sempre. In piu' per terra, da te fino al nemico, spunta una FILA di campanellini dorati, e sotto di lui ce
-- n'e' uno gigante (il cerchio e' l'avviso). Suonano a catena, uno dopo l'altro, "DIN! DIN! DIN!", sempre
-- piu' vicini, finche' il bottone del gigante scatta: "DIIIIN!", e lui salta su stordito. Poi "TUTTI
-- INSIEME!": la fila intera suona di nuovo e ogni campanellino scuote chi gli sta accanto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local N = 5

	local function bell(pos, s, cG, cB, life)
		local b = {}
		b.base = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.2, 2.2) * s, color = cB, life = life })
		b.dome = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.5, 1.8) * s, color = cG, mat = "Metal", life = life })
		b.knob = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45) * s, color = cG, mat = "Metal", life = life })
		b.pos, b.s, b.press, b.sink = pos, s, 0, 2 * s
		return b
	end

	local function put(b)
		local p = b.pos - UP * b.sink
		local s = b.s
		b.base.CFrame = CFrame.new(p + UP * 0.15 * s) * CFrame.Angles(0, 0, math.pi / 2)
		b.dome.CFrame = CFrame.new(p + UP * 0.4 * s)
		b.knob.CFrame = CFrame.new(p + UP * (1.25 - 0.35 * b.press) * s)
	end

	local function ding(b, word, c)
		S.anim(0.08, function(a)
			b.press = a
		end, function()
			S.anim(0.15, function(a)
				b.press = 1 - a
			end)
		end)
		S.show("ring", b.pos + UP * 0.5, { c = c, r = 2 * b.s })
		if word then
			S.show("label", b.pos + UP * (2 + b.s), { tx = word, c = c, size = 0.5 + b.s * 0.25 })
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cG = item.colors[1] or GOLD
			local cB = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, cG)
			local L = 3.8
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or S.front(u, 14))
			local O = S.ground(G.pos(u))
			local bells = {}
			for i = 1, N do
				bells[i] = bell(S.ground(O:Lerp(P, i / (N + 1))), 1, cG, cB, L)
			end
			local big = bell(P, 2.4, cG, cB, L)
			bells[N + 1] = big
			S.loop(function()
				if not big.dome.Parent then
					return false
				end
				for i = 1, N + 1 do
					put(bells[i])
				end
				return true
			end, L)
			for i = 1, N + 1 do
				local b = bells[i]
				local s0 = b.sink
				S.anim(0.3, function(a)
					b.sink = s0 * (1 - S.ease.back(a))
				end)
			end
			S.warn(P, 4, 1.4, c)
			S.say(P + UP * 6, "PREGO, SUONARE!", cG, 0.7)
			for i = 1, N do
				G.after(0.5 + i * 0.15, function()
					ding(bells[i], "DIN!", cG)
				end, "campanello catena")
			end
			G.after(1.45, function()
				if not u.alive then
					return
				end
				ding(big, "DIIIIN!", c)
				S.shake(P, 0.5)
				S.show("ring", P + UP, { c = c, r = 7 })
				S.hit(u, P, 4, 8 * k, { knock = 6, up = 10, stun = 0.8, fx = item.fx, bag = bag })
			end, "campanello gigante")
			G.after(1.65, function()
				S.say(P + UP * 7, "TUTTI INSIEME!", cG, 0.7)
				for i = 1, N do
					S.warn(bells[i].pos, 2.6, 0.65, c)
				end
				S.warn(P, 4, 0.65, c)
			end, "campanello avviso")
			G.after(2.3, function()
				if not u.alive then
					return
				end
				local seen = {}
				for i = 1, N + 1 do
					local b = bells[i]
					ding(b, (i == N + 1) and "DIN DIN DIN!" or nil, c)
					local r = (i == N + 1) and 4 or 2.6
					local _, list = S.hit(u, b.pos, r, 3 * k, { knock = 8, stun = 0.4, skip = seen, fx = item.fx, bag = bag })
					for j = 1, #list do
						seen[list[j].u] = true
					end
				end
			end, "campanello coro")
			G.after(2.9, function()
				for i = 1, N + 1 do
					local b = bells[i]
					S.fade(b.base, 0.4)
					S.fade(b.dome, 0.4)
					S.fade(b.knob, 0.4)
				end
			end, "campanello fine")
		end,
	}
end
