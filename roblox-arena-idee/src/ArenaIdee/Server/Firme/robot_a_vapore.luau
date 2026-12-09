-- ROBOT A VAPORE (stella T, summon): l'automa d'ottone tutto valvole spruzza acqua come sempre. Ogni tanto pero'
-- fa il PIENO DI VAPORE: la caldaia tonda che porta sulla schiena si gonfia come un palloncino, l'ago del
-- manometro sul petto sale ("PRESSIONE... PRESSIONE...") e lui prova a tappare la valvola con la mano.
-- Troppo tardi: "TAPPO!", la caldaia si stacca e parte come un palloncino che si sgonfia, a zig-zag tra
-- sbuffi bianchi e innocui, e piomba due volte sul nemico, "BONK!" e "BOINK!" (il cerchio e' l'avviso).
-- Poi cade a terra floscia, "FIUUU...", e il robot se ne avvita una nuova: "CALDAIA DI RICAMBIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 160, 70)
	local COPPER = Color3.fromRGB(190, 110, 70)
	local DIAL = Color3.fromRGB(245, 240, 225)
	local STEAM = Color3.fromRGB(245, 248, 255)
	local RED = Color3.fromRGB(200, 50, 50)

	local function puff(me, t, rec)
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
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		S.hold(me, 3.4)
		local h = S.height(me.model)
		local boiler = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cC, mat = "Metal", life = L })
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = DIAL, life = L })
		local needle = S.part({ size = Vector3.new(0.08, 0.45, 0.06), color = RED, neon = true, life = L })
		-- on = caldaia attaccata alla schiena, size = gonfiore, gauge = ago (0..1), fly = posizione in volo
		local st = { on = true, size = 1.6, gauge = 0 }
		S.loop(function(dt, tt)
			if not (boiler.Parent and me.model) then
				return false
			end
			local cf = S.cf(me.model)
			local face = S.face(cf.Position, d)
			dial.CFrame = face * CFrame.new(0, h * 0.15, -0.9) * CFrame.Angles(0, math.pi / 2, 0)
			needle.CFrame = face * CFrame.new(0, h * 0.15, -1) * CFrame.Angles(0, 0, 1.2 - st.gauge * 2.4) * CFrame.new(0, 0.2, 0)
			if st.on then
				local wob = math.sin(tt * 30) * 0.06 * st.gauge
				local s = st.size + wob
				boiler.Size = Vector3.new(s, s, s)
				boiler.CFrame = face * CFrame.new(0, h * 0.2, 0.6 + s / 2)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(me.model, "PRESSIONE... PRESSIONE...", cB, 0.9)
		S.anim(1, function(a)
			st.size = 1.6 + 2 * a
			st.gauge = a
		end)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-150), 0, math.rad(-30)), 0.3)
		S.warn(P, 3.5, 1.8, c)
		local pts = {
			P + side * 4 + UP * 5,
			P + UP * 1.8,
			P - side * 4 + d * 2 + UP * 5,
			P + UP * 1.8,
			S.ground(P + d * 4) + UP * 0.4,
		}
		local function leg(i, t0, dur, after)
			S.seq({
				{ t0, function()
					if not boiler.Parent then
						return
					end
					local from = boiler.Position
					local to = pts[i]
					S.show("smoke", from, { c = STEAM, n = 3, r = 1.2 })
					S.anim(dur, function(a)
						local zig = math.sin(a * math.pi * 4) * 0.8
						boiler.CFrame = CFrame.new(from:Lerp(to, a) + side * zig) * CFrame.Angles(a * 6, a * 9, 0)
					end, after)
				end },
			})
		end
		S.seq({
			{ 1.05, function()
				st.on = false
				S.show("label", boiler.Position + UP * 2, { tx = "TAPPO!", c = cB, size = 1 })
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				S.anim(0.3, function(a)
					st.gauge = 1 - a
				end)
			end },
		})
		local function bonk(tx)
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", P + UP * 5, { tx = tx, c = cC, size = 1.2 })
			S.show("smoke", P + UP * 2, { c = STEAM, n = 5, r = 2.5 })
			S.hit(me, P, 3.5, 6 * k, { knock = 18, up = 10, fx = fx, bag = rec })
		end
		leg(1, 1.05, 0.4)
		leg(2, 1.45, 0.3, function()
			bonk("BONK!")
		end)
		leg(3, 1.75, 0.4)
		S.seq({
			{ 1.8, function()
				S.warn(P, 3.5, 0.7, c)
			end },
		})
		leg(4, 2.15, 0.35, function()
			bonk("BOINK!")
		end)
		leg(5, 2.5, 0.35, function()
			S.say(boiler, "FIUUU...", STEAM, 0.6)
			S.anim(0.3, function(a)
				local s = st.size * (1 - 0.6 * a)
				boiler.Size = Vector3.new(s, s * (1 - 0.7 * a), s)
			end)
		end)
		S.seq({
			{ 3.1, function()
				if not me.model then
					return
				end
				S.say(me.model, "CALDAIA DI RICAMBIO!", cB, 0.7)
				S.fade(boiler, 0.2)
				local spare = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cC, mat = "Metal", life = 0.7 })
				local cf = S.face(S.cf(me.model).Position, d)
				S.anim(0.4, function(a)
					local s = 0.4 + 1.2 * a
					spare.Size = Vector3.new(s, s, s)
					spare.CFrame = cf * CFrame.new(0, h * 0.2, 0.6 + s / 2) * CFrame.Angles(0, a * 12, 0)
				end, function()
					S.fade(spare, 0.2)
				end)
			end },
			{ 3.5, function()
				S.fade(dial, 0.2)
				S.fade(needle, 0.2)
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
					return puff(me, t, rec)
				end,
			}
		end,
	}
end
