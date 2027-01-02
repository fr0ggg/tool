-- PEZZI DI RICAMBIO (stella N, buff): cambi i pezzi ammaccati e torni in forma, come sempre. In piu'
-- accanto a te si apre la cassa dei ricambi: un ingranaggino, una molla, un bullone e un dado ti volano addosso
-- e si avvitano al loro posto, "CLIC! CLIC! CLIC! CLIC!". Ma ne AVANZA UNA: una rotella da carrello. "E
-- QUESTA ROTELLA DOVE VA?". La cassa corre a mettersi dietro al nemico, la rotella gli sfreccia sotto i piedi
-- (il cerchio e' l'avviso), "ROTELLA!", e lui parte all'indietro senza freni fino alla cassa: "BONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 120, 70)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local GREEN = Color3.fromRGB(120, 255, 140)

	local function fix(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, cS)
		local L = 3.6
		local O = S.ground((u.root.CFrame * CFrame.new(-3.5, 0, -1)).Position)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local crate = S.part({ size = Vector3.new(2.4, 1.6, 2.4), color = cW, mat = "WoodPlanks", life = L, cf = CFrame.lookAt(O + UP * 0.8, O + UP * 0.8 + d) })
		local lid = S.part({ size = Vector3.new(2.5, 0.25, 2.5), color = cW, mat = "WoodPlanks", life = L })
		-- la rotella avanzata: ruota + forcella
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.6, 1.6), color = Color3.fromRGB(40, 40, 45), transp = 1, life = L })
		local fork = S.part({ size = Vector3.new(1, 1.2, 0.4), color = cS, mat = "Metal", transp = 1, life = L })
		local st = { lid = 0, wpos = O + UP * 0.8, spin = 0, show = false, crate = O }
		S.loop(function(dt, t)
			if not crate.Parent then
				return false
			end
			crate.CFrame = CFrame.lookAt(st.crate + UP * 0.8, st.crate + UP * 0.8 + d)
			local hinge = crate.CFrame * CFrame.new(0, 0.8, 1.2)
			lid.CFrame = hinge * CFrame.Angles(-st.lid, 0, 0) * CFrame.new(0, 0.12, -1.25)
			if st.show then
				local cf = CFrame.lookAt(st.wpos, st.wpos + d)
				wheel.CFrame = cf * CFrame.Angles(-st.spin, 0, 0)
				fork.CFrame = cf * CFrame.new(0, 0.7, 0)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.lid = 1.9 * S.ease.back(a)
		end)
		S.say(crate, "RICAMBI!", cS, 0.6)
		local kinds = {
			{ shape = "Cylinder", size = Vector3.new(0.3, 1, 1) },
			{ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5) },
			{ size = Vector3.new(0.4, 0.4, 1) },
			{ size = Vector3.new(0.7, 0.4, 0.7) },
		}
		for i = 1, 4 do
			S.seq({ { 0.2 + i * 0.2, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.part({ shape = kinds[i].shape, size = kinds[i].size, color = (i % 2 == 0) and cW or cS, mat = "Metal", life = 1 })
				S.fly(p, O + UP * 1.6, G.pos(u) + UP * 2, 0.3, 3, function()
					S.remove(p)
					if u.alive then
						S.show("label", G.pos(u) + UP * 4, { tx = "CLIC!", c = GREEN, size = 0.7 })
						S.show("sparkle", u, { c = GREEN, n = 4 })
						G.heal(u, 2, u)
					end
				end)
			end } })
		end
		local B
		S.seq({
			{ 1.2, function()
				wheel.Transparency = 0
				fork.Transparency = 0
				st.show = true
				local from = st.wpos
				S.anim(0.3, function(a)
					st.wpos = from + UP * 2.5 * S.ease.out(a)
				end)
				S.say(O + UP * 5, "E QUESTA ROTELLA DOVE VA?", cS, 0.8)
				if not (e and e.alive) then
					e = S.enemy(u, 50)
				end
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				local nd = G.flatDir(O, P)
				if nd.Magnitude > 0.1 then
					d = nd
				end
				B = S.ground(P + d * 7)
				S.warn(P, 3.5, 1.05, c)
			end },
			{ 1.6, function()
				-- la cassa corre a mettersi dietro al nemico
				local c0 = st.crate
				S.anim(0.5, function(a)
					st.crate = c0:Lerp(B, a) + UP * (4 * a * (1 - a) * 4)
				end)
				S.say(u.model, "VAI A VEDERE TU!", cS, 0.5)
			end },
			{ 1.75, function()
				local A = st.wpos
				local T = P + UP * 0.8
				S.anim(0.5, function(a)
					st.wpos = A:Lerp(T, a) + UP * (1 - a) * 0.5
					st.spin = st.spin + 0.6
				end)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ROTELLA!", c = cS, size = 1.2 })
				S.show("glyphs", P + UP * 3, { tx = "WHEEE!", c = GREEN, n = 2, mode = "rise", dur = 0.6 })
				S.warn(B, 3.5, 0.6, c)
				local _, got = S.hit(u, P - d * 2, 4, 8 * k, { knock = 26, fx = item.fx, bag = bag })
				for i = 1, #got do
					S.status(got[i].u, "confuse", 1, 1, u)
				end
				local A = st.wpos
				S.anim(0.5, function(a)
					st.wpos = A:Lerp(B + UP * 0.8, a)
					st.spin = st.spin + 0.8
				end)
			end },
			{ 2.85, function()
				if not u.alive then
					return
				end
				S.show("label", B + UP * 5, { tx = "BONK!", c = cW, size = 1.3 })
				S.show("props", B + UP * 2, { mode = "cube", c = cW, n = 6, size = 0.3 })
				S.hit(u, B, 3.5, 5 * k, { knock = 8, stun = 0.7, fx = item.fx, bag = bag })
				S.anim(0.2, function(a)
					st.lid = 1.9 * (1 - a)
				end)
				S.say(B + UP * 3, "ECCO DOVE ANDAVA!", cS, 0.7)
			end },
			{ 3.2, function()
				S.fade(wheel, 0.3)
				S.fade(fork, 0.3)
				S.fade(crate, 0.3)
				S.fade(lid, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			fix(ps, item)
		end,
	}
end
