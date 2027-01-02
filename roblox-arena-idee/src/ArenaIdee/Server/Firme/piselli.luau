-- PISELLI (stella J, shoot): i pallini verdi in fila restano. Al primo colpo e poi ogni quinto, sopra il
-- nemico compare un BACCELLO gigante che scricchiola e si apre "CRAC!". I piselli cadono uno alla volta
-- proprio dove sta il nemico (prima si accende il cerchietto verde): "PLIC! PLOC! PLIC!". Alla fine il
-- baccello vuoto si capovolge come una barchetta e gli cade addosso: "PLOF!", e lui resta un attimo stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POD = Color3.fromRGB(110, 180, 70)
	local PEA = Color3.fromRGB(150, 220, 90)
	local WORDS = { "PLIC!", "PLOC!", "PLIC!" }

	local function baccello(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[2] or POD
		local cA = G.fxColor(item.fx, item.colors[1] or PEA)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local halfA = S.part({ shape = "Cylinder", size = Vector3.new(7 * sz, 1.6, 1.6), color = cP, life = L })
		local halfB = S.part({ shape = "Cylinder", size = Vector3.new(7 * sz, 1.6, 1.6), color = cP, life = L })
		local stem = S.part({ size = Vector3.new(0.3, 1.2, 0.3), color = Color3.fromRGB(80, 130, 50), life = L })
		local peas = {}
		for i = 1, 3 do
			peas[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = cA, life = L })
		end
		local st = { c = P + UP * 10, open = 0, flip = 0, scale = 0.2, shake = 0 }
		local inside = { true, true, true }
		S.loop(function(dt, t)
			if not halfA.Parent then
				return false
			end
			local base = CFrame.lookAt(st.c, st.c + d) * CFrame.Angles(st.flip + math.sin(t * 50) * 0.04 * st.shake, 0, 0)
			local s = st.scale
			halfA.CFrame = base * CFrame.new(0, 0.6 * s, 0) * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, -0.6 * s, -0.5 * s)
			halfB.CFrame = base * CFrame.new(0, 0.6 * s, 0) * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, -0.6 * s, 0.5 * s)
			stem.CFrame = base * CFrame.new(3.6 * sz * s, 0.8 * s, 0) * CFrame.Angles(0, 0, -0.6)
			for i = 1, 3 do
				if inside[i] and peas[i].Parent then
					peas[i].CFrame = base * CFrame.new((i - 2) * 2 * sz * s, -0.1, 0)
				end
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.scale = 0.2 + 0.8 * S.ease.back(a)
		end)
		st.shake = 1
		S.say(halfA, "SCRIC... SCRIC...", cP, 0.6)
		local function drop(i)
			if not (u.alive and e.alive) then
				return
			end
			local T = S.ground(G.pos(e))
			S.warn(T, 2.6, 0.55, cA)
			G.after(0.25, function()
				local pea = peas[i]
				if not pea.Parent then
					return
				end
				inside[i] = false
				local from = pea.Position
				S.anim(0.3, function(a)
					pea.CFrame = CFrame.new(from:Lerp(T + UP * 0.75, a * a))
				end, function()
					S.show("label", T + UP * 4, { tx = WORDS[i], c = cA, size = 0.8 })
					S.fx("pop", { c = cA, pos = T + UP, r = 2 })
					if u.alive then
						S.hit(u, T, 2.6, 3 * k, { knock = 4, up = 8, fx = item.fx, bag = w })
					end
					S.fly(pea, pea.Position, T + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5)), 0.4, 3, function()
						S.fade(pea, 0.2)
					end)
				end)
			end, "piselli goccia")
		end
		S.seq({
			{ 0.5, function()
				st.shake = 0
				S.show("label", st.c + UP * 2, { tx = "CRAC!", c = cP, size = 1 })
				S.anim(0.15, function(a)
					st.open = 0.9 * a
				end)
			end },
			{ 0.55, function() drop(1) end },
			{ 1.0, function() drop(2) end },
			{ 1.45, function() drop(3) end },
			{ 2.0, function()
				if not (u.alive and e.alive) then
					return
				end
				local T = S.ground(G.pos(e))
				S.warn(T, 4, 0.7, cP)
				S.say(halfA, "E ADESSO...", cP, 0.6)
				local from = st.c
				S.anim(0.4, function(a)
					st.c = from:Lerp(T + UP * 7, a)
					st.flip = math.pi * a
					st.open = 0.9 * (1 - a)
				end)
				G.after(0.7, function()
					local top = st.c
					S.anim(0.12, function(a)
						st.c = top:Lerp(T + UP * 1.2, a)
					end, function()
						S.show("label", T + UP * 5, { tx = "PLOF!", c = cP, size = 1.3 })
						S.fx("thud", { pos = T, r = 4 })
						if u.alive then
							S.hit(u, T, 4, 7 * k, { knock = 12, stun = 0.7, fx = item.fx, bag = w })
						end
					end)
				end, "piselli plof")
			end },
			{ 3.1, function()
				S.fade(halfA, 0.4)
				S.fade(halfB, 0.4)
				S.fade(stem, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			baccello(ps, item, w)
		end,
	}
end
