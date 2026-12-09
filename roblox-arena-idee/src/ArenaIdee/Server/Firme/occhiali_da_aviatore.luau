-- OCCHIALI DA AVIATORE (stella Q, move): occhialoni giu' e plani nel vento, come sempre. In piu' gli
-- occhialoni giganti si staccano e volano da soli sbattendo la cinghia di cuoio come due ali, "VROOOM!".
-- "PISTA LIBERA?": per terra si accendono una dopo l'altra le LUCI DI ATTERRAGGIO, da te fino al nemico.
-- Gli occhialoni scendono e fanno il "tocca e riparti": un primo saltello sulla pista, "TUMP!", poi il
-- secondo proprio sul nemico (cerchio = avviso) e infine si fermano in fondo: "ATTERRATO!". Saluto e ritorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(140, 90, 50)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local GLASS = Color3.fromRGB(170, 220, 255)
	local LIGHT = Color3.fromRGB(255, 240, 150)
	local NL = 5

	local function land(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEATHER
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, LIGHT)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T1 = A:Lerp(P, 0.5)
		local END = P + d * 5
		local L = 3.3
		local rims, lenses = {}, {}
		for i = 1, 2 do
			rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2, 2), color = cG, mat = "Metal", life = L })
			lenses[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6), color = GLASS, mat = "Glass", transp = 0.2, life = L })
		end
		local wingL = S.part({ size = Vector3.new(2.6, 0.15, 0.7), color = cL, mat = "Fabric", life = L })
		local wingR = S.part({ size = Vector3.new(2.6, 0.15, 0.7), color = cL, mat = "Fabric", life = L })
		-- luci della pista, a coppie ai due lati
		local lights = {}
		for i = 1, NL do
			local at = A:Lerp(END, (i - 0.5) / NL) + UP * 0.15
			lights[i] = {
				S.part({ size = Vector3.new(0.6, 0.3, 0.6), color = Color3.fromRGB(80, 80, 80), life = 2.2, cf = CFrame.new(at + side * 2.2) }),
				S.part({ size = Vector3.new(0.6, 0.3, 0.6), color = Color3.fromRGB(80, 80, 80), life = 2.2, cf = CFrame.new(at - side * 2.2) }),
			}
		end
		local st = { pos = G.pos(u) + UP * 4, fwd = d, flap = 1 }
		S.loop(function(dt, t)
			if not wingL.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.fwd)
			local flap = math.sin(t * 18) * 0.7 * st.flap
			for i = 1, 2 do
				local x = (i == 1) and -0.75 or 0.75
				rims[i].CFrame = cf * CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
				lenses[i].CFrame = cf * CFrame.new(x, 0, -0.05) * CFrame.Angles(0, math.pi / 2, 0)
			end
			wingL.CFrame = cf * CFrame.new(-1.7, 0, 0.2) * CFrame.Angles(0, 0, flap) * CFrame.new(-1.2, 0, 0)
			wingR.CFrame = cf * CFrame.new(1.7, 0, 0.2) * CFrame.Angles(0, 0, -flap) * CFrame.new(1.2, 0, 0)
			return u.alive
		end, L)
		S.say(st.pos + UP * 2, "VROOOM!", cG, 0.5)
		for i = 1, NL do
			G.after(0.08 * i, function()
				for j = 1, 2 do
					local p = lights[i][j]
					if p.Parent then
						p.Color = c
						p.Material = Enum.Material.Neon
					end
				end
			end, "occhiali luci")
		end
		S.warn(P, 3.5, 1.4, c)
		S.warn(T1, 3, 0.9, c)
		S.say(A + d * 3 + UP * 6, "PISTA LIBERA?", c, 0.6)
		-- salita di avvicinamento alle tue spalle
		local start = st.pos
		local approach = A - d * 2 + UP * 6
		S.anim(0.45, function(a)
			st.pos = start:Lerp(approach, S.ease.inOut(a))
		end)
		local function hop(from, to, time, high, done)
			S.anim(time, function(a)
				st.pos = from:Lerp(to, a) + UP * high * 4 * a * (1 - a)
			end, done)
		end
		S.seq({
			{ 0.45, function()
				hop(approach, T1 + UP * 0.9, 0.5, 0, function()
					if not u.alive then
						return
					end
					S.show("label", T1 + UP * 4, { tx = "TUMP!", c = cG, size = 0.8 })
					S.show("smoke", T1 + UP * 0.5, { c = Color3.new(1, 1, 1), n = 4 })
					S.hit(u, T1, 3, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				end)
			end },
			{ 0.95, function()
				hop(T1 + UP * 0.9, P + UP * 0.9, 0.45, 3, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "TUMP!", c = cG, size = 1.1 })
					S.show("smoke", P + UP * 0.5, { c = Color3.new(1, 1, 1), n = 6 })
					S.shake(P, 0.4)
					S.hit(u, P, 3.5, 8 * k, { knock = 12, up = 14, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.4, function()
				st.flap = 0.2
				S.anim(0.45, function(a)
					st.pos = (P + UP * 0.9):Lerp(END + UP * 0.9, S.ease.out(a))
				end, function()
					S.show("label", END + UP * 4, { tx = "ATTERRATO!", c = cL, size = 1.2 })
				end)
			end },
			{ 2.2, function()
				st.flap = 1
				S.show("sparkle", st.pos, { c = cG, n = 6 })
				local p0 = st.pos
				S.anim(0.7, function(a)
					local home = u.alive and (G.pos(u) + UP * 3) or p0
					st.pos = p0:Lerp(home, S.ease.inOut(a)) + UP * 4 * math.sin(a * math.pi)
					local dv = Vector3.new(home.X - p0.X, 0, home.Z - p0.Z)
					if dv.Magnitude > 0.1 then
						st.fwd = dv.Unit
					end
				end, function()
					for i = 1, 2 do
						S.fade(rims[i], 0.3)
						S.fade(lenses[i], 0.3)
					end
					S.fade(wingL, 0.3)
					S.fade(wingR, 0.3)
				end)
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
				land(ps, item)
			end, "occhiali_da_aviatore")
		end,
	}
end
