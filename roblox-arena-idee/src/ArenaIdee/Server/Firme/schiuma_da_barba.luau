-- SCHIUMA DA BARBA (stella N, shoot): gli spruzzi di schiuma che accecano restano. Al primo colpo e poi ogni
-- quattro la bomboletta fa "FSSSS!" e accanto al nemico la schiuma si gonfia in una PECORELLA soffice, tutta
-- palline bianche, con le zampette e il nasino rosa. "BEEE!" raspa con lo zoccolo, prende la rincorsa (i
-- cerchi sono l'avviso) e gli da' una testata morbida, "BOING!". Poi si scrolla tutta e scoppia in fiocchi
-- di schiuma: "PUFF!", e chi c'e' vicino non vede piu' niente per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 180)
	local DARK = Color3.fromRGB(40, 40, 50)
	-- pezzi della pecorella: { offset, misura, forma, colore (nil = schiuma) }
	local BODY = {
		{ Vector3.new(0, 2.4, 0), 2.6, "Ball" },
		{ Vector3.new(0.9, 2.7, 0.8), 1.8, "Ball" },
		{ Vector3.new(-0.9, 2.7, 0.8), 1.8, "Ball" },
		{ Vector3.new(0.8, 2.6, -0.9), 1.8, "Ball" },
		{ Vector3.new(-0.8, 2.6, -0.9), 1.8, "Ball" },
		{ Vector3.new(0, 3.2, 0), 1.9, "Ball" },
		{ Vector3.new(0, 3, -2), 1.5, "Ball" },
		{ Vector3.new(0, 2.8, -2.75), 0.5, "Ball", PINK },
		{ Vector3.new(0.4, 3.3, -2.6), 0.3, "Ball", DARK },
		{ Vector3.new(-0.4, 3.3, -2.6), 0.3, "Ball", DARK },
	}
	local LEGS = { Vector3.new(0.7, 0.75, 0.8), Vector3.new(-0.7, 0.75, 0.8), Vector3.new(0.7, 0.75, -0.8), Vector3.new(-0.7, 0.75, -0.8) }

	local function sheep(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cF = Color3.fromRGB(250, 250, 255)
		local cB = item.colors[2] or Color3.fromRGB(60, 110, 220)
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + side * 8)
		local run = G.flatDir(B, P)
		local L = 3.2
		local parts, legs = {}, {}
		for i = 1, #BODY do
			local b = BODY[i]
			parts[i] = S.part({ shape = b[3], size = Vector3.new(b[2], b[2], b[2]) * 0.05, color = b[4] or cF, life = L })
		end
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.4, 1.5, 0.4), color = DARK, life = L })
		end
		local st = { pos = B, s = 0.05, leg = 0, wig = 0, hop = 0 }
		S.loop(function(dt, t)
			if not parts[1].Parent then
				return false
			end
			local base = CFrame.lookAt(st.pos, st.pos + run) * CFrame.new(0, st.hop, 0) * CFrame.Angles(0, 0, math.sin(t * 45) * 0.25 * st.wig)
			for i = 1, #BODY do
				local b = BODY[i]
				parts[i].Size = Vector3.new(b[2], b[2], b[2]) * st.s
				parts[i].CFrame = base * CFrame.new(b[1] * st.s)
			end
			for i = 1, 4 do
				local sw = math.sin(t * 25 + i * 1.6) * 0.6 * st.leg
				legs[i].Size = Vector3.new(0.4, 1.5, 0.4) * st.s
				legs[i].CFrame = base * CFrame.new(LEGS[i] * st.s) * CFrame.Angles(sw, 0, 0)
			end
			return true
		end, L)
		-- la schiuma si gonfia in una pecorella
		S.say(u.model, "FSSSS!", cF, 0.6)
		S.show("smoke", B + UP * 2, { c = cF, n = 6, r = 2 })
		S.anim(0.4, function(a)
			st.s = 0.05 + 0.95 * S.ease.back(a)
		end)
		-- raspa lo zoccolo: avviso lungo la rincorsa
		G.after(0.4, function()
			S.say(parts[7], "BEEE!", PINK, 0.7)
			st.leg = 0.5
			S.warn(B:Lerp(P, 0.5), 2.6, 0.75, c)
			S.warn(P, 3.2, 0.75, c)
		end, "pecora bee")
		G.after(1.15, function()
			if not (u.alive and w.item == item) then
				return
			end
			st.leg = 1.5
			local seen = {}
			local last = st.pos
			local to = P + run * 2
			S.anim(0.35, function(a)
				st.pos = B:Lerp(to, a)
				st.hop = math.abs(math.sin(a * math.pi * 3)) * 0.8
				S.sweep(u, last + UP * 2, st.pos + UP * 2, 2.6, 7 * k, { knock = 26, up = 6, fx = item.fx, bag = w }, seen)
				last = st.pos
			end, function()
				st.leg = 0
				S.show("label", P + UP * 5, { tx = "BOING!", c = PINK, size = 1.1 })
			end)
		end, "pecora testata")
		-- si scrolla e scoppia in fiocchi di schiuma
		G.after(1.6, function()
			if not (u.alive and w.item == item) then
				return
			end
			st.wig = 1
			S.say(parts[6], "SCROLLA...", cF, 0.6)
			S.warn(st.pos, 4.5, 0.7, c)
		end, "pecora scrolla")
		G.after(2.3, function()
			if not (u.alive and w.item == item) then
				return
			end
			local C = st.pos
			S.show("label", C + UP * 5, { tx = "PUFF!", c = cF, size = 1.3 })
			S.show("props", C + UP * 2.5, { mode = "ball", c = cF, c2 = PINK, n = 16, size = 0.6 })
			S.show("flash", C, { c = cF, r = 7 })
			S.fx("poof", { c = cF, pos = C + UP * 2, r = 4.5 })
			S.hit(u, C, 4.5, 4 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = w })
			for i = 1, #parts do
				S.remove(parts[i])
			end
			for i = 1, 4 do
				S.remove(legs[i])
			end
		end, "pecora puff")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			sheep(ps, item, w)
		end,
	}
end
