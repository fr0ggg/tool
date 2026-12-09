-- ROBOT A VAPORE (stella T, summon): l'automa d'ottone tutto valvole spruzza acqua come sempre. Ogni tanto pero'
-- fa la PROVA DI PRESSIONE: la caldaia sulla schiena si gonfia, l'ago del manometro sul petto sale e il tappo
-- d'ottone schizza via, "TAPPO!", e resta a girare in aria sopra il nemico come la campanella del luna park.
-- Attorno al nemico si mettono in fila tre anelli di vapore, uno sopra l'altro: "DEBOLE", "BRAVO",
-- "CAMPIONE!" (il cerchio e' l'avviso). Primo sbuffo da sotto i piedi: il nemico sale appena al primo anello,
-- "...DEBOLE.". Il robot tira la leva con tutte e due le mani: "SFIATO TOTALE!", e il secondo sbuffo lo spara
-- su attraverso tutti e tre gli anelli, "PUF! PUF! PUF!", fino al tappo: "DING!". "PRESSIONE DA CAMPIONE!".
-- Niente fuoco: e' solo vapore bianco e innocuo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 160, 70)
	local COPPER = Color3.fromRGB(190, 110, 70)
	local DIAL = Color3.fromRGB(245, 240, 225)
	local STEAM = Color3.fromRGB(245, 248, 255)
	local RED = Color3.fromRGB(200, 50, 50)
	local LEVELS = { "DEBOLE", "BRAVO", "CAMPIONE!" }
	local NB = 6

	local function test(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		-- niente fuoco: il vapore di questa mossa e' solo sbuffi innocui
		local fx = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "fire" then
				fx[key] = v
			end
		end
		local cB = item.colors[1] or BRASS
		local cC = item.colors[2] or COPPER
		local c = G.fxColor(fx, STEAM)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local L = 3.8
		S.hold(me, 3.4)
		local h = S.height(me.model)
		local boiler = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cC, mat = "Metal", life = L })
		local cork = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 0.9, 0.9), color = cB, mat = "Metal", life = L })
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = DIAL, life = L })
		local needle = S.part({ size = Vector3.new(0.08, 0.45, 0.06), color = RED, neon = true, life = L })
		local puffs = {}
		for i = 1, 3 * NB do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = STEAM, transp = 1, life = L })
		end
		-- size = gonfiore della caldaia, gauge = ago (0..1), corkUp = tappo in aria, rings[i] = anello visibile (0..1)
		local st = { size = 1.6, gauge = 0, corkUp = false, rings = { 0, 0, 0 } }
		S.loop(function(dt, tt)
			if not (boiler.Parent and me.model) then
				return false
			end
			local face = S.face(S.cf(me.model).Position, d)
			dial.CFrame = face * CFrame.new(0, h * 0.15, -0.9) * CFrame.Angles(0, math.pi / 2, 0)
			needle.CFrame = face * CFrame.new(0, h * 0.15, -1) * CFrame.Angles(0, 0, 1.2 - st.gauge * 2.4) * CFrame.new(0, 0.2, 0)
			local s = st.size + math.sin(tt * 30) * 0.06 * st.gauge
			boiler.Size = Vector3.new(s, s, s)
			boiler.CFrame = face * CFrame.new(0, h * 0.2, 0.6 + s / 2)
			if st.corkUp then
				cork.CFrame = CFrame.new(P + UP * (11.5 + math.sin(tt * 3) * 0.3)) * CFrame.Angles(0, tt * 4, math.pi / 2)
			elseif not st.corkFly then
				cork.CFrame = boiler.CFrame * CFrame.new(0, s / 2 + 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			for r = 1, 3 do
				local vis = st.rings[r]
				for j = 1, NB do
					local a = tt * (1 + r * 0.3) + j * math.pi * 2 / NB
					local p = puffs[(r - 1) * NB + j]
					p.Transparency = 1 - vis * 0.75
					p.CFrame = CFrame.new(P + UP * (r * 3) + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.8 * (0.5 + vis * 0.5))
				end
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(me.model, "PROVA DI PRESSIONE!", cB, 0.7)
		S.anim(0.7, function(a)
			st.size = 1.6 + 1.4 * a
			st.gauge = a
		end)
		local function popRing(r)
			S.anim(0.15, function(a)
				st.rings[r] = 1 - a
			end)
			S.show("label", P + UP * (r * 3 + 1), { tx = "PUF!", c = STEAM, size = 0.7 })
		end
		S.seq({
			{ 0.75, function()
				st.corkFly = true
				S.show("label", boiler.Position + UP * 2, { tx = "TAPPO!", c = cB, size = 1 })
				S.fly(cork, cork.Position, P + UP * 11.5, 0.35, 3, function()
					st.corkUp = true
				end)
				S.warn(P, 3.2, 1.05, c)
				for r = 1, 3 do
					G.after(0.1 * r, function()
						S.anim(0.25, function(a)
							st.rings[r] = a
						end)
						S.say(P + UP * (r * 3) + d * -3, LEVELS[r], (r == 3) and cB or STEAM, 0.6)
					end, "robot_a_vapore anello")
				end
			end },
			{ 1.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.size = 2.4
				st.gauge = 0.4
				S.show("smoke", P, { c = STEAM, n = 4, r = 2 })
				S.hit(me, P, 3.2, 3 * k, { knock = 0, up = 12, fx = fx, bag = rec })
				popRing(1)
				S.say(me.model, "...DEBOLE.", cB, 0.6)
			end },
			{ 2.0, function()
				S.warn(P, 3.2, 0.75, c)
				S.pose(me.model, "ArmL", CFrame.Angles(math.rad(-120), 0, 0), 0.25)
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.25)
				S.anim(0.6, function(a)
					st.gauge = 0.4 + 0.6 * a
					st.size = 2.4 + 0.8 * a
				end)
			end },
			{ 2.45, function()
				S.say(me.model, "SFIATO TOTALE!", cB, 0.5)
			end },
			{ 2.75, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.pose(me.model, "ArmL", CFrame.Angles(math.rad(20), 0, 0), 0.1)
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(20), 0, 0), 0.1)
				S.anim(0.25, function(a)
					st.size = 3.2 - 1.6 * a
					st.gauge = 1 - a
				end)
				S.fx("geyser", { c = STEAM, pos = P, r = 3 })
				S.hit(me, P, 3.2, 8 * k, { knock = 4, up = 36, fx = fx, bag = rec })
				for r = 2, 3 do
					G.after(0.08 * (r - 1), function()
						popRing(r)
					end, "robot_a_vapore puf")
				end
			end },
			{ 3.05, function()
				S.show("label", P + UP * 13, { tx = "DING!", c = cB, size = 1.3 })
				S.show("sparkle", P + UP * 11.5, { c = cB, c2 = STEAM, n = 10, r = 2 })
				if me.model then
					S.say(me.model, "PRESSIONE DA CAMPIONE!", cB, 0.6)
					S.pose(me.model, "ArmL", CFrame.new(), 0.3)
					S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				end
			end },
			{ 3.45, function()
				S.fade(cork, 0.25)
				S.fade(boiler, 0.25)
				S.fade(dial, 0.25)
				S.fade(needle, 0.25)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 24,
				pause = 3.2,
				fn = function(me, t)
					return test(me, t, rec)
				end,
			}
		end,
	}
end
