-- DANZA DELLE FOGLIE (stella M, shoot): il ventaglio di foglie taglienti resta. Al primo tiro e poi ogni
-- quattro le foglie fanno il BALLO DELLA SCOPA: sei foglie volano attorno al nemico, si mettono in coppia e
-- ballano in tondo stringendosi su di lui ("GIRA GIRA!"). Lui resta senza dama: "SENZA COPPIA?". Allora
-- arriva una SCOPA che gli balla attorno (il cerchio e' l'avviso) e lo spazza fuori pista: "FUORI PISTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(110, 190, 70)
	local STRAW = Color3.fromRGB(230, 195, 90)
	local WOOD = Color3.fromRGB(130, 85, 45)

	local function dance(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not e then
			return
		end
		w.scopaT = G.now() + 3
		local k = S.mul(item)
		local cL = item.colors[1] or LEAF
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local from = G.pos(u) + UP * 2
		local L = 2.8
		local leaves = {}
		for i = 1, 6 do
			leaves[i] = S.part({ size = Vector3.new(0.15, 1.8, 1.1), color = (i % 2 == 0) and (item.colors[2] or cL) or cL, mat = "Grass", life = L })
		end
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.35, 0.35), color = WOOD, mat = "Wood", transp = 1, life = L })
		local straw = S.part({ size = Vector3.new(2.2, 1.6, 0.6), color = STRAW, mat = "Fabric", transp = 1, life = L })
		-- arrive = foglie in arrivo, r = raggio del ballo, broom = scopa visibile, bang = la spazzata
		local st = { arrive = 0, r = 5, broom = false, ba = 0, bh = 14, tilt = 0 }
		S.loop(function(dt, t)
			if not leaves[1].Parent then
				return false
			end
			for j = 0, 2 do
				local a = t * 1.6 + j * math.pi * 2 / 3
				local ctr = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * 2.6
				for s = 0, 1 do
					local b = t * 7 + s * math.pi
					local tgt = ctr + Vector3.new(math.cos(b), 0, math.sin(b)) * 0.8 + UP * math.sin(t * 9 + s) * 0.3
					local p = from:Lerp(tgt, st.arrive) + UP * (6 * st.arrive * (1 - st.arrive))
					leaves[j * 2 + s + 1].CFrame = CFrame.new(p) * CFrame.Angles(0, b, math.sin(t * 5 + j) * 0.5)
				end
			end
			if st.broom then
				local q = P + Vector3.new(math.cos(st.ba), 0, math.sin(st.ba)) * 2.4 + UP * st.bh
				local cf = CFrame.new(q) * CFrame.Angles(0, -st.ba, 0) * CFrame.Angles(st.tilt, 0, 0)
				handle.CFrame = cf * CFrame.new(0, 2.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				straw.CFrame = cf * CFrame.new(0, -1.3, 0)
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.arrive = S.ease.out(a)
		end)
		S.say(P + UP * 7, "BALLO DELLA SCOPA!", cL, 0.9)
		S.warn(P, 4.5, 0.9, c)
		S.seq({
			{ 0.45, function()
				S.anim(0.5, function(a)
					st.r = 5 - 3 * S.ease.inOut(a)
				end)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "GIRA GIRA!", c = cL, size = 1 })
				S.hit(u, P, 4.5, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = w })
				S.anim(0.3, function(a)
					st.r = 2 + 4 * a
				end)
			end },
			{ 1.2, function()
				S.show("glyphs", P + UP * 4, { tx = "?", c = Color3.new(1, 1, 1), n = 4, mode = "rise" })
				S.say(P + UP * 6, "SENZA COPPIA?", Color3.new(1, 1, 1), 0.7)
				st.broom = true
				handle.Transparency = 0
				straw.Transparency = 0
				S.warn(P, 4, 0.75, c)
				S.anim(0.75, function(a)
					st.bh = 14 - 11.5 * S.ease.out(math.min(1, a * 2))
					st.ba = a * math.pi * 3
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.tilt = -1.2 * a
				end)
				S.show("label", P + UP * 7, { tx = "FUORI PISTA!", c = STRAW, size = 1.2 })
				S.show("props", P + UP, { c = cL, n = 8, mode = "wedge", dur = 0.6 })
				S.hit(u, P, 4, 7 * k, { knock = 40, up = 10, stun = 0.5, fx = item.fx, bag = w })
			end },
			{ 2.3, function()
				for i = 1, 6 do
					S.fade(leaves[i], 0.4)
				end
				S.fade(handle, 0.4)
				S.fade(straw, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.scopaT or 0) then
				return
			end
			dance(ps, item, w)
		end,
	}
end
