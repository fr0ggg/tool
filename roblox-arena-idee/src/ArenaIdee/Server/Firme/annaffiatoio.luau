-- ANNAFFIATOIO (stella H, sparo): la pioggerella a parabola resta. Al primo colpo e poi ogni tre un
-- annaffiatoio gigante vola sopra il nemico, si inclina e lo innaffia (cerchio d'avviso): "CRESCI!".
-- Dal terreno bagnato spunta una zucca che lo sbalza in aria ("SPUNTA!") e poi continua a gonfiarsi,
-- sempre di piu', finche' scoppia in una pioggia di semi: "ORTO EXPRESS!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PUMPKIN = Color3.fromRGB(255, 140, 30)
	local STALK = Color3.fromRGB(70, 140, 50)
	local DROP = Color3.fromRGB(120, 190, 255)

	local function water(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or STALK
		local wc = G.fxColor(item.fx, item.colors[2] or DROP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 3.5
		local can = S.model(item, { height = 3 })
		S.remove(can, 2.4)
		local hover = P - d * 2.5 + UP * 8
		S.place(can, S.face(G.pos(u) + UP * 4, d))
		S.anim(0.35, function(a)
			if can.Parent then
				S.place(can, S.face((G.pos(u) + UP * 4):Lerp(hover, S.ease.out(a)), d))
			end
		end, function()
			S.anim(0.3, function(a)
				if can.Parent then
					S.place(can, S.face(hover, d) * CFrame.Angles(-0.7 * a, 0, 0))
				end
			end)
		end)
		S.warn(P, R, 1, wc)
		S.say(P + UP * 11, "CRESCI!", c1, 0.8)
		for i = 1, 5 do
			G.after(0.4 + i * 0.1, function()
				local off = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 3
				S.fx("drop", { c = wc, pos = P + off + UP * 0.3 })
			end, "annaffiatoio")
		end
		local pump, stalk
		local st = { s = 0.2 }
		G.after(1, function()
			if not (u.alive and w.item == item) then
				return
			end
			pump = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = PUMPKIN, mat = "SmoothPlastic", life = 2 })
			stalk = S.part({ size = Vector3.new(0.4, 1, 0.4), color = c1, mat = "Grass", life = 2 })
			S.loop(function(dt, t)
				if not (pump.Parent and stalk.Parent) then
					return false
				end
				local s = st.s * (1 + math.sin(t * 20) * 0.03 * st.s)
				pump.Size = Vector3.new(s * 1.2, s, s * 1.2)
				pump.CFrame = CFrame.new(P + UP * (s * 0.45))
				stalk.CFrame = CFrame.new(P + UP * (s * 0.95 + 0.4)) * CFrame.Angles(0, t * 2, 0.3)
				return true
			end, 2)
			S.anim(0.2, function(a)
				st.s = 0.2 + 3.8 * S.ease.back(a)
			end)
			S.show("label", P + UP * 6, { tx = "SPUNTA!", c = PUMPKIN, size = 1 })
			S.fx("uproot", { pos = P, r = 2.5 })
			S.hit(u, P, R, 5 * k, { knock = 5, up = 30, fx = item.fx, bag = w })
			S.warn(P, R + 1, 0.8, PUMPKIN)
			S.anim(0.75, function(a)
				st.s = 4 + 2.5 * a
			end)
			S.fade(can, 0.4)
		end, "annaffiatoio zucca")
		G.after(1.8, function()
			if pump then
				S.remove(pump)
				S.remove(stalk)
			end
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", P + UP * 6, { tx = "ORTO EXPRESS!", c = c1, size = 1.3 })
			S.show("props", P + UP * 2, { mode = "ball", c = PUMPKIN, c2 = Color3.fromRGB(250, 235, 180), n = 14, size = 0.4 })
			S.fx("pop", { pos = P + UP * 2, r = R + 1, c = PUMPKIN })
			S.hit(u, P, R + 1, 7 * k, { knock = 40, up = 10, slow = 1, fx = item.fx, bag = w })
		end, "annaffiatoio scoppio")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			water(ps, item, w)
		end,
	}
end
