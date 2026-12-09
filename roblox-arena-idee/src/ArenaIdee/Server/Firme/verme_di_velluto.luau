-- VERME DI VELLUTO (stella T, shoot): i due getti di colla restano. Al primo colpo e poi ogni quattro accanto a
-- te sbuca un VERME DI VELLUTO grande e morbido, tutto palline vellutate, con le zampette a bottoncino e due
-- antenne. Fa la ola con tutte le zampette, "ZAMPETTE PRONTE!", alza la testa e spruzza la colla a ZIG-ZAG:
-- un filo che va avanti e indietro sopra il nemico e tesse una RETE nell'aria (il cerchio e' l'avviso). La rete
-- gli cade addosso, "IMPIGLIATO!", poi si tende sotto di lui come un'amaca e lo rilancia in alto: "BOING!".
-- Il verme fa un inchino tutto vellutato e se ne va: "MORBIDO, EH?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VELVET = Color3.fromRGB(120, 35, 55)
	local DARK = Color3.fromRGB(70, 40, 30)
	local GLUE = Color3.fromRGB(235, 240, 225)
	local BLACK = Color3.fromRGB(20, 20, 20)
	local NS = 6

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.vellutoT = G.now() + 3.8
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VELVET
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, GLUE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u) + side * 3.5)
		local L = 3.8
		local body, legs = {}, {}
		for i = 1, NS do
			body[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = (i % 2 == 0) and cD or cV, mat = "Fabric", life = L })
			legs[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cD, mat = "Fabric", life = L })
		end
		local eyes, ant = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = BLACK, life = L })
			ant[i] = S.part({ size = Vector3.new(0.15, 0.15, 1.2), color = cD, mat = "Fabric", life = L })
		end
		-- raise = testa alzata, ola = onda delle zampette, bow = inchino, y = quanto e' sbucato da terra
		local st = { raise = 0, ola = 0, bow = 0, y = -1.5 }
		local head = B
		S.loop(function(dt, t)
			if not body[1].Parent then
				return false
			end
			for i = 1, NS do
				local s = (i - 1) / (NS - 1)
				local wig = math.sin(t * 5 + i) * 0.25
				local h = 0.8 + st.y + (s ^ 2) * (st.raise * 2.5 - st.bow * 1.2)
				local p = B - d * (NS - i) * 1.1 + side * wig + UP * h
				body[i].CFrame = CFrame.new(p)
				local lift = math.max(0, math.sin(t * 12 - i * 0.9)) * 0.5 * st.ola
				legs[i].CFrame = CFrame.new(p + side * 0.75 - UP * (0.55 - lift))
				if i == NS then
					head = p
				end
			end
			local f = CFrame.lookAt(head, head + d)
			for i = 1, 2 do
				local sx = (i == 1) and -0.35 or 0.35
				eyes[i].CFrame = f * CFrame.new(sx, 0.35, -0.6)
				ant[i].CFrame = f * CFrame.new(sx, 0.6, -0.9) * CFrame.Angles(0.5 + math.sin(t * 8 + i) * 0.2, sx * 0.8, 0)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -1.5 * (1 - a)
		end)
		local net = {}
		local function pt(j, h)
			local sgn = (j % 2 == 0) and 1 or -1
			return P + side * sgn * 3 + d * (-2.5 + j * 1) + UP * h
		end
		S.seq({
			{ 0.3, function()
				st.ola = 1
				S.say(head + UP * 2, "ZAMPETTE PRONTE!", cV, 0.7)
			end },
			{ 0.75, function()
				S.anim(0.2, function(a)
					st.raise = a
				end)
				S.warn(P, 3.5, 1.15, c)
			end },
		})
		for j = 1, 5 do
			G.after(0.85 + j * 0.1, function()
				if not u.alive then
					return
				end
				local a, b = pt(j - 1, 4), pt(j, 4)
				net[j] = S.part({ size = Vector3.new(0.18, 0.18, (b - a).Magnitude), color = GLUE, mat = "Glass", transp = 0.15, life = L - 0.9, cf = CFrame.lookAt((a + b) / 2, b) })
				S.fx("line", { c = GLUE, from = head, to = b, w = 0.15 })
				S.show("label", b + UP * 1.5, { tx = (j % 2 == 0) and "ZAG!" or "ZIG!", c = cV, size = 0.6 })
			end, "verme_di_velluto filo")
		end
		local function setNet(h, wob)
			for j = 1, 5 do
				if net[j] and net[j].Parent then
					local a, b = pt(j - 1, h), pt(j, h)
					net[j].CFrame = CFrame.lookAt((a + b) / 2 + UP * wob, b + UP * wob)
				end
			end
		end
		S.seq({
			{ 1.9, function()
				st.raise = 0
				S.anim(0.12, function(a)
					setNet(4 - 3.2 * a, 0)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "IMPIGLIATO!", c = GLUE, size = 1 })
					local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.6, slow = 2, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1, 1, u)
					end
					S.warn(P, 3.5, 0.7, c)
				end)
			end },
			{ 2.35, function()
				S.anim(0.4, function(a)
					setNet(0.8 - 0.6 * a, 0)
				end)
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					setNet(0.2 + 5 * S.ease.out(a), 0)
				end, function()
					for j = 1, 5 do
						if net[j] then
							S.fade(net[j], 0.25)
						end
					end
				end)
				S.show("label", P + UP * 7, { tx = "BOING!", c = cV, size = 1.3 })
				S.hit(u, P, 3.5, 6 * k, { knock = 6, up = 28, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				st.ola = 0
				S.anim(0.3, function(a)
					st.bow = math.sin(a * math.pi)
				end)
				S.say(head + UP * 2, "MORBIDO, EH?", cV, 0.7)
			end },
			{ 3.45, function()
				for i = 1, NS do
					S.fade(body[i], 0.25)
					S.fade(legs[i], 0.25)
				end
				for i = 1, 2 do
					S.fade(eyes[i], 0.25)
					S.fade(ant[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.vellutoT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
