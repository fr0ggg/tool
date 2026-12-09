-- SCIVOLATA (stella R, melee): l'entrata in scivolata normale resta. Al primo colpo e poi ogni tre, da te
-- fino al nemico si srotola un TELONE BAGNATO tutto lucido, come uno scivolo d'acqua steso sul prato (la
-- striscia e il cerchio sono l'avviso). Dietro di te una scarpa gigante col calzettone prende la rincorsa a
-- saltelli, si butta di lato e "SCIVOLATAAA!" sfreccia sul telone sollevando schiuma e zolle d'erba: prende il
-- nemico alle caviglie e lo fa volare a gambe all'aria, "ZAC!". In fondo si rimette in piedi: "PULITISSIMA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 170, 80)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local TARP = Color3.fromRGB(110, 200, 255)
	local GRASS = Color3.fromRGB(80, 150, 50)

	local function slide(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.scT = G.now() + 2.6
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u)) + d * 2
		local E = P + d * 5
		local len = (E - A).Magnitude
		local L = 2.6
		local tarp = S.part({ size = Vector3.new(4, 0.1, 0.2), color = TARP, mat = "Glass", transp = 0.25, life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(4.2, 1, 1), color = TARP, life = L })
		local sole = S.part({ size = Vector3.new(1.6, 0.5, 3.4), color = cW, life = L })
		local upper = S.part({ size = Vector3.new(1.5, 1.2, 2.8), color = cG, life = L })
		local sock = S.part({ size = Vector3.new(1.2, 2.6, 1.2), color = cW, mat = "Fabric", life = L })
		local band = S.part({ size = Vector3.new(1.3, 0.4, 1.3), color = cG, mat = "Fabric", life = L })
		-- la scarpa: pos = punto a terra, lie = sdraiata di lato (0..1)
		local st = { pos = A - d * 4, lie = 0, hop = 0 }
		S.loop(function(dt, t)
			if not sole.Parent then
				return false
			end
			local cf = S.face(st.pos + UP * (0.8 + st.hop), d) * CFrame.Angles(0, 0, st.lie * math.pi / 2)
			sole.CFrame = cf * CFrame.new(0, -0.5, 0)
			upper.CFrame = cf * CFrame.new(0, 0.35, 0.2)
			sock.CFrame = cf * CFrame.new(0, 2.1, 0.8)
			band.CFrame = cf * CFrame.new(0, 2.9, 0.8)
			return u.alive
		end, L)
		-- il telone si srotola
		S.anim(0.4, function(a)
			local l = math.max(0.2, len * a)
			local m = A + d * (l / 2)
			tarp.Size = Vector3.new(4, 0.1, l)
			tarp.CFrame = CFrame.lookAt(m + UP * 0.06, m + UP * 0.06 + d)
			roll.CFrame = CFrame.lookAt(A + d * l + UP * 0.5, A + d * l + UP * 0.5 + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 20, 0, 0)
		end, function()
			S.fade(roll, 0.2)
		end)
		S.warn(P, 3, 0.85, c)
		S.say(sock, "RINCORSA!", cG, 0.5)
		-- rincorsa a saltelli
		S.anim(0.4, function(a)
			st.pos = (A - d * 4):Lerp(A - d * 1, a)
			st.hop = math.abs(math.sin(a * math.pi * 2)) * 1.2
		end)
		G.after(0.45, function()
			if not (u.alive and sole.Parent) then
				return
			end
			S.anim(0.15, function(a)
				st.lie = a
				st.hop = 0
			end)
			S.say(sock, "SCIVOLATAAA!", cG, 0.7)
		end, "scivolata stesa")
		G.after(0.85, function()
			if not (u.alive and sole.Parent) then
				return
			end
			local seen = {}
			local last = st.pos
			S.anim(0.45, function(a)
				st.pos = A:Lerp(E, a)
				local hit = S.sweep(u, last, st.pos, 2.4, 9 * k, { knock = 8, up = 22, slow = 1.5, fx = item.fx, bag = bag }, seen)
				if #hit > 0 then
					S.show("label", st.pos + UP * 5, { tx = "ZAC!", c = c, size = 1.3 })
					S.show("props", st.pos + UP, { mode = "cube", c = GRASS, n = 8, size = 0.4 })
				end
				last = st.pos
			end, function()
				S.show("smoke", E + UP, { c = cW, n = 6 })
				S.anim(0.2, function(a)
					st.lie = 1 - a
				end)
				S.say(sock, "PULITISSIMA!", cW, 0.8)
			end)
			S.show("smoke", A:Lerp(E, 0.5) + UP, { c = cW, n = 8 })
		end, "scivolata via")
		G.after(2, function()
			S.fade(tarp, 0.4)
			S.fade(sole, 0.4)
			S.fade(upper, 0.4)
			S.fade(sock, 0.4)
			S.fade(band, 0.4)
		end, "scivolata fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.scT or 0) then
				return
			end
			slide(ps, item, w)
		end,
	}
end
