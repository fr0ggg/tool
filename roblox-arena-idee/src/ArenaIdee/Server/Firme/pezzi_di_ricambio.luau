-- PEZZI DI RICAMBIO (stella N, buff): cambi i pezzi ammaccati e torni come nuovo, come sempre. In piu'
-- accanto a te si apre la cassa dei ricambi: una rotella, una molla, un bullone e un dado ti volano addosso
-- e si avvitano al loro posto, "CLIC! CLIC! CLIC! CLIC!". Ma alla fine ne AVANZA UNO: un ingranaggio
-- enorme. "E QUESTO DOVE VA?". Lo butti via alle spalle... e lui rotola come una ruota dritto sul nemico
-- (la corsia e' l'avviso): "BONK!". Poi cade di piatto e gira a terra come una moneta: "DLIN DLIN DLIN".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 120, 70)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local GREEN = Color3.fromRGB(120, 255, 140)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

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
		local crate = S.part({ size = Vector3.new(2.4, 1.6, 2.4), color = cW, mat = "WoodPlanks", life = L, cf = CFrame.lookAt(O + UP * 0.8, O + UP * 0.8 + d) })
		local lid = S.part({ size = Vector3.new(2.5, 0.25, 2.5), color = cW, mat = "WoodPlanks", life = L })
		local st = { lid = 0, gpos = O + UP * 0.8, spin = 0, flat = false, yaw = 0, show = false }
		local gear = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = cS, mat = "Metal", transp = 1, life = L })
		local teeth = {}
		for i = 1, 6 do
			teeth[i] = S.part({ size = Vector3.new(0.6, 0.7, 0.7), color = cS, mat = "Metal", transp = 1, life = L })
		end
		S.loop(function(dt, t)
			if not crate.Parent then
				return false
			end
			local hinge = crate.CFrame * CFrame.new(0, 0.8, 1.2)
			lid.CFrame = hinge * CFrame.Angles(-st.lid, 0, 0) * CFrame.new(0, 0.12, -1.25)
			if st.show then
				local gcf
				if st.flat then
					st.yaw = st.yaw + dt * 10
					gcf = CFrame.new(st.gpos) * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(math.sin(st.yaw) * 0.2, 0, 0) * VERT
				else
					gcf = CFrame.lookAt(st.gpos, st.gpos + d) * CFrame.Angles(-st.spin, 0, 0)
				end
				gear.CFrame = gcf
				for i = 1, 6 do
					teeth[i].CFrame = gcf * CFrame.Angles(i * math.pi / 3, 0, 0) * CFrame.new(0, 1.6, 0)
				end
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
		S.seq({
			{ 1.2, function()
				gear.Transparency = 0
				for i = 1, 6 do
					teeth[i].Transparency = 0
				end
				st.show = true
				local from = st.gpos
				S.anim(0.3, function(a)
					st.gpos = from + UP * 3 * S.ease.out(a)
					st.spin = a * 2
				end)
				S.say(O + UP * 5, "E QUESTO DOVE VA?", cS, 0.8)
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				d = G.flatDir(O, P)
				local len = (P - O).Magnitude
				S.warn(O + d * (len * 0.5), 2.5, 0.8, c)
				S.warn(P, 3.5, 1.2, c)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.say(u.model, "VIA!", cS, 0.4)
				local A = st.gpos
				local B = P + UP * 1.6
				local seen = {}
				local last = A
				S.anim(0.6, function(a)
					st.gpos = A:Lerp(B, a) + UP * math.abs(math.sin(a * math.pi * 2)) * 1.2 * (1 - a)
					st.spin = 2 + a * 16
					if u.alive and a > 0.3 then
						S.sweep(u, last, st.gpos, 1.6, 4 * k, { knock = 8, fx = item.fx, bag = bag }, seen)
					end
					last = st.gpos
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BONK!", c = cS, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "cube", c = cS, n = 6, size = 0.3 })
				S.hit(u, P, 3.5, 7 * k, { knock = 14, up = 6, fx = item.fx, bag = bag })
				st.flat = true
				st.gpos = P + UP * 0.4
				S.say(P + UP * 2, "DLIN DLIN DLIN", cS, 0.8)
			end },
			{ 3.1, function()
				S.fade(gear, 0.4)
				S.fade(crate, 0.4)
				S.fade(lid, 0.4)
				for i = 1, 6 do
					S.fade(teeth[i], 0.4)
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
			fix(ps, item)
		end,
	}
end
