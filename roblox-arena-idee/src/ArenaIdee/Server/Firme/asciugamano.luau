-- ASCIUGAMANO (stella J, melee): le frustate con l'asciugamano bagnato restano. Al primo colpo e poi ogni
-- quarto lanci il telo accanto al nemico: cade su qualcosa di bitorzoluto e lo copre. "UN CAPOLAVORO!",
-- rullo di tamburi (il cerchio e' l'avviso)... e via il telo: "TA-DAAN!", e' una FONTANA A FORMA DI RANA,
-- di pietra! La rana gonfia le guance e gli sputa addosso un arco d'acqua: "SPLASH!", e lui resta fradicio
-- e lento. Allora il telo torna da lui, tutto premuroso, e lo strofina davanti: "TI ASCIUGO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local AZURE = Color3.fromRGB(110, 190, 240)
	local STONE = Color3.fromRGB(150, 165, 150)
	local MOSS = Color3.fromRGB(110, 150, 100)
	local WATER = Color3.fromRGB(80, 170, 240)

	local function unveil(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or WHITE
		local cB = item.colors[2] or AZURE
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = S.ground(P + side * 4.5 - d * 1)
		local look = G.flatDir(F, P)
		if look.Magnitude < 0.1 then
			look = -side
		end
		local base = CFrame.lookAt(F, F + look)
		local L = 2.9
		-- la fontana-rana (nascosta sotto il telo)
		local frog = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3, 3), color = STONE, mat = "Slate", transp = 1, life = L, cf = base * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2) }),
			S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = MOSS, mat = "Slate", transp = 1, life = L, cf = base * CFrame.new(0, 1.8, 0) }),
			S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = STONE, mat = "Slate", transp = 1, life = L, cf = base * CFrame.new(-0.6, 3.2, -0.5) }),
			S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = STONE, mat = "Slate", transp = 1, life = L, cf = base * CFrame.new(0.6, 3.2, -0.5) }),
		}
		local cheeks = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.2, 1.2), color = MOSS, mat = "Slate", transp = 1, life = L, cf = base * CFrame.new(0, 2.3, -1) })
		local drape = S.part({ size = Vector3.new(3.6, 3.6, 3.6), color = cA, mat = "Fabric", transp = 1, life = L, cf = base * CFrame.new(0, 1.8, 0) })
		local towel = S.part({ size = Vector3.new(3.8, 0.15, 3.8), color = cA, mat = "Fabric", life = L })
		local stripe = S.part({ size = Vector3.new(3.85, 0.18, 0.6), color = cB, mat = "Fabric", life = L })
		local drops = {}
		for i = 1, 6 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, transp = 1, life = L })
		end
		-- tpos: dove sta il telo; pat: strofinata finale; jet: avanzamento del getto (0 = spento)
		local st = { tpos = u.root.Position + UP * 2, spin = 0, pat = 0, jet = -1 }
		local mouth = (base * CFrame.new(0, 2.4, -1.6)).Position
		local goal = P + UP * 2
		S.loop(function(dt, t)
			if not towel.Parent then
				return false
			end
			local cf = CFrame.new(st.tpos) * CFrame.Angles(0, st.spin, 0)
			if st.pat > 0 then
				-- in piedi davanti a lui, strofina a destra e sinistra
				cf = CFrame.lookAt(st.tpos, st.tpos + d) * CFrame.new(math.sin(t * 14) * 0.7 * st.pat, 0, 0) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			towel.CFrame = cf
			stripe.CFrame = cf * CFrame.new(0, 0.03, 0)
			for i = 1, 6 do
				if st.jet >= 0 then
					local a = (st.jet * 3 + i / 6) % 1
					drops[i].CFrame = CFrame.new(mouth:Lerp(goal, a) + UP * 3.5 * 4 * a * (1 - a))
					drops[i].Transparency = 0.15
				else
					drops[i].Transparency = 1
				end
			end
			return true
		end, L)
		S.say(u.model, "UN CAPOLAVORO!", cB, 0.6)
		local from = st.tpos
		S.anim(0.4, function(a)
			st.tpos = from:Lerp(F + UP * 3.7, a) + UP * (5 * a * (1 - a))
		end, function()
			drape.Transparency = 0
		end)
		S.seq({
			{ 0.4, function()
				S.show("label", F + UP * 6, { tx = "TRRRRR...", c = cB, size = 0.9 })
				S.warn(P, 3.2, 0.9, c)
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				-- via il telo: si vede la rana
				S.remove(drape)
				for i = 1, #frog do
					frog[i].Transparency = 0
				end
				cheeks.Transparency = 0
				S.show("label", F + UP * 7, { tx = "TA-DAAN!", c = cA, size = 1.2 })
				S.show("sparkle", F + UP * 2, { c = cA, n = 8 })
				local p0 = st.tpos
				S.anim(0.4, function(a)
					st.tpos = p0 + UP * 6 * S.ease.out(a)
					st.spin = a * 8
				end)
				S.anim(0.4, function(a)
					local s = 1 + 0.6 * a
					cheeks.Size = Vector3.new(1.8 * s, 1.2 * s, 1.2 * s)
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				st.jet = 0
				cheeks.Size = Vector3.new(1.8, 1.2, 1.2)
				S.anim(0.5, function(a)
					st.jet = a
				end, function()
					st.jet = -1
				end)
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = c, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = c, c2 = WHITE, n = 12, size = 0.4 })
				S.hit(u, P, 3.2, 8 * k, { knock = 14, slow = 1.6, fx = item.fx, bag = w })
			end },
			{ 1.85, function()
				-- il telo torna giu' e lo asciuga (niente danni)
				local p0 = st.tpos
				local tgt = (e.alive and G.pos(e) or P) - d * 1.8 + UP * 0.5
				S.anim(0.35, function(a)
					st.tpos = p0:Lerp(tgt, S.ease.inOut(a))
				end, function()
					st.pat = 1
					S.say(towel, "TI ASCIUGO!", cB, 0.6)
				end)
			end },
			{ 2.45, function()
				st.pat = 0
				S.fade(towel, 0.35)
				S.fade(stripe, 0.35)
				S.fade(cheeks, 0.35)
				for i = 1, #frog do
					S.fade(frog[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.fontBusy or 0) then
				return
			end
			w.fontBusy = G.now() + 2.6
			unveil(ps, item, w)
		end,
	}
end
