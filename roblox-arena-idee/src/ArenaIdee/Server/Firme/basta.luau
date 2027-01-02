-- BASTA (stella T, shield): alzi la mano e davanti a te i colpi si fermano, come sempre. In piu' accanto al
-- nemico spunta da terra un FRENO A MANO gigante, rosso e bianco. "BAAAS...": la leva si alza tremando (il
-- cerchio e' l'avviso) e "...TA!": CRRRK, freno tirato! Lui si inchioda sul posto, fermo come una statua,
-- con due strisce di frenata nere sotto le scarpe: "IIIIH!". Ma dopo una frenata cosi' brusca il contraccolpo
-- arriva lo stesso: lo sbalza in avanti a capofitto, "OOOPS!". La leva si riabbassa: "ORA SI' CHE BASTA.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 45)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GREY = Color3.fromRGB(70, 70, 78)
	local BLACK = Color3.fromRGB(25, 25, 28)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local B = S.face(S.ground(P + sd * 4.5), d)
		local L = 3.4
		local box = S.part({ size = Vector3.new(2.2, 1.6, 4), color = GREY, mat = "Metal", life = L })
		local lever = S.part({ size = Vector3.new(0.9, 0.7, 6), color = cR, life = L })
		local band = S.part({ size = Vector3.new(1, 0.75, 0.8), color = cW, life = L })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.3, 1.3), color = BLACK, life = L })
		local knob = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.8, 0.8), color = cW, neon = true, life = L })
		local skids = {}
		for i = 1, 2 do
			skids[i] = S.part({ size = Vector3.new(0.6, 0.06, 0.2), color = BLACK, life = L })
		end
		-- y: salita da terra; ang: leva (0 giu', 1 su); tr: tremolio; skid: lunghezza delle strisce
		local st = { y = -3, ang = 0, tr = 0, skid = 0 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local base = B * CFrame.new(0, 0.8 + st.y, 0)
			box.CFrame = base
			local a = 0.15 + st.ang * 0.85 + math.sin(t * 45) * 0.05 * st.tr
			local piv = base * CFrame.new(0, 0.6, 1.6) * CFrame.Angles(a, 0, 0)
			lever.CFrame = piv * CFrame.new(0, 0, -3)
			band.CFrame = piv * CFrame.new(0, 0, -2.2)
			grip.CFrame = piv * CFrame.new(0, 0, -5.4) * CFrame.Angles(0, math.pi / 2, 0)
			knob.CFrame = piv * CFrame.new(0, 0, -6.3) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 2 do
				local s = (i == 1) and -0.7 or 0.7
				local len = 0.2 + st.skid * 5
				skids[i].Size = Vector3.new(0.6, 0.06, len)
				skids[i].CFrame = S.face(P + sd * s + UP * 0.05 - d * (len / 2), d)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -3 * (1 - S.ease.out(a))
		end)
		S.warn(P, 3.5, 0.9, c)
		st.tr = 1
		S.say(box, "BAAAS...", cW, 0.8)
		S.anim(0.85, function(a)
			st.ang = 0.35 * a
		end)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				st.tr = 0
				S.anim(0.1, function(a)
					st.ang = 0.35 + 0.65 * a
				end)
				S.show("label", knob.Position + UP * 2, { tx = "...TA! CRRRK!", c = cR, size = 1.1 })
				S.show("label", P + UP * 5, { tx = "IIIIH!", c = cW, size = 1 })
				S.anim(0.35, function(a)
					st.skid = S.ease.out(a)
				end)
				S.show("smoke", P - d * 2, { c = Color3.fromRGB(200, 200, 200), n = 5 })
				S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
			end },
			{ 1.3, function()
				if e.alive and (G.pos(e) - P).Magnitude < 8 then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 4, 0.6, c)
				S.show("glyphs", P + UP * 5, { tx = "!", c = cR, n = 3, mode = "burst" })
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + d * 3 + UP * 5, { tx = "OOOPS!", c = cR, size = 1.2 })
				-- il contraccolpo: la spinta parte dalla tua parte e lo butta in avanti
				S.hit(u, P - d * 3, 5, 8 * k, { knock = 32, up = 14, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				S.anim(0.35, function(a)
					st.ang = 1 - a
				end)
				S.say(box, "ORA SI' CHE BASTA.", cW, 0.8)
			end },
			{ 2.9, function()
				for _, p in ipairs({ box, lever, band, grip, knob, skids[1], skids[2] }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "basta")
		end,
	}
end
