-- BASSA PRESSIONE (stella M, force): la depressione che risucchia nemici e nuvole verso di te resta. Al primo
-- colpo e poi ogni quattro sopra il nemico si ferma un nuvolone assetato che cala giu' una CANNUCCIA a righe
-- fino alla sua testa (il cerchio e' l'avviso): "SLURP! SLURP!", a ogni sorso lo tira su per aria e il
-- nuvolone si gonfia e si scurisce. Pieno fino a scoppiare, prende la mira e "PTU!": gli risputa addosso
-- tutto in un gavettone d'acqua gelida.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(110, 115, 135)
	local DARK = Color3.fromRGB(45, 50, 70)
	local RED = Color3.fromRGB(230, 60, 70)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local WATER = Color3.fromRGB(90, 160, 230)

	local function sip(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CLOUD
		local c = G.fxColor(item.fx, item.colors[2] or WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.2
		local puffs = {}
		local OFF = { Vector3.new(0, 0, 0), Vector3.new(-1.8, -0.4, 0.4), Vector3.new(1.8, -0.3, -0.3), Vector3.new(0.2, 0.9, 0.6) }
		for i = 1, 4 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2) * (i == 1 and 1.3 or 1), color = cC, life = L })
		end
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, neon = true, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, neon = true, life = L }),
		}
		local straw = {}
		for i = 1, 4 do
			straw[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.45, 0.45), color = (i % 2 == 1) and RED or WHITE, life = L })
		end
		local st = { g = 1, len = 0, lift = 0, dark = 0, on = true, aim = 0 }
		S.loop(function(dt, t)
			if not (st.on and puffs[1].Parent) then
				return false
			end
			local C = P + UP * (12 + math.sin(t * 2) * 0.3)
			local cf = CFrame.lookAt(C, C - d) * CFrame.Angles(-st.aim, 0, 0)
			for i = 1, 4 do
				local base = (i == 1) and 1.3 or 1
				puffs[i].Size = Vector3.new(3.2, 3.2, 3.2) * base * st.g
				puffs[i].CFrame = cf * CFrame.new(OFF[i] * st.g)
				puffs[i].Color = cC:Lerp(DARK, st.dark)
			end
			eyes[1].CFrame = cf * CFrame.new(-0.7, 0.3, -2 * st.g)
			eyes[2].CFrame = cf * CFrame.new(0.7, 0.3, -2 * st.g)
			-- la cannuccia scende dalla pancia fino alla testa del nemico
			local top = C - UP * 1.6 * st.g
			local seg = math.max(0.05, st.len / 4)
			for i = 1, 4 do
				local y = top - UP * (seg * (i - 0.5))
				straw[i].Size = Vector3.new(seg, 0.45, 0.45)
				straw[i].CFrame = CFrame.new(y) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.say(puffs[1], "CHE SETE...", cC, 0.6)
		S.warn(P, 3.6, 0.85, c)
		S.anim(0.5, function(a)
			st.len = 5.5 * S.ease.out(a)
		end)
		local function slurp(n)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "SLURP!", c = RED, size = 1 })
			S.hit(u, P, 3.6, 3 * k, { knock = 0, up = 10, slow = 1, fx = item.fx, bag = bag })
			S.anim(0.25, function(a)
				st.g = 1 + 0.2 * (n - 1) + 0.2 * a
				st.dark = math.min(1, (n - 1 + a) / 2)
			end)
		end
		S.seq({
			{ 0.85, function()
				slurp(1)
				S.warn(P, 3.6, 0.5, c)
			end },
			{ 1.35, function()
				slurp(2)
			end },
			{ 1.5, function()
				S.anim(0.3, function(a)
					st.len = 5.5 * (1 - a)
				end)
				S.say(puffs[1], "PIENO...", DARK, 0.5)
				local Q = S.ground(e.alive and G.pos(e) or P)
				P = Q
				S.warn(Q, 4.5, 0.75, c)
			end },
			{ 1.9, function()
				S.anim(0.3, function(a)
					st.aim = 0.5 * a
				end)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PTU!", c = c, size = 1.4 })
				local from = P + UP * 10
				local blob = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = c, transp = 0.2, life = 0.5 })
				S.fly(blob, from, P + UP, 0.15, 0)
				G.after(0.15, function()
					if not u.alive then
						return
					end
					S.fx("geyser", { c = c, pos = P, r = 4.5 })
					S.show("props", P + UP, { mode = "ball", c = c, c2 = WHITE, n = 10, size = 0.4 })
					S.hit(u, P, 4.5, 8 * k, { knock = 30, up = 6, stun = 0.5, slow = 1.5, fx = item.fx, bag = bag })
				end, "bassa_pressione splash")
				S.anim(0.4, function(a)
					st.g = 1.4 - 0.5 * a
					st.dark = 1 - a
					st.aim = 0.5 * (1 - a)
				end)
			end },
			{ 2.7, function()
				for i = 1, 4 do
					S.fade(puffs[i], 0.45)
					S.fade(straw[i], 0.3)
				end
				S.fade(eyes[1], 0.4)
				S.fade(eyes[2], 0.4)
			end },
			{ 3.15, function()
				st.on = false
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			sip(ps, item)
		end,
	}
end
