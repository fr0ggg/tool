-- VALVOLA DI SFOGO (stella T, strike): il geyser di vapore che spara in aria resta. In piu' attorno al nemico
-- spuntano quattro sfiatatoi di rame e accanto un tubo col volantino e il MANOMETRO, che suda. Il volantino
-- gira da solo e gli sfiatatoi fanno "PSST!" uno dopo l'altro in giro tondo (il cerchio e' l'avviso), mentre
-- la lancetta trema verso il rosso: "TROPPA PRESSIONE!". "PLINK!": il vetro salta, la lancetta vola via
-- girando come un'elica e tutti gli sfiati soffiano insieme un cuscino di vapore tiepido che lo fa
-- galleggiare in aria: "SI GALLEGGIA!". La lancetta ricade al suo posto: "...TUTTO A POSTO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COPPER = Color3.fromRGB(190, 110, 60)
	local RUST = Color3.fromRGB(140, 75, 45)
	local DIAL = Color3.fromRGB(245, 245, 235)
	local RED = Color3.fromRGB(220, 40, 40)
	local STEAM = Color3.fromRGB(250, 250, 255)
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or COPPER
		local cR = item.colors[2] or RUST
		local c = G.fxColor(item.fx, STEAM)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4.1
		local vents, cush = {}, {}
		for i = 1, 4 do
			vents[i] = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.1, 1.1), color = cC, mat = "Metal", life = L })
		end
		for i = 1, 3 do
			cush[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = STEAM, transp = 1, life = L })
		end
		local C = S.ground(P - side * 5.5)
		local col = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.2, 1.2), color = cR, mat = "Metal", life = L })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = RED, mat = "Metal", life = L })
		local spoke = S.part({ size = Vector3.new(0.35, 2.4, 0.35), color = RED, mat = "Metal", life = L })
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = DIAL, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3.4, 3.4), color = cC, mat = "Metal", life = L })
		local needle = S.part({ size = Vector3.new(0.2, 1.3, 0.12), color = RED, life = L })
		-- rise = tutto fuori da terra, ang = lancetta (radianti), wr = volantino, shake = tremolio, cl = cuscino
		local st = { rise = 0, ang = -2, wr = 0, shake = 0, cl = 0, free = false }
		local G0 = C + UP * 5.8
		S.loop(function(dt, t)
			if not col.Parent then
				return false
			end
			local y = -7 * (1 - st.rise)
			for i = 1, 4 do
				local a = i * math.pi / 2 + math.pi / 4
				local o = side * math.cos(a) + d * math.sin(a)
				vents[i].CFrame = CFrame.new(P + o * 3.4 + UP * (0.8 + y * 0.3)) * V
			end
			col.CFrame = CFrame.new(C + UP * (3.5 + y)) * V
			local wob = math.sin(t * 40) * 0.15 * st.shake
			local W = C + UP * (3 + y) - d * 0.9
			wheel.CFrame = CFrame.lookAt(W, W - d) * CFrame.Angles(0, math.pi / 2, 0)
			spoke.CFrame = CFrame.lookAt(W - d * 0.1, W - d * 1.1) * CFrame.Angles(0, 0, st.wr)
			local Gc = G0 + UP * y + side * wob
			face.CFrame = CFrame.lookAt(Gc, Gc - d) * CFrame.Angles(0, math.pi / 2, 0)
			rim.CFrame = CFrame.lookAt(Gc + d * 0.05, Gc - d) * CFrame.Angles(0, math.pi / 2, 0)
			if not st.free then
				needle.CFrame = CFrame.lookAt(Gc - d * 0.2, Gc - d * 1.2) * CFrame.Angles(0, 0, st.ang + wob) * CFrame.new(0, 0.55, 0)
			end
			for i = 1, 3 do
				local sz = 0.5 + 4.5 * st.cl
				cush[i].Transparency = (st.cl > 0.02) and 0.25 or 1
				cush[i].Size = Vector3.new(sz * 1.2, sz * 0.7, sz * 1.2)
				cush[i].CFrame = CFrame.new(P + UP * (1 + st.cl * 2) + side * (i - 2) * sz * 0.6 + UP * math.sin(t * 6 + i) * 0.2)
			end
			return S.alive(rec)
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(G0 + UP * 2.5, "PRESSIONE?", cC, 0.7)
		S.warn(P, 3.6, 1.85, c)
		for i = 1, 4 do
			local t0 = 0.55 + i * 0.3
			G.after(t0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local a = i * math.pi / 2 + math.pi / 4
				local vp = P + (side * math.cos(a) + d * math.sin(a)) * 3.4 + UP * 1.5
				S.show("smoke", vp, { c = STEAM, n = 4 })
				S.show("label", vp + UP * 3, { tx = "PSST!", c = STEAM, size = 0.7 })
				S.hit(u, P, 3.6, 2.5 * k, { knock = 3, bag = rec })
				S.anim(0.25, function(b)
					st.ang = -2 + (i - 1 + b) * 0.85
					st.wr = st.wr + 0.15
				end)
			end, "valvola sfiato")
		end
		S.seq({
			{ 1.95, function()
				st.shake = 1
				S.say(G0 + UP * 2.5, "TROPPA PRESSIONE!", RED, 0.7)
				S.warn(P, 4, 0.7, c)
			end },
			{ 2.65, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.shake = 0
				st.free = true
				S.show("label", G0 + UP * 2, { tx = "PLINK!", c = DIAL, size = 0.9 })
				local np = needle.Position
				S.fly(needle, np, np + UP * 10 + side * 2, 0.6, 2, nil, 6)
				S.anim(0.3, function(a)
					st.cl = S.ease.out(a)
				end)
				S.show("ring", P + UP * 1, { c = STEAM, r = 5 })
				S.show("label", P + UP * 7, { tx = "SFOGO!", c = cC, size = 1.3 })
				S.hit(u, P, 4, 7 * k, { knock = 0, up = 38, fx = item.fx, bag = rec })
			end },
			{ 3.0, function()
				S.say(P + UP * 9, "SI GALLEGGIA!", STEAM, 0.6)
				S.hit(u, P, 4, 0, { knock = 0, up = 10, bag = rec })
			end },
			{ 3.3, function()
				S.hit(u, P, 4, 0, { knock = 0, up = 8, bag = rec })
				local np = needle.Position
				S.fly(needle, np, G0 - d * 0.3, 0.4, 0, function()
					st.free = false
					st.ang = -2
				end)
			end },
			{ 3.6, function()
				S.say(G0 + UP * 2.5, "...TUTTO A POSTO", cC, 0.5)
				for _, p in ipairs({ col, wheel, spoke, face, rim, needle, cush[1], cush[2], cush[3] }) do
					S.fade(p, 0.35)
				end
				for i = 1, 4 do
					S.fade(vents[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "valvola_vapore")
		end,
	}
end
