-- LIBRETTO DI ISTRUZIONI (stella N, aura): i disegnini incomprensibili confondono chi ti sta attorno,
-- come sempre. In piu' sopra il nemico si apre il libretto gigante e lui deve seguire le istruzioni.
-- "PASSO 1": una freccia tonda gli gira attorno e lo fa ruotare tutto confuso. Si gira pagina, "PASSO 2":
-- una freccia blu spunta sotto di lui e lo capovolge in aria. "PASSO 3"... la pagina e' piena di punti di
-- domanda: "MA QUESTO DOVE VA?!", e il libretto si chiude su di lui, "PLAF!" (ogni passo ha il suo cerchio).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local BLUE = Color3.fromRGB(40, 90, 200)
	local PW, PH = 3.4, 4.6

	local function manual(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.6
		local pageL = S.part({ size = Vector3.new(PW, PH, 0.12), color = cW, life = L })
		local pageR = S.part({ size = Vector3.new(PW, PH, 0.12), color = cW, life = L })
		local leaf = S.part({ size = Vector3.new(PW, PH, 0.1), color = cW:Lerp(cB, 0.08), life = L })
		local spine = S.part({ size = Vector3.new(0.3, PH, 0.3), color = cB, life = L })
		local arrow = S.part({ size = Vector3.new(0.9, 3, 0.9), color = cB, neon = true, life = L, transp = 1 })
		local tipA = S.part({ shape = "Wedge", size = Vector3.new(0.9, 1.4, 1.8), color = cB, neon = true, life = L, transp = 1 })
		-- cl = quanto e' chiuso (1 chiuso, 0 aperto); flip = pagina che gira; y = altezza del libretto
		local st = { cl = 1, flip = 0, y = 12, ar = -4 }
		S.loop(function()
			if not pageL.Parent then
				return false
			end
			local Bk = P - d * 1.5 + UP * st.y
			local F = CFrame.lookAt(Bk, Bk - d)
			local a = st.cl * math.pi / 2
			pageL.CFrame = F * CFrame.Angles(0, -a, 0) * CFrame.new(-PW / 2, 0, 0)
			pageR.CFrame = F * CFrame.Angles(0, a, 0) * CFrame.new(PW / 2, 0, 0)
			leaf.CFrame = F * CFrame.Angles(0, a + st.flip * (math.pi - 2 * a), 0) * CFrame.new(PW / 2, 0, -0.1)
			spine.CFrame = F
			local A = P + UP * st.ar
			arrow.CFrame = CFrame.new(A + UP * 1.5)
			tipA.CFrame = CFrame.lookAt(A + UP * 3.7, A + UP * 3.7 + d) * CFrame.Angles(-math.pi / 2, 0, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = 12 - 3 * a
			st.cl = 1 - S.ease.out(a)
		end)
		S.say(P + UP * 12, "LEGGERE ATTENTAMENTE", cB, 0.7)
		local function flip()
			S.anim(0.3, function(a)
				st.flip = a
			end, function()
				st.flip = 0
			end)
		end
		S.seq({
			{ 0.35, function()
				S.show("label", P + UP * 14, { tx = "PASSO 1", c = cB, size = 0.9 })
				S.show("ring", P + UP * 2, { c = cB, r = 3.5 })
				S.warn(P, 3, 0.6, c)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("glyphs", P + UP * 4, { tx = "?!", c = cB, mode = "spin" })
				local n, list = S.hit(u, P, 3, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6, 1, u)
				end
				S.show("label", P + UP * 6, { tx = "RUOTARE!", c = cB, size = 0.8 })
			end },
			{ 1.05, function()
				flip()
				S.show("label", P + UP * 14, { tx = "PASSO 2", c = cB, size = 0.9 })
				arrow.Transparency = 0
				tipA.Transparency = 0
				S.anim(0.3, function(a)
					st.ar = -4 + 3.6 * a
				end)
				S.warn(P, 3, 0.6, c)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.ar = -0.4 + 6 * a
				end, function()
					S.fade(arrow, 0.2)
					S.fade(tipA, 0.2)
				end)
				S.show("label", P + UP * 6, { tx = "CAPOVOLGERE!", c = cB, size = 0.8 })
				S.hit(u, P, 3, 5 * k, { knock = 2, up = 24, fx = item.fx, bag = bag })
			end },
			{ 1.8, function()
				flip()
				S.show("label", P + UP * 14, { tx = "PASSO 3", c = cB, size = 0.9 })
				S.show("glyphs", P + UP * 9, { tx = "???", c = cB })
				S.say(G.pos(u), "MA QUESTO DOVE VA?!", cW, 0.8)
				S.warn(P, 3.5, 0.7, c)
			end },
			{ 2.5, function()
				if not (u.alive and pageL.Parent) then
					return
				end
				S.anim(0.15, function(a)
					st.y = 9 - 6.5 * a
					st.cl = a
				end)
				S.show("label", P + UP * 7, { tx = "PLAF!", c = cW, size = 1.3 })
				S.hit(u, P, 3.5, 7 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = bag })
				S.fx("thud", { pos = P, r = 3.5 })
			end },
			{ 3.0, function()
				S.show("label", P + UP * 5, { tx = "FINE. (FORSE)", c = cB, size = 0.7 })
				S.fade(pageL, 0.4)
				S.fade(pageR, 0.4)
				S.fade(leaf, 0.4)
				S.fade(spine, 0.4)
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
				manual(ps, item)
			end, "libretto istruzioni")
		end,
	}
end
