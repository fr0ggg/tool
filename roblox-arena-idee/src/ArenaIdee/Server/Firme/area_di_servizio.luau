-- AREA DI SERVIZIO (stella R, buff): caffe' e panino al volo, riparti con la vita e il pieno, come sempre. In
-- piu' da te fino al nemico spunta da terra un BANCONE del bar lunghissimo: "UN CAFFE' AL VOLO!". La tazzina
-- scivola sul piano girando sul piattino, salta giu' dall'ultimo pezzo e lo centra, "TOC!". Poi "E IL
-- PANINO!": arriva un panino enorme che scivola, vola e gli piomba addosso, "SBAM! PANINO SERVITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MARBLE = Color3.fromRGB(240, 238, 232)
	local CUP = Color3.fromRGB(250, 250, 250)
	local BREAD = Color3.fromRGB(225, 170, 95)
	local LEAF = Color3.fromRGB(110, 200, 80)
	local HAM = Color3.fromRGB(240, 150, 150)
	local CH = 3

	local function counter(ps, item)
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
		local cB = item.colors[1] or Color3.fromRGB(120, 75, 40)
		local cW = item.colors[2] or CUP
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 80))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local A = S.ground(G.pos(u)) + d * 3
		local len = math.clamp((Vector3.new(P.X, 0, P.Z) - Vector3.new(A.X, 0, A.Z)).Magnitude - 4, 4, 36)
		local E = A + d * len
		local L = 3.4
		local front = S.part({ size = Vector3.new(2.4, CH, len), color = cB, mat = "Wood", life = L })
		local top = S.part({ size = Vector3.new(3, 0.3, len + 0.4), color = MARBLE, mat = "Marble", life = L })
		local saucer = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = cW, life = L })
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = cW, life = L })
		local coffee = S.part({ shape = "Cylinder", size = Vector3.new(0.05, 0.85, 0.85), color = cB, life = L })
		local bun1 = S.part({ size = Vector3.new(3, 0.8, 1.6), color = BREAD, life = L })
		local leaf = S.part({ size = Vector3.new(3.2, 0.25, 1.8), color = LEAF, life = L })
		local ham = S.part({ size = Vector3.new(3.1, 0.3, 1.7), color = HAM, life = L })
		local bun2 = S.part({ size = Vector3.new(3, 0.9, 1.6), color = BREAD, life = L })
		local st = { y = -CH - 1, cup = A + UP * 40, spin = 0, pan = A + UP * 40, ps = 1 }
		S.loop(function(dt)
			if not top.Parent then
				return false
			end
			local mid = A + d * (len / 2)
			front.CFrame = S.face(mid + UP * (CH / 2 + st.y), d)
			top.CFrame = S.face(mid + UP * (CH + 0.15 + st.y), d)
			st.spin = st.spin + dt * 9
			local cf = CFrame.new(st.cup) * CFrame.Angles(0, st.spin, 0)
			saucer.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			cup.CFrame = cf * CFrame.new(0, 0.55, 0) * CFrame.Angles(0, 0, math.pi / 2)
			coffee.CFrame = cf * CFrame.new(0, 1.06, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local pf = S.face(st.pan, d)
			local s = st.ps
			bun1.Size = Vector3.new(3 * s, 0.8 * s, 1.6 * s)
			leaf.Size = Vector3.new(3.2 * s, 0.25 * s, 1.8 * s)
			ham.Size = Vector3.new(3.1 * s, 0.3 * s, 1.7 * s)
			bun2.Size = Vector3.new(3 * s, 0.9 * s, 1.6 * s)
			bun1.CFrame = pf * CFrame.new(0, 0.4 * s, 0)
			leaf.CFrame = pf * CFrame.new(0, 0.9 * s, 0)
			ham.CFrame = pf * CFrame.new(0, 1.15 * s, 0)
			bun2.CFrame = pf * CFrame.new(0, 1.7 * s, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = (-CH - 1) * (1 - S.ease.out(a))
		end)
		S.show("bubble", A + UP * (CH + 4), { tx = "UN CAFFE' AL VOLO!", c = cB })
		S.warn(P, 3.5, 1.1, c)
		local surf = UP * (CH + 0.4)
		S.seq({
			{ 0.4, function()
				st.cup = A + surf
				S.show("label", A + UP * (CH + 2), { tx = "TAC!", c = cW, size = 0.6 })
				S.anim(0.5, function(a)
					st.cup = (A + surf):Lerp(E + surf, a)
				end, function()
					local from = st.cup
					S.anim(0.3, function(a)
						st.cup = from:Lerp(P + UP * 3, a) + UP * math.sin(a * math.pi) * 2.5
					end)
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = cW, size = 0.9 })
				S.show("props", P + UP * 3, { c = cW, n = 5, mode = "cyl" })
				S.hit(u, P, 3.5, 6 * k, { knock = 8, stun = 0.3, fx = item.fx, bag = bag })
				st.cup = P + UP * 60
			end },
			{ 1.3, function()
				S.show("bubble", A + UP * (CH + 4), { tx = "E IL PANINO!", c = BREAD })
				S.warn(P, 4, 1.05, c)
				st.pan = A + surf
				S.anim(0.5, function(a)
					st.pan = (A + surf):Lerp(E + surf, a)
				end, function()
					local from = st.pan
					S.anim(0.5, function(a)
						st.pan = from:Lerp(P + UP * 0.5, a) + UP * math.sin(a * math.pi) * 6
						st.ps = 1 + 1.2 * a
					end)
				end)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SBAM! PANINO SERVITO!", c = BREAD, size = 1.2 })
				S.shake(P, 0.4)
				S.hit(u, P, 4, 10 * k, { knock = 36, up = 8, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				for _, p in ipairs({ front, top, bun1, leaf, ham, bun2, saucer, cup, coffee }) do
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
				counter(ps, item)
			end, "area_di_servizio")
		end,
	}
end
