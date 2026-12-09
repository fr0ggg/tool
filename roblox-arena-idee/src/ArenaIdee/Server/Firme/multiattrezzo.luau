-- MULTIATTREZZO (stella N, melee): i tre colpi con un attrezzo diverso restano. Al primo colpo e poi ogni
-- quinto accanto al nemico si pianta un MULTIATTREZZO gigante (il cerchio e' l'avviso) che apre uno alla
-- volta i suoi attrezzi piu' strani: il PETTINE che lo spettina ("PETTINATINA!"), il VENTAGLIO che gli fa
-- vento ("FRESCHINO!") e la TROMBETTA che lo stordisce ("PEREPE'!"). Alla fine "TUTTO APERTO!": tutti gli
-- attrezzi si aprono insieme a ruota, come la coda di un pavone, e girano sbalzandolo lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(205, 40, 45)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local GOLD = Color3.fromRGB(240, 200, 70)
	local FAN = Color3.fromRGB(120, 200, 230)
	-- attrezzi: nome, misura della testa, colore della testa, forma
	local TOOLS = {
		{ "PETTINE", Vector3.new(1.8, 0.3, 1.2), SILVER },
		{ "VENTAGLIO", Vector3.new(3, 0.15, 2), FAN },
		{ "TROMBETTA", Vector3.new(1.4, 1.4, 1.4), GOLD, "Ball" },
		{ "LIMA", Vector3.new(0.6, 0.3, 1.6), SILVER },
		{ "CAVATAPPI", Vector3.new(0.8, 0.8, 0.8), SILVER, "Ball" },
	}

	local function unfold(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.multiT = G.now() + 3.8
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local Bp = P - side * 3.5
		local Hn = Bp + UP * 6.5
		local toward = side
		local body = S.part({ size = Vector3.new(1.6, 6.5, 1.2), color = cR, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.3, 1.3), color = cS, mat = "Metal", life = L })
		local st = { y = 12, phi = {}, spin = 0, wig = 0 }
		local arm, head = {}, {}
		for i = 1, #TOOLS do
			st.phi[i] = math.pi - 0.12
			arm[i] = S.part({ size = Vector3.new(0.5, 0.3, 4.4), color = cS, mat = "Metal", life = L })
			head[i] = S.part({ size = TOOLS[i][2], shape = TOOLS[i][4], color = (i == 1) and cS or TOOLS[i][3], life = L })
		end
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local off = UP * st.y
			body.CFrame = S.face(Bp + UP * 3.25 + off, d)
			local h = Hn + off
			cap.CFrame = S.face(h, d) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, #TOOLS do
				local ph = st.phi[i] + st.spin
				if i == 1 then
					ph = ph + math.sin(t * 30) * 0.12 * st.wig
				end
				local v = UP * math.cos(ph) + toward * math.sin(ph)
				local mid = h + v * 2.2 + d * ((i - 3) * 0.12)
				arm[i].CFrame = CFrame.lookAt(mid, mid + v, d)
				local tip = h + v * 4.8 + d * ((i - 3) * 0.12)
				head[i].CFrame = CFrame.lookAt(tip, tip + v, d)
			end
			return true
		end, L)
		local function open(i, to, time)
			local from = st.phi[i]
			S.anim(time or 0.4, function(a)
				st.phi[i] = from + (to - from) * S.ease.back(a)
			end)
		end
		-- si pianta accanto al nemico
		S.warn(P, 4, 0.85, c)
		S.anim(0.3, function(a)
			st.y = 12 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = Bp, r = 3 })
			S.say(Hn + UP * 2, "C'E' L'ATTREZZO GIUSTO!", c, 0.7)
		end)
		local steps = {
			{ 0.35, 1, "PETTINATINA!", function(t)
				S.status(t, "confuse", 1.2, 1, u)
			end, 3, 2 },
			{ 1.05, 2, "FRESCHINO!", nil, 3, 8 },
			{ 1.7, 3, "PEREPE'!", function(t)
				S.status(t, "stun", 0.7, 1, u)
			end, 3, 2 },
		}
		for n = 1, #steps do
			local s = steps[n]
			G.after(s[1], function()
				if not (u.alive and body.Parent) then
					return
				end
				if n > 1 then
					open(n - 1, math.pi - 0.12, 0.25)
				end
				open(s[2], math.pi / 2 + 0.1, 0.4)
				if n > 1 then
					S.warn(P, 4, 0.5, c)
				end
				G.after(0.5, function()
					if not (u.alive and body.Parent) then
						return
					end
					S.show("label", P + UP * 6, { tx = s[3], c = TOOLS[s[2]][3], size = 0.9 })
					if s[2] == 1 then
						st.wig = 1
					elseif s[2] == 2 then
						S.show("smoke", P + UP * 2, { c = FAN, n = 5 })
						open(2, math.pi / 2 - 0.4, 0.15)
					else
						S.show("ring", P + UP * 3, { c = GOLD, r = 4 })
					end
					local _, list = S.hit(u, P, 4, s[5] * k, { knock = s[6], fx = item.fx, bag = bag })
					if s[4] then
						for j = 1, #(list or {}) do
							s[4](list[j].u)
						end
					end
				end, "multiattrezzo colpo")
			end, "multiattrezzo attrezzo")
		end
		-- tutto aperto a ruota
		G.after(2.5, function()
			if not (u.alive and body.Parent) then
				return
			end
			st.wig = 0
			S.say(Hn + UP * 3, "TUTTO APERTO!", c, 0.7)
			S.warn(P, 5.5, 0.6, c)
			for i = 1, #TOOLS do
				open(i, (i - 1) * math.pi / 2.5, 0.45)
			end
		end, "multiattrezzo ruota")
		G.after(3.1, function()
			if not (u.alive and body.Parent) then
				return
			end
			S.anim(0.5, function(a)
				st.spin = a * math.pi * 4
			end)
			S.fx("swing", { arc = 360, c = c, model = u.model, n = 1, reach = 3 })
			S.show("label", P + UP * 7, { tx = "ZAC-ZAC-ZAC!", c = c, size = 1.2 })
			S.hit(u, P, 5.5, 7 * k, { knock = 30, up = 14, fx = item.fx, bag = bag })
			S.fade(body, 0.6)
			S.fade(cap, 0.6)
			for i = 1, #TOOLS do
				S.fade(arm[i], 0.6)
				S.fade(head[i], 0.6)
			end
		end, "multiattrezzo finale")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.multiT or 0) then
				return
			end
			unfold(ps, item, w)
		end,
	}
end
