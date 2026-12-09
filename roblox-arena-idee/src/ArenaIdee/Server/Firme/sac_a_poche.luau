-- SAC A POCHE (stella S, shoot): i riccioli di panna troppo carini per combattere restano. Al primo tiro e poi
-- ogni quattro, sopra il nemico compare una tasca da pasticcere gigante, piena da scoppiare: "TROPPO PIENA!".
-- Si strizza da sola un po' troppo forte e "PFFFRRT!": parte a razzo come un palloncino che si sgonfia, gli
-- gira attorno a giri matti lasciando una scia di panna rosa e lo urta due volte (il cerchio e' l'avviso).
-- Poi sale in alto, "OH NO...", e si tuffa a picco su di lui: "SPLOFF!", tutto impannato e tra i cuoricini.
-- La tasca vuota plana giu' afflosciata: "...VUOTA.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local PINK = Color3.fromRGB(255, 160, 200)
	local STEEL = Color3.fromRGB(190, 195, 205)

	local function squirt(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.tascaT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or WHITE
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(S.ground(G.pos(u)), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		local body = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 3.4), color = cB, mat = "Fabric", life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.8), color = cB, mat = "Fabric", life = L })
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.6, 0.6), color = STEEL, mat = "Metal", life = L })
		-- pos = centro, vel = direzione di volo (punta in avanti), fat = quanto e' gonfia, flop = afflosciata
		local st = { pos = P - d * 3 + UP * 5, vel = d, fat = 1, flop = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local v = st.vel.Magnitude > 0.01 and st.vel.Unit or d
			local F = CFrame.lookAt(st.pos, st.pos + v) * CFrame.Angles(0, 0, t * 6 * (1 - st.flop))
			local f = st.fat
			body.Size = Vector3.new(2.2 * f, 2.2 * f * (1 - 0.7 * st.flop), 3.4)
			body.CFrame = F
			-- la punta e il beccuccio stanno dietro: la panna esce da li' e spinge in avanti
			tip.CFrame = F * CFrame.new(0, 0, 2)
			nozzle.CFrame = F * CFrame.new(0, 0, 3) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.say(body, "TROPPO PIENA!", cP, 0.6)
		S.anim(0.5, function(a)
			st.fat = 1 + 0.4 * a + math.sin(a * 30) * 0.05
		end)
		S.warn(P, 4.5, 0.9, c)
		local blobs = 0
		local function blob()
			if blobs >= 12 then
				return
			end
			blobs = blobs + 1
			S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cP, pos = nozzle.Position, life = 1.3 })
		end
		local function hit(at, dmg, tx, opts, charm)
			G.after(at, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = tx, c = cP, size = 1 })
				local _, list = S.hit(u, P, 4.5, dmg, opts)
				for i = 1, #(list or {}) do
					S.status(list[i].u, "charm", charm, 1, u)
				end
			end, "sac a poche colpo")
		end
		S.seq({
			{ 0.5, function()
				S.show("label", st.pos + UP * 2, { tx = "PFFFRRT!", c = cB, size = 1 })
				st.fat = 1.3
				local last = st.pos
				local acc = 0
				local start = st.pos
				S.anim(1.3, function(a, dt)
					local ang = a * 4 * math.pi
					local r = 3.4 + math.sin(a * 17) * 0.6
					local q = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * (2.6 + math.sin(a * 23) * 0.8)
					if a < 0.12 then
						q = start:Lerp(q, a / 0.12)
					end
					st.vel = q - last
					st.pos = q
					last = q
					st.fat = 1.3 - 0.5 * a
					acc = acc + (dt or 0)
					if acc > 0.11 then
						acc = 0
						blob()
					end
				end)
			end },
			{ 1.75, function()
				S.warn(P, 4.5, 0.75, c)
				S.say(P + UP * 7, "OH NO...", cB, 0.6)
				local p0 = st.pos
				S.anim(0.3, function(a)
					local q = p0:Lerp(P + UP * 10, S.ease.out(a))
					st.vel = UP + d * 0.15 + (q - p0) * 0.1
					st.pos = q
				end)
			end },
			{ 2.1, function()
				local p0 = st.pos
				S.anim(0.3, function(a)
					st.vel = -UP + d * 0.15
					st.pos = p0:Lerp(P + UP * 1.2, a * a)
				end)
			end },
			{ 2.65, function()
				S.fx("pop", { c = cP, pos = P + UP, r = 5 })
				S.show("sparkle", P + UP * 2, { c = cP, n = 10 })
				S.anim(0.3, function(a)
					st.flop = a
					st.fat = 0.8
					st.vel = d
					st.pos = P + d * 2 + UP * (1.2 - 0.6 * a)
				end)
				S.say(P + UP * 3, "...VUOTA.", cB, 0.5)
			end },
			{ 2.95, function()
				S.fade(body, 0.25)
				S.fade(tip, 0.25)
				S.fade(nozzle, 0.25)
			end },
		})
		hit(0.95, 3 * k, "PAF!", { knock = 8, fx = item.fx, bag = bag }, 0.5)
		hit(1.55, 3 * k, "PAF!", { knock = 8, fx = item.fx, bag = bag }, 0.5)
		hit(2.4, 9 * k, "SPLOFF!", { knock = 14, up = 18, slow = 1.5, fx = item.fx, bag = bag }, 1.2)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tascaT or 0) then
				return
			end
			squirt(ps, item, w)
		end,
	}
end
