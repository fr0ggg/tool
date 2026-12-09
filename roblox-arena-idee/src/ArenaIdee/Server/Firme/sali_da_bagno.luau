-- SALI DA BAGNO (stella N, buff): ti rilassi e rigeneri vita come sempre. In piu' sopra il nemico compare
-- il BARATTOLO dei sali con la sua paletta di legno, che pesca e sparge attorno a lui tre manciate di
-- cristalli, ognuna col suo profumo e il suo cerchietto: "LAVANDA!" (sbuffo viola), "ROSA!", "MENTA!".
-- Poi il barattolo si rovescia tutto: "RELAX TOTALE!", una nuvola pastello che fa schiacciare un pisolino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(210, 235, 245)
	local WOOD = Color3.fromRGB(190, 145, 95)
	local SCENTS = {
		{ "LAVANDA!", Color3.fromRGB(170, 120, 230) },
		{ "ROSA!", Color3.fromRGB(255, 140, 190) },
		{ "MENTA!", Color3.fromRGB(110, 230, 170) },
	}

	local function spa(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or Color3.fromRGB(255, 200, 215)
		local cW = item.colors[2] or Color3.fromRGB(250, 250, 250)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local J = P + UP * 9 - d * 1.5
		local L = 3.6
		local jar = S.part({ shape = "Cylinder", size = Vector3.new(3, 2.6, 2.6), color = GLASS, mat = "Glass", transp = 0.35, life = L })
		local salt = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 2.3, 2.3), color = cR, mat = "Neon", transp = 0.2, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.8, 2.8), color = cW, life = L })
		local scoop = S.part({ size = Vector3.new(1.2, 0.3, 1.4), color = WOOD, mat = "Wood", life = L })
		local stick = S.part({ size = Vector3.new(0.3, 0.3, 2), color = WOOD, mat = "Wood", life = L })
		local st = { tip = 0, lid = 0, sc = 0, sp = 1 }
		S.loop(function(dt, t)
			if not jar.Parent then
				return false
			end
			local base = CFrame.lookAt(J, J + d) * CFrame.Angles(st.tip * 2.3, 0, 0)
			local vert = CFrame.Angles(0, 0, math.pi / 2)
			jar.CFrame = base * vert
			salt.CFrame = base * CFrame.new(0, -0.4, 0) * vert
			lid.CFrame = base * CFrame.new(st.lid * 2.5, 1.6 + st.lid * 1.5, 0) * CFrame.Angles(0, 0, st.lid * 1.2) * vert
			local ang = st.sp * 2.1 + 0.5
			local sp = J + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (2.2 + st.sc * 1.5) + UP * (1.8 - st.sc * 1.6)
			scoop.CFrame = CFrame.new(sp) * CFrame.Angles(st.sc * 0.8, ang, 0)
			stick.CFrame = scoop.CFrame * CFrame.new(0, 0.3, 1.5) * CFrame.Angles(-0.5, 0, 0)
			return true
		end, L)
		S.anim(0.25, function(a)
			st.lid = a
		end)
		S.say(J + UP * 3, "UN BAGNO RILASSANTE?", cR, 0.8)
		-- tre manciate profumate, ognuna col suo cerchio
		for i = 1, 3 do
			local ang = (i / 3) * math.pi * 2 + 0.3
			local spot = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.4)
			local sc = SCENTS[i]
			local c = G.fxColor(item.fx, sc[2])
			local t0 = 0.15 + (i - 1) * 0.45
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.warn(spot, 3, 0.65, c)
				S.anim(0.3, function(a)
					st.sp = i
					st.sc = math.sin(a * math.pi)
				end)
				for j = 1, 3 do
					local cr = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = (j == 2) and cW or sc[2], neon = true, life = 1 })
					S.fly(cr, J + side * (j - 2) * 0.5, spot + UP * 0.3 + side * (j - 2) * 0.6, 0.5, 2, function()
						S.fade(cr, 0.2)
					end, 2)
				end
			end, "sali manciata")
			G.after(t0 + 0.7, function()
				if not u.alive then
					return
				end
				S.show("smoke", spot + UP, { c = sc[2], n = 6, r = 2 })
				S.show("label", spot + UP * 4, { tx = sc[1], c = sc[2], size = 0.8 })
				S.hit(u, spot, 3, 3 * k, { knock = 6, fx = item.fx, bag = bag })
			end, "sali profumo")
		end
		-- il barattolo si rovescia: nuvola pastello e pisolino
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.warn(P, 5, 0.8, G.fxColor(item.fx, cR))
			S.say(J + UP * 3, "TUTTO DENTRO!", cR, 0.7)
			S.anim(0.5, function(a)
				st.tip = S.ease.back(a)
			end)
		end, "sali rovescia")
		G.after(2.4, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "RELAX TOTALE!", c = cR, size = 1.3 })
			S.fx("cloud", { c = cR, pos = P + UP, r = 5, time = 1.2 })
			S.show("sparkle", P + UP * 2, { c = cW, n = 12 })
			local _, list = S.hit(u, P, 5, 6 * k, { knock = 8, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "sleep", 1, 1, u)
				S.show("glyphs", list[i].u, { tx = "Z", c = SCENTS[1][2], n = 4, mode = "up" })
			end
			S.fade(jar, 0.4)
			S.fade(salt, 0.4)
			S.fade(lid, 0.4)
			S.fade(scoop, 0.4)
			S.fade(stick, 0.4)
		end, "sali relax")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				spa(ps, item)
			end, "sali da bagno")
		end,
	}
end
