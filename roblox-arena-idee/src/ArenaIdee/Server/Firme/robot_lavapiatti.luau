-- ROBOT LAVAPIATTI (stella R, shoot): i piatti gocciolanti sparati a ventaglio restano. Al primo colpo e
-- poi ogni quarto dal robot salta fuori il BRACCIO IRRORATORE, la girandola che spruzza dentro la
-- lavastoviglie: vola sopra il nemico girando come un'elica e lo innaffia, "PRELAVAGGIO!" (il cerchio e'
-- l'avviso). Dall'alto cade la PASTIGLIA, che frizza in una montagna di bolle, e alla fine "DING!": il
-- nemico e' cosi' pulito che SPLENDE e scivola via sul pavimento lucido.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 200, 255)
	local STEEL = Color3.fromRGB(205, 210, 220)
	local TAB = Color3.fromRGB(70, 120, 230)

	local function wash(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.anT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local H = P + UP * 6
		local L = 3
		local arm = S.part({ size = Vector3.new(6, 0.4, 0.8), color = cS, mat = "Metal", life = L })
		local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1.2, 1.2), color = c, neon = true, life = L })
		local jets = {}
		for i = 1, 2 do
			jets[i] = S.part({ size = Vector3.new(0.35, 5.6, 0.35), color = c, neon = true, transp = 1, life = L })
		end
		local tab = S.part({ size = Vector3.new(1.2, 0.6, 1.2), color = TAB, transp = 1, life = L })
		local st = { pos = G.pos(u) + UP * 3, a = 0, v = 8, spray = false }
		S.loop(function(dt)
			if not arm.Parent then
				return false
			end
			st.a = st.a + dt * st.v
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.a, 0)
			arm.CFrame = cf
			hub.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				jets[i].Transparency = st.spray and 0.35 or 1
				jets[i].CFrame = cf * CFrame.new(s * 2.8, -2.9, 0) * CFrame.Angles(0, 0, s * 0.25)
			end
			return true
		end, L)
		S.say(u.model or arm, "PRELAVAGGIO!", c, 0.8)
		S.warn(P, 4, 0.8, c)
		local from = st.pos
		S.anim(0.5, function(a)
			st.pos = from:Lerp(H, S.ease.out(a)) + UP * (3 * a * (1 - a))
		end)
		S.seq({
			{ 0.6, function()
				st.spray = true
				st.v = 18
				S.show("glyphs", P + UP, { tx = "o", c = c, n = 12, r = 3, dur = 0.8, mode = "rain" })
			end },
			{ 0.8, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 4, { tx = "SPLASH!", c = c, size = 0.8 })
				S.hit(u, P, 4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
			end },
			{ 1.15, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.hit(u, P, 4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				st.spray = false
				S.warn(P, 4.5, 0.6, TAB)
				tab.Transparency = 0
				S.say(tab, "PASTIGLIA!", TAB, 0.5)
				S.anim(0.45, function(a)
					tab.CFrame = CFrame.new(P + UP * (12 - 11.4 * a * a)) * CFrame.Angles(a * 6, a * 4, 0)
				end)
			end },
			{ 1.75, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.fade(tab, 0.3)
				S.show("glyphs", P + UP, { tx = "oO", c = Color3.new(1, 1, 1), c2 = c, n = 18, r = 4, dur = 1, mode = "rise" })
				S.show("label", P + UP * 5, { tx = "FRIZZ!", c = TAB, size = 0.9 })
				S.hit(u, P, 4.5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.55, Color3.new(1, 1, 1))
			end },
			{ 2.3, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 7, { tx = "DING! SPLENDENTE!", c = Color3.new(1, 1, 0.8), size = 1.2 })
				S.show("sparkle", P + UP * 3, { c = Color3.new(1, 1, 1), c2 = c, n = 14 })
				S.hit(u, P, 4.5, 6 * k, { knock = 28, up = 8, slow = 1, fx = item.fx, bag = bag })
				local back = st.pos
				S.anim(0.5, function(a)
					if u.alive then
						st.pos = back:Lerp(G.pos(u) + UP * 3, a)
					end
				end)
				S.fade(arm, 0.6)
				S.fade(hub, 0.6)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.anT or 0) then
				return
			end
			wash(ps, item, w)
		end,
	}
end
