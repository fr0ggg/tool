-- ARROTINO (stella K, buff): le tue armi diventano piu' affilate e piu' veloci, come sempre. In piu' accanto
-- a te arriva il carrettino dell'arrotino con la sua MOLA di pietra: il pedale gira, la mola romba e una
-- fontana di scintille vola sul nemico (il cerchio e' l'avviso): "SFRIIIZ!". Poi dalla mola salta fuori un
-- paio di forbicione appena affilate che luccicano, volano sopra di lui e si chiudono: "ZAC-ZAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 145, 140)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local STEEL = Color3.fromRGB(215, 225, 235)
	local SPARK = Color3.fromRGB(255, 200, 70)

	local function grind(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STONE
		local c = G.fxColor(item.fx, SPARK)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local base = S.face(A + side * 3.5, d)
		local frame = S.part({ size = Vector3.new(0.6, 3, 3), color = item.colors[2] or WOOD, mat = "Wood", life = L })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 3.4, 3.4), color = cS, mat = "Slate", life = L })
		local pedal = S.part({ size = Vector3.new(0.4, 0.3, 1.4), color = Color3.fromRGB(60, 60, 60), life = L })
		local bladeA = S.part({ size = Vector3.new(0.5, 0.2, 5), color = STEEL, mat = "Metal", life = L })
		local bladeB = S.part({ size = Vector3.new(0.5, 0.2, 5), color = STEEL, mat = "Metal", life = L })
		local st = { y = -4, ang = 0, spd = 0, sh = nil, open = 0.7, sy = 0 }
		S.loop(function(dt, t)
			if not wheel.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local b = base * CFrame.new(0, st.y, 0)
			frame.CFrame = b * CFrame.new(-0.8, 1.5, 0)
			wheel.CFrame = b * CFrame.new(0, 3.2, 0) * CFrame.Angles(st.ang, 0, 0)
			pedal.CFrame = b * CFrame.new(0, 0.6 + math.sin(st.ang) * 0.4, 1.2)
			local pv = st.sh or (b * CFrame.new(0, 3.2, 0))
			pv = pv * CFrame.new(0, st.sy, 0)
			bladeA.CFrame = pv * CFrame.Angles(0, st.open, 0) * CFrame.new(0, 0, -1.8)
			bladeB.CFrame = pv * CFrame.Angles(0, -st.open, 0) * CFrame.new(0, 0.2, -1.8)
			return t < L - 0.05
		end, L)
		S.anim(0.3, function(a)
			st.y = -4 + 4 * S.ease.back(a)
		end)
		S.say(wheel, "ARROTINO! AFFILO TUTTO!", c, 0.9)
		S.seq({
			{ 0.3, function()
				st.spd = 25
				S.warn(P, 4.5, 0.9, c)
				S.show("sparkle", wheel, { c = c, n = 12 })
				for i = 1, 7 do
					G.after((i - 1) * 0.1, function()
						if not wheel.Parent then
							return
						end
						local from = wheel.Position + d * 1.5
						local to = P + side * math.random(-30, 30) / 10 - d * math.random(-20, 20) / 10
						local s = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), cf = CFrame.new(from), color = c, neon = true, life = 0.6 })
						S.fly(s, from, to, 0.4, 3, function()
							S.fade(s, 0.1)
						end)
					end, "arrotino scintilla")
				end
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SFRIIIZ!", c = c, size = 1 })
				S.hit(u, P, 4.5, 4 * k, { knock = 6, burn = 1, fx = item.fx, bag = bag })
			end },
			{ 1.35, function()
				st.spd = 6
				P = S.ground(G.pos(e))
				S.say(bladeA, "TUTTO AFFILATO!", STEEL, 0.7)
				local from = wheel.Position
				local to = P + UP * 3
				S.anim(0.5, function(a)
					local q = from:Lerp(to, S.ease.out(a)) + UP * math.sin(a * math.pi) * 5
					st.sh = S.face(q, d)
					st.open = 0.7 + 0.3 * math.sin(a * math.pi * 4)
				end)
				S.warn(P, 4, 0.75, STEEL)
			end },
			{ 2.0, function()
				S.anim(0.1, function(a)
					st.open = 0.8 * (1 - a)
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZAC-ZAC!", c = STEEL, size = 1.4 })
				S.show("sparkle", P + UP * 3, { c = STEEL, n = 10 })
				S.shake(P, 0.6)
				S.hit(u, P, 4, 8 * k, { knock = 20, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.fade(bladeA, 0.3)
				S.fade(bladeB, 0.3)
				S.anim(0.4, function(a)
					st.y = -4 * a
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
			G.after(0.2, function()
				grind(ps, item)
			end, "arrotino")
		end,
	}
end
