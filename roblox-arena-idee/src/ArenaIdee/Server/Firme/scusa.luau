-- SCUSA (stella T, buff): chiedi scusa e per due secondi quasi nessun colpo ti fa male, come sempre. In piu'
-- per farti perdonare mandi un PENSIERINO: accanto al nemico atterra un pacchetto rosa, "SCUSA...", e il
-- coperchio si apre da solo. Ne esce un lungo NASTRO che gli sale attorno a spirale, dal basso verso l'alto
-- (il cerchio e' l'avviso): "UN PENSIERINO PER TE!", e in cima si annoda in un bel fioccone. Poi il fiocco
-- si scioglie con uno strattone: "SCUSA DI CUORE!", il nastro lo fa girare come una trottola e lo sbalza su.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 170, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local RIB = Color3.fromRGB(230, 60, 120)
	local NS, RR = 14, 2.4

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, RIB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local B = S.ground(P + side * 4.5)
		local box = S.part({ size = Vector3.new(2.4, 2.4, 2.4), color = cP, life = L })
		local lid = S.part({ size = Vector3.new(2.7, 0.5, 2.7), color = cW, life = L })
		local seg = {}
		for i = 1, NS do
			seg[i] = S.part({ size = Vector3.new(0.25, 0.6, 1.3), color = RIB, transp = 1, life = L })
		end
		local bow = { S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 1), color = RIB, transp = 1, life = L }), S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 1), color = RIB, transp = 1, life = L }) }
		-- st.n = segmenti di nastro visibili, st.lid = apertura, st.out = nastro che vola via, st.y = salto del pacco
		local st = { n = 0, lid = 0, out = 0, y = 12, spin = 0 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local bc = B + UP * (1.2 + st.y)
			box.CFrame = CFrame.lookAt(bc, bc - d)
			local hinge = bc + UP * 1.2 + side * 1.35
			lid.CFrame = CFrame.lookAt(hinge, hinge - d) * CFrame.Angles(0, 0, -st.lid * 2) * CFrame.new(-1.35, 0.25, 0)
			st.spin = st.spin + dt * (1 + st.out * 12)
			for i = 1, NS do
				local a = i * 0.9 + st.spin
				local o = Vector3.new(math.cos(a), 0, math.sin(a))
				local p = P + UP * (0.5 + i * 0.32) + o * (RR + st.out * 6)
				seg[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-o.Z, 0.25, o.X))
				if not st.gone then
					seg[i].Transparency = i <= st.n and 0 or 1
				end
			end
			local top = P + UP * (1.2 + NS * 0.32 + st.out * 4)
			bow[1].CFrame = CFrame.new(top + side * 0.8) * CFrame.Angles(0, 0, 0.4)
			bow[2].CFrame = CFrame.new(top - side * 0.8) * CFrame.Angles(0, 0, -0.4)
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.y = 12 * (1 - S.ease.bounce(a))
		end)
		S.say(B + UP * 4, "SCUSA...", RIB, 0.9)
		S.seq({
			{ 0.45, function()
				S.anim(0.3, function(a)
					st.lid = S.ease.back(a)
				end)
				S.warn(P, 3.2, 1.7, c)
			end },
			{ 0.7, function()
				S.say(P + UP * 7, "UN PENSIERINO PER TE!", RIB, 1)
				S.anim(1.0, function(a)
					st.n = math.floor(a * NS + 0.5)
				end)
			end },
			{ 1.3, function()
				if u.alive then
					S.hit(u, P, 3.2, 3 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
				end
			end },
			{ 1.75, function()
				bow[1].Transparency = 0
				bow[2].Transparency = 0
				S.show("label", P + UP * 8, { tx = "FIOCCO!", c = cW, size = 0.9 })
				S.warn(P, 3.4, 0.7, c)
			end },
			{ 2.45, function()
				S.anim(0.5, function(a)
					st.out = a
				end)
				if not u.alive then
					return
				end
				S.say(P + UP * 8, "SCUSA DI CUORE!", RIB, 0.9)
				S.show("confetti", P + UP * 4, { c = cP, c2 = RIB, n = 14 })
				local _, list = S.hit(u, P, 3.4, 9 * k, { knock = 6, up = 26, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2)
				end
			end },
			{ 3.2, function()
				st.gone = true
				S.fade(box, 0.3)
				S.fade(lid, 0.3)
				S.fade(bow[1], 0.3)
				S.fade(bow[2], 0.3)
				for i = 1, NS do
					S.fade(seg[i], 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "scusa")
		end,
	}
end
