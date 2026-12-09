-- LEPRE (stella G, move): scatti via come sempre, ma alla fine dello scatto una lepre gigante salta
-- davanti al nemico e si alza sulle zampe di dietro, come fanno le lepri a primavera: "IN GUARDIA!".
-- Due diretti rapidi con le zampette (ognuno col suo cerchietto), poi si gira di schiena e scalcia con
-- le zampone posteriori lungo la striscia: "SBAM!". Infine batte il piede a terra ("TUMP!") e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(150, 110, 70)
	local CREAM = Color3.fromRGB(240, 225, 195)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or FUR)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local hare = S.model(item, { height = 4 * sz })
		S.remove(hare, 3.6)
		local st = { pos = S.ground(G.pos(u)), d = S.dir(u, ps.aim), tilt = 0, turn = 0, arc = 0 }
		local paws = {}
		for i = 1, 2 do
			paws[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * sz, color = item.colors[2] or CREAM, life = 3.4 })
		end
		local function put(jab)
			if not hare.Parent then
				return
			end
			local cf = S.face(st.pos + UP * st.arc, st.d) * CFrame.Angles(0, st.turn, 0) * CFrame.Angles(st.tilt, 0, 0)
			S.place(hare, cf)
			local side = Vector3.new(-st.d.Z, 0, st.d.X)
			for i = 1, 2 do
				local s = (i == 1) and -0.7 or 0.7
				local reach = (jab == i) and 2.6 or 0.9
				local p = st.pos + UP * (st.arc + 2.6 * sz) + side * s * sz + st.d * reach * sz
				paws[i].CFrame = CFrame.new(p)
				paws[i].Transparency = (st.tilt > 0.6 and st.turn == 0) and 0 or 1
			end
		end
		put()
		local P
		local jab = 0
		S.seq({
			-- salta davanti al nemico
			{ 0.2, function()
				local e = S.enemy(u, 45)
				P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + st.d * 12)
				local from = st.pos
				st.d = G.flatDir(from, P)
				local H = S.ground(P - st.d * 5 * sz)
				S.anim(0.35, function(a)
					st.pos = from:Lerp(H, a)
					st.arc = 4 * a * (1 - a) * 4
					put()
				end)
			end },
			-- si alza in piedi
			{ 0.6, function()
				S.anim(0.25, function(a)
					st.tilt = math.rad(70) * S.ease.back(a)
					put()
				end)
				S.say(hare, "IN GUARDIA!", c, 0.9)
				S.warn(P, 3, 0.55, c)
			end },
			{ 1.15, function()
				jab = 1
				put(jab)
				S.show("label", P + UP * 5, { tx = "PAF!", c = c, size = 0.7 })
				S.hit(u, P, 3, 4 * k, { knock = 6, fx = item.fx, bag = bag })
				S.warn(P, 3, 0.5, c)
			end },
			{ 1.3, function() put(0) end },
			{ 1.65, function()
				put(2)
				S.show("label", P + UP * 5, { tx = "PAF PAF!", c = c, size = 0.8 })
				S.hit(u, P, 3, 4 * k, { knock = 6, fx = item.fx, bag = bag })
			end },
			-- si gira di schiena: striscia del calcio
			{ 1.8, function()
				S.part({ size = Vector3.new(3.5 * sz, 0.1, 10), color = c, neon = true, transp = 0.5, life = 0.6,
					cf = S.face(st.pos + st.d * 5 + UP * 0.08, st.d) })
				S.anim(0.3, function(a)
					st.tilt = math.rad(70) * (1 - a)
					st.turn = math.pi * a
					put()
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", st.pos + st.d * 5 + UP * 5, { tx = "SBAM!", c = c, size = 1.2 })
				S.anim(0.12, function(a)
					st.tilt = -math.rad(35) * math.sin(a * math.pi)
					put()
				end)
				S.line(u, st.pos + UP, st.pos + st.d * 10 + UP, 3.5 * sz, 8 * k, { knock = 60, up = 22, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				if hare.Parent then
					S.say(hare, "TUMP!", CREAM, 0.6)
					S.fx("thud", { pos = st.pos, r = 2 })
					S.fx("poof", { pos = st.pos + UP * 2, r = 3, c = c })
					S.fade(hare, 0.4)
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
			run(ps, item)
		end,
	}
end
