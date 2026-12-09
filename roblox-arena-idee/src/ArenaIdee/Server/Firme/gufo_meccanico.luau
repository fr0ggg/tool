-- GUFO MECCANICO (stella N, summon): vola e lancia dardi come sempre. Ogni tanto pero' si posa e si da' la
-- CARICA da solo: la chiavetta sulla schiena gira, "CRIC... CRIC... CRIC...", gli ingranaggi ai lati
-- frullano e dagli occhi partono due raggi che inchiodano il nemico (col cerchio d'avviso). "SPROING!":
-- la molla scatta e lui parte come un dardo d'ottone, trafiggendo chi trova. Poi la carica finisce:
-- "tic... tac... tic...", cade a terra, un ingranaggio salta via: "...RICARICAMI?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 160, 70)
	local EYE = Color3.fromRGB(255, 220, 80)

	local function wind(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BRASS
		local cG = item.colors[2] or Color3.fromRGB(240, 200, 60)
		local c = G.fxColor(item.fx, EYE)
		S.hold(me, 3.1)
		local h0 = me.hover or 0
		local h = S.height(model)
		local rad = math.clamp(me.radius or 1.2, 0.8, 3)
		local L = 3
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.25, 0.25), color = cB, mat = "Metal", life = L })
		local key = S.part({ size = Vector3.new(0.2, 1.4, 0.7), color = cB, mat = "Metal", life = L })
		local gears, beams = {}, {}
		for i = 1, 2 do
			gears[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = cG, mat = "Metal", life = L })
			beams[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, transp = 1, life = L })
		end
		local st = { key = 0, rate = 7, lift = 0, aim = nil, gear = true }
		S.loop(function(dt, tt)
			if not (shaft.Parent and me.alive and model.Parent) then
				return false
			end
			st.key = st.key + dt * st.rate
			me.hover = h0 * st.lift
			local f = me.facing or Vector3.new(0, 0, -1)
			local base = S.face(me.pos + UP * me.hover, f)
			shaft.CFrame = base * CFrame.new(0, h * 0.55, rad + 0.4) * CFrame.Angles(0, math.pi / 2, 0)
			key.CFrame = base * CFrame.new(0, h * 0.55, rad + 0.95) * CFrame.Angles(0, 0, st.key)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				if st.gear or i == 1 then
					gears[i].CFrame = base * CFrame.new(s * (rad + 0.15), h * 0.45, 0) * CFrame.Angles(st.key * 2 * s, 0, 0)
				end
				local eye = (base * CFrame.new(s * 0.35, h * 0.8, -rad * 0.8)).Position
				if st.aim then
					beams[i].Transparency = 0.2
					beams[i].Size = Vector3.new(0.12, 0.12, (st.aim - eye).Magnitude)
					beams[i].CFrame = CFrame.lookAt((eye + st.aim) / 2, st.aim)
				else
					beams[i].Transparency = 1
				end
			end
			return true
		end, L)
		-- si posa e si carica
		S.anim(0.3, function(a)
			st.lift = 1 - a
		end)
		S.say(model, "CRIC... CRIC... CRIC...", cB, 0.9)
		S.show("meter", me.pos + UP * (h + 3), { tx = "CARICA", c = cG, dur = 1 })
		local P, A, E
		G.after(0.4, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			P = S.ground(G.pos(t))
			local d = G.flatDir(me.pos, P)
			if d.Magnitude < 0.01 then
				d = me.facing or Vector3.new(0, 0, -1)
			end
			me.facing = d
			A = me.pos
			E = P + d * 5
			st.aim = P + UP * 1.5
			st.rate = 20
			S.warn(P, 3, 0.8, c)
		end, "gufo mira")
		G.after(1.2, function()
			if not (A and me.alive and S.alive(rec)) then
				return
			end
			st.aim = nil
			st.rate = 45
			S.show("label", me.pos + UP * (h + 2), { tx = "SPROING!", c = cG, size = 1.2 })
			local seen, last = {}, A + UP * (h * 0.5)
			S.anim(0.25, function(a)
				if not me.alive then
					return
				end
				me.pos = A:Lerp(E, a)
				local p = me.pos + UP * (h * 0.5)
				local hits = S.sweep(me, last, p, 2.4, 12 * k, { knock = 14, up = 6, fx = item.fx, bag = rec }, seen)
				for i = 1, #hits do
					S.show("label", G.pos(hits[i]) + UP * 4, { tx = "TOC!", c = cB, size = 1 })
					S.show("sparkle", G.pos(hits[i]) + UP * 2, { c = cG, n = 8 })
				end
				last = p
			end, function()
				st.rate = 4
				if model.Parent then
					S.say(model, "tic... tac... tic...", cB, 0.8)
				end
			end)
		end, "gufo dardo")
		G.after(2.1, function()
			if not (me.alive and gears[2].Parent) then
				return
			end
			st.gear = false
			st.rate = 0
			local from = gears[2].Position
			S.fly(gears[2], from, S.ground(from + Vector3.new(3, 0, 2)) + UP * 0.5, 0.5, 3, function()
				S.fade(gears[2], 0.3)
			end, 2)
			S.show("label", from + UP * 2, { tx = "SDENG!", c = cG, size = 0.8 })
			S.say(model, "...RICARICAMI?", cB, 0.7)
		end, "gufo ingranaggio")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 3.1,
				fn = function(me, t)
					return wind(me, t, rec)
				end,
			}
		end,
	}
end
