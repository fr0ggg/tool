-- PRATO (stella S, buff): a piedi nudi sull'erba ti rigeneri e corri leggero, come sempre. In piu' ti
-- sdrai a guardare le nuvole: "CHE FORMA HA QUELLA?". Sopra il nemico una nuvoletta cambia forma: prima
-- "UNA PECORELLA!", poi "UN PESCIOLINO!"... poi scende accanto a lui e diventa "UN... MARTELLO?!" di
-- nuvola, alto e dritto (il cerchio e' l'avviso). Il martello soffice cade di lato e lo schiaccia nel
-- prato: "BONK!", e si sfa in sbuffi bianchi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local SKY = Color3.fromRGB(120, 190, 255)
	-- forme fatte di 7 batuffoli: x = di lato, y = in alto
	local SHEEP = { { 0, 0 }, { 1.3, 0.3 }, { -1.3, 0.3 }, { 0, 0.9 }, { 2.4, 0.9 }, { 0.9, -1.1 }, { -0.9, -1.1 } }
	local FISH = { { 0, 0 }, { 1.2, 0 }, { -1.2, 0 }, { 2.3, 0.1 }, { -2.4, 0.8 }, { -2.4, -0.8 }, { 0, 1 } }
	-- martello in piedi accanto al nemico: manico basso, testa in cima
	local HAMMER = { { 0, 1.2 }, { 0, 2.4 }, { 0, 3.6 }, { 0, 4.8 }, { -1.3, 4.8 }, { 1.3, 4.8 }, { 0, 5.9 } }

	local function clouds(ps, item)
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
		local cW = item.colors[3] or WHITE
		local c = G.fxColor(item.fx, SKY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = P + UP * 11
		local Q = P - side * 4.8
		local L = 3.6
		S.say(u.model or G.pos(u), "CHE FORMA HA QUELLA?", SKY, 0.9)
		local puffs = {}
		for i = 1, 7 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cW, transp = 0.1, life = L })
		end
		-- from/to: posizioni dei batuffoli, a: avanzamento della trasformazione, swing: caduta del martello
		local st = { from = {}, to = {}, a = 0, swing = 0, hammer = false, size = 0 }
		local function shape(list, origin)
			local out = {}
			for i = 1, 7 do
				out[i] = origin + side * list[i][1] + UP * list[i][2]
			end
			return out
		end
		local function morph(list, origin, t)
			for i = 1, 7 do
				st.from[i] = puffs[i].Position
			end
			st.to = shape(list, origin)
			st.a = 0
			S.anim(t, function(a)
				st.a = S.ease.inOut(a)
			end)
		end
		st.to = shape(SHEEP, C)
		for i = 1, 7 do
			st.from[i] = st.to[i]
		end
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			local rot = CFrame.fromAxisAngle(d, st.swing * math.pi / 2)
			for i = 1, 7 do
				local p = st.from[i]:Lerp(st.to[i], st.a) + UP * math.sin(t * 2 + i) * 0.15
				if st.hammer then
					p = Q + rot * (p - Q)
				end
				puffs[i].CFrame = CFrame.new(p)
				puffs[i].Size = Vector3.new(2.2, 2.2, 2.2) * st.size
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.size = S.ease.back(a)
		end)
		S.say(C + UP * 3, "UNA PECORELLA!", cW, 0.6)
		S.seq({
			{ 0.7, function()
				morph(FISH, C, 0.4)
				S.say(C + UP * 3, "UN PESCIOLINO!", SKY, 0.6)
			end },
			{ 1.3, function()
				morph(HAMMER, Q, 0.45)
				S.warn(P, 3.4, 1.15, c)
				S.show("spot", P, { c = SKY, dur = 1.1 })
			end },
			{ 1.8, function()
				st.hammer = true
				S.say(Q + UP * 8, "UN... MARTELLO?!", cW, 0.7)
			end },
			{ 2.2, function()
				S.anim(0.25, function(a)
					st.swing = a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "BONK!", c = SKY, size = 1.3 })
					S.fx("poof", { c = cW, pos = P + UP * 1.5, r = 4 })
					S.shake(P, 0.4)
					local _, list = S.hit(u, P, 3.4, 12 * k, { knock = 8, up = 6, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "stun", 0.8)
					end
				end)
			end },
			{ 2.8, function()
				for i = 1, 7 do
					S.fade(puffs[i], 0.35)
				end
				S.say(G.pos(u) + UP * 4, "CHE BEL PRATO...", Color3.fromRGB(110, 200, 80), 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				clouds(ps, item)
			end, "prato")
		end,
	}
end
