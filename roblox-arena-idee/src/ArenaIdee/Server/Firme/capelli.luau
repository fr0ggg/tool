-- CAPELLI (stella R, melee): le frustate coi capelli lunghissimi restano. Al primo colpo e poi ogni quattro
-- la tua CODA DI CAVALLO prende il suo nome alla lettera: un codone gigante con l'elastico a fiocco salta
-- giu' e parte al galoppo come un cavallino, "IIIH!". Gira attorno al nemico, "CATAPUM! CATAPUM!",
-- spazzolandolo a ogni passaggio (l'anello acceso e' l'avviso), poi si impenna sopra di lui e gli molla una
-- codata dall'alto: "FRUSH!". Alla fine scuote la chioma tutta fiera: "CHE PIEGA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAIR = Color3.fromRGB(120, 70, 35)
	local BOW = Color3.fromRGB(255, 80, 150)
	local N = 6

	local function pony(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local s = math.clamp(item.size or 1, 0.8, 1.5)
		local hc = item.colors[1] or HAIR
		local c = G.fxColor(item.fx, BOW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local tie = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.9 * s, 1.9 * s), color = c, life = L })
		local bowL = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * s, color = c, life = L })
		local bowR = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * s, color = c, life = L })
		local tufts = {}
		for i = 1, N do
			local r = (1.9 - i * 0.2) * s
			tufts[i] = S.part({ shape = "Ball", size = Vector3.new(r, r, r), color = hc, life = L })
		end
		-- st.B = dove sta l'elastico, st.tv = verso dove va la coda, st.droop = quanto ricade
		local st = { B = G.pos(u) + UP * 3, tv = -d, droop = 1, wave = 1 }
		S.loop(function(dt, t)
			if not tie.Parent then
				return false
			end
			local tv = st.tv
			if tv.Magnitude < 0.05 then
				tv = -d
			end
			tv = tv.Unit
			local B = st.B
			tie.CFrame = CFrame.lookAt(B, B + tv) * CFrame.Angles(0, math.pi / 2, 0)
			local x = tv:Cross(UP)
			if x.Magnitude < 0.05 then
				x = side
			end
			x = x.Unit
			bowL.CFrame = CFrame.new(B + x * 0.9 * s + UP * 0.6)
			bowR.CFrame = CFrame.new(B - x * 0.9 * s + UP * 0.6)
			for i = 1, N do
				local sway = x * math.sin(t * 11 - i * 0.8) * 0.18 * i * st.wave
				tufts[i].CFrame = CFrame.new(B + tv * (i * 0.85 * s) - UP * (st.droop * 0.09 * i * i) + sway)
			end
			return true
		end, L)
		S.say(u.model, "IIIH!", c, 0.6)
		local R = 5
		local a0 = math.atan2(-d.Z, -d.X)
		local function ringPos(ang, hop)
			return P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R + UP * (2.5 + hop)
		end
		-- salta giu' dalla tua testa fino all'anello attorno al nemico
		local B0 = st.B
		S.anim(0.4, function(a)
			st.B = B0:Lerp(ringPos(a0, 0), a) + UP * (5 * 4 * a * (1 - a))
		end)
		S.warn(P, 5.5, 0.9, c)
		S.seq({
			{ 0.4, function()
				-- galoppo: un giro e un quarto attorno al nemico
				local prev = ringPos(a0, 0)
				S.anim(1.3, function(a)
					local ang = a0 + a * math.pi * 2.5
					local now = ringPos(ang, 1.2 * math.abs(math.sin(a * math.pi * 6)))
					local mv = Vector3.new(now.X - prev.X, 0, now.Z - prev.Z)
					if mv.Magnitude > 0.01 then
						st.tv = -mv.Unit + UP * 0.3
					end
					st.B = now
					prev = now
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CATAPUM!", c = hc, size = 0.9 })
				S.hit(u, P, 5.5, 3 * k, { knock = 5, fx = item.fx, bag = w })
				S.warn(P, 5.5, 0.55, c)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CATAPUM!", c = hc, size = 0.9 })
				S.hit(u, P, 5.5, 3 * k, { knock = 5, fx = item.fx, bag = w })
				S.warn(P, 3.8, 0.75, c)
			end },
			{ 1.7, function()
				-- si impenna sopra di lui: la coda punta al cielo
				local B1 = st.B
				local top = P - d * 1.5 + UP * 9
				S.anim(0.35, function(a)
					st.B = B1:Lerp(top, S.ease.out(a))
					st.tv = (-d * (1 - a) + UP * a * 1.5)
					st.droop = 1 - a
				end)
				S.say(P + UP * 13, "IIIIH!", c, 0.5)
			end },
			{ 2.25, function()
				local B2 = st.B
				S.anim(0.15, function(a)
					st.tv = UP * (1 - a) * 1.5 + d * a * 1.2 - UP * a
					st.B = B2 - UP * 3 * a
				end)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FRUSH!", c = c, size = 1.4 })
				S.fx("thud", { pos = P, r = 3.8 })
				S.show("props", P + UP, { mode = "ball", c = hc, c2 = c, n = 8, size = 0.4 })
				S.hit(u, P, 3.8, 8 * k, { knock = 35, up = 10, stun = 0.5, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				st.droop = 1
				st.wave = 4
				S.say(tie, "CHE PIEGA!", c, 0.6)
				S.show("sparkle", st.B, { c = c, n = 8, r = 2 })
			end },
			{ 3.0, function()
				for _, p in ipairs({ tie, bowL, bowR }) do
					S.fade(p, 0.25)
				end
				for i = 1, N do
					S.fade(tufts[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.capT or -10) < 3.4 then
				return
			end
			w.capT = G.now()
			pony(ps, item, w)
		end,
	}
end
