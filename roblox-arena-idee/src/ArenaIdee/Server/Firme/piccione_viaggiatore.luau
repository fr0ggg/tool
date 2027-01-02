-- PICCIONE VIAGGIATORE (stella M, summon): i piccioni postini volano e bombardano di lettere come sempre.
-- Ogni tanto uno si ferma, guarda il nemico e decide: "CRU? CASA NUOVA!". Gli fa volare in testa sei
-- rametti uno dopo l'altro e ci costruisce sopra un NIDO (il cerchio e' l'avviso): "NIDO!", e il nemico
-- rallenta col nido in testa. Poi il piccione ci si posa sopra tutto contento, "PLOF! CRU CRU!", e infine
-- riparte sbattendo le ali fortissimo: "FRRRR!", piume dappertutto, il nido si sfascia e lui vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 165)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local TWIG = Color3.fromRGB(120, 85, 50)

	local function nest(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model and target and target.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GREY
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, TWIG)
		local model = me.model
		local home = me.pos or G.pos(me)
		S.hold(me, 2.8)
		S.say(model, "CRU? CASA NUOVA!", cG, 0.9)
		local P = S.ground(G.pos(target))
		S.warn(P, 3.5, 0.9, c)
		local st = { head = G.pos(target) + UP * 2.6, f = {}, burst = 0, R = 1.1 }
		local sticks = {}
		for i = 1, 6 do
			sticks[i] = S.part({ size = Vector3.new(0.25, 0.25, 1.9), color = TWIG, mat = "Wood", life = 3 })
			st.f[i] = 0
		end
		S.loop(function(dt, t)
			if not sticks[1].Parent then
				return false
			end
			if target.alive and st.burst == 0 then
				st.head = G.pos(target) + UP * 2.6
			end
			for i = 1, 6 do
				local ang = i * math.pi / 3
				local r = st.R + st.burst * 5
				local slot = st.head + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r - UP * (st.burst * 2)
				local p = home:Lerp(slot, st.f[i]) + UP * math.sin(st.f[i] * math.pi) * 3
				local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
				sticks[i].CFrame = CFrame.lookAt(p, p + tang) * CFrame.Angles(0.25 * ((i % 2 == 0) and 1 or -1), 0, st.burst * t * 6)
			end
			return S.alive(rec)
		end, 3)
		for i = 1, 6 do
			G.after(0.1 * i, function()
				S.anim(0.3, function(a)
					st.f[i] = a
				end)
			end, "piccione rametto")
		end
		local P2 = P
		S.seq({
			{ 0.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", st.head + UP * 3, { tx = "NIDO!", c = TWIG, size = 0.9 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				P2 = S.ground(st.head)
				S.warn(P2, 3, 0.6, c)
				local from = me.pos or home
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = from:Lerp(st.head + UP * 1, a) + UP * math.sin(a * math.pi) * 2
					end
				end)
			end },
			{ 1.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P2 + UP * 7, { tx = "PLOF!", c = cG, size = 1 })
				if me.alive and me.model then
					S.say(me.model, "CRU CRU!", cG, 0.6)
				end
				S.hit(u, P2, 3, 4 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = rec })
				S.warn(P2, 4.5, 0.6, c)
			end },
			{ 2.1, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P2 + UP * 8, { tx = "FRRRR!", c = cW, size = 1.2 })
				S.show("props", P2 + UP * 4, { c = cW, mode = "ball", n = 10 })
				S.show("ring", P2 + UP * 2, { c = cW, r = 5 })
				S.hit(u, P2, 4.5, 6 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
				S.anim(0.4, function(a)
					st.burst = a
				end, function()
					for i = 1, 6 do
						S.fade(sticks[i], 0.2)
					end
				end)
				local from = me.pos or home
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = from:Lerp(home, a) + UP * math.sin(a * math.pi) * 4
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return nest(me, t, rec)
				end,
			}
		end,
	}
end
