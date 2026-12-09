-- PENNA (stella L, shoot): gli schizzi d'inchiostro restano. Al primo colpo e poi ogni cinque, sopra il
-- nemico appare una biro gigante che fa il trucco del giro sul dito: gira, gira sempre piu' veloce
-- ("GUARDA CHE TRUCCO!", il cerchio e' l'avviso)... "OPS!": si smonta in aria! Le due meta' volano via e la
-- MOLLETTA cade e rimbalza su di lui, "BOING! BOING!", poi il cappuccio gli piomba in testa: "TAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 80, 200)
	local SILVER = Color3.fromRGB(200, 200, 210)
	local INK = Color3.fromRGB(20, 30, 90)
	local LEN = 8
	local RINGS = 5

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or BLUE
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, Color3.fromRGB(110, 140, 255))
		local P = S.ground(G.pos(e))
		local L = 3.2
		local H = 8
		local halfA = S.part({ shape = "Cylinder", size = Vector3.new(LEN / 2, 0.9, 0.9), color = cB, life = L })
		local halfB = S.part({ shape = "Cylinder", size = Vector3.new(LEN / 2, 0.9, 0.9), color = cB, life = L })
		local click = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.6, 0.6), color = cS, mat = "Metal", life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1.1, 1.1), color = cB, life = L })
		local rings = {}
		for i = 1, RINGS do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.1, 1.1), color = cS, mat = "Metal", transp = 1, life = L })
		end
		-- ang = giro sul dito; split = quanto si sono separate le due meta'; spring = posizione della molla
		local st = { ang = 0, spd = 4, split = 0, spring = nil, stretch = 1, capPos = nil }
		S.loop(function(dt, t)
			if not halfA.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local C = P + UP * (H + st.split * 6)
			local f = CFrame.new(C) * CFrame.Angles(0, st.ang, math.sin(t * 9) * 0.12)
			local gap = st.split * 5
			halfA.CFrame = f * CFrame.new(LEN / 4 + gap, st.split * 3, 0)
			halfB.CFrame = f * CFrame.new(-LEN / 4 - gap, -st.split * 2, 0)
			click.CFrame = f * CFrame.new(LEN / 2 + 0.4 + gap, st.split * 3, 0)
			if st.capPos then
				cap.CFrame = CFrame.new(st.capPos) * CFrame.Angles(0, 0, math.pi / 2)
			else
				cap.CFrame = f * CFrame.new(-LEN / 2 + 0.3, 0, 0)
			end
			if st.spring then
				for i = 1, RINGS do
					rings[i].Transparency = 0
					rings[i].CFrame = CFrame.new(st.spring + UP * ((i - 1) * 0.45 * st.stretch)) * CFrame.Angles(0, 0, math.pi / 2 + ((i % 2 == 0) and 0.15 or -0.15))
				end
			end
			return true
		end, L)
		S.say(P + UP * (H + 3), "GUARDA CHE TRUCCO!", c, 0.9)
		S.warn(P, 3.5, 0.95, c)
		S.anim(0.85, function(a)
			st.spd = 4 + 26 * a
		end)
		local function boing(txt, dmg, opts)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = txt, c = c, size = 1 })
			S.fx("pop", { c = cS, pos = P + UP, r = 2.5 })
			opts.fx = item.fx
			opts.bag = w
			S.hit(u, P, 3.5, dmg * k, opts)
		end
		local function lock()
			if e.alive then
				P = S.ground(G.pos(e))
			end
		end
		S.seq({
			{ 0.75, function()
				S.say(P + UP * (H + 3), "OPS!", cS, 0.5)
				S.show("glyphs", P + UP * (H + 1), { tx = "!", c = cS, n = 3 })
			end },
			{ 0.8, function()
				S.anim(0.4, function(a)
					st.split = a
				end)
				S.fade(halfA, 0.6)
				S.fade(halfB, 0.6)
				S.fade(click, 0.6)
				local top = P + UP * H
				st.spring = top
				st.capPos = top
				S.anim(0.15, function(a)
					st.spring = top:Lerp(P + UP * 0.2, a * a)
					st.capPos = top + UP * 6 * math.sin(a * math.pi / 2)
				end)
			end },
			{ 0.95, function()
				boing("BOING!", 3, { knock = 8, stun = 0.3 })
				S.anim(0.2, function(a)
					st.stretch = 1 - 0.5 * math.sin(a * math.pi)
				end)
				lock()
				S.warn(P, 3.5, 0.6, c)
				local from = st.spring
				S.anim(0.6, function(a)
					st.spring = from:Lerp(P + UP * 0.2, a) + UP * (7 * 4 * a * (1 - a))
					st.stretch = 1 + 0.6 * math.sin(a * math.pi)
				end)
			end },
			{ 1.55, function()
				boing("BOING!", 3.5, { knock = 6, up = 16 })
				lock()
				S.warn(P, 3, 0.65, Color3.fromRGB(255, 230, 90))
				S.say(cap, "IL CAPPUCCIO!", cB, 0.5)
				local from = st.capPos
				S.anim(0.65, function(a)
					st.capPos = from:Lerp(P + UP * 1, a * a)
				end)
				for i = 1, RINGS do
					S.fade(rings[i], 0.4)
				end
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TAC!", c = c, size = 1.3 })
				local blot = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 4, 4), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = INK, life = 1.6 })
				S.fade(blot, 1.5)
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 5 * k, { knock = 12, stun = 0.5, slow = 1.2, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.fade(cap, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.penT or -10) < 3.5 then
				return
			end
			w.penT = G.now()
			play(ps, item, w)
		end,
	}
end
