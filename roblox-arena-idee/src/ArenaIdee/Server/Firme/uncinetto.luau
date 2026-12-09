-- UNCINETTO (stella L, shoot): gli agganci normali che tirano il nemico restano. Al primo colpo e poi
-- ogni quattro, davanti a te l'uncinetto gira da solo e lavora un AMIGURUMI: un pupazzetto di lana
-- tondo, giro dopo giro, con gli occhi a bottone e le orecchiette. "AMIGURUMI!": fa due saltelli sul
-- nemico (il cerchio avvisa dove cade, "PUF!"), poi si sfila tutto e lo avvolge nel filo: "UNCINETTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 150, 190)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local RINGS = { { 0.4, 1.8 }, { 1.1, 2.8 }, { 1.9, 2.8 }, { 2.6, 1.8 } }

	local function crochet(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.amiBusy = G.now() + 3.5
		local k = S.mul(item)
		local cY = item.colors[1] or PINK
		local cH = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, cY)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local body = {}
		local pos = S.ground(G.pos(u) + d * 5)
		local st = { spin = 0, sc = 1 }
		for i = 1, #RINGS do
			local p = S.part({ shape = "Cylinder", size = Vector3.new(0.75, 0.1, 0.1), color = cY, mat = "Fabric", transp = 1, life = L })
			body[i] = { p, Vector3.new(0, RINGS[i][1], 0), RINGS[i][2], CFrame.Angles(0, 0, math.pi / 2) }
		end
		local extra = {
			{ "Ball", Vector3.new(0.5, 0.5, 0.5), BLACK, Vector3.new(-0.55, 2, -1.3) },
			{ "Ball", Vector3.new(0.5, 0.5, 0.5), BLACK, Vector3.new(0.55, 2, -1.3) },
			{ "Ball", Vector3.new(0.9, 0.9, 0.6), cY, Vector3.new(-0.9, 3, 0) },
			{ "Ball", Vector3.new(0.9, 0.9, 0.6), cY, Vector3.new(0.9, 3, 0) },
		}
		for i = 1, #extra do
			local q = extra[i]
			body[#body + 1] = { S.part({ shape = q[1], size = q[2], color = q[3], mat = "Fabric", transp = 1, life = L }), q[4] }
		end
		local hook = S.part({ size = Vector3.new(0.25, 3, 0.25), color = cH, mat = "Metal", life = 1 })
		S.loop(function(dt, t)
			if not body[1][1].Parent then
				return false
			end
			local cf = S.face(pos, d) * CFrame.Angles(0, st.spin, 0)
			for i = 1, #body do
				local b = body[i]
				local pcf = cf * CFrame.new(b[2] * st.sc)
				if b[4] then
					pcf = pcf * b[4]
				end
				b[1].CFrame = pcf
			end
			if hook.Parent then
				hook.CFrame = CFrame.new(pos + UP * 2 + Vector3.new(math.cos(t * 14), 0, math.sin(t * 14)) * 2) * CFrame.Angles(0.5, t * 14, 0)
			end
			return true
		end, L)
		-- il pupazzetto cresce giro dopo giro
		for i = 1, #body do
			G.after(0.08 * i, function()
				local b = body[i]
				if b[1].Parent then
					b[1].Transparency = 0
					if b[3] then
						b[1].Size = Vector3.new(0.75, b[3], b[3])
					end
				end
			end, "uncinetto giro")
		end
		G.after(0.7, function()
			S.say(body[1][1], "AMIGURUMI!", c, 0.8)
			S.fade(hook, 0.2)
		end, "uncinetto nome")
		local function hop(t0, big)
			G.after(t0, function()
				if not (u.alive and body[1][1].Parent) then
					return
				end
				local T = S.ground(e.alive and G.pos(e) or pos)
				local from = pos
				S.warn(T, big and 3.6 or 2.8, 0.6, c)
				S.anim(0.6, function(a)
					pos = from:Lerp(T, a) + UP * (7 * 4 * a * (1 - a))
					st.spin = st.spin + 0.2
				end, function()
					pos = T
					if not u.alive then
						return
					end
					S.show("label", T + UP * 5, { tx = "PUF!", c = c, size = 0.9 })
					S.fx("poof", { c = cY, pos = T + UP, r = 2.5 })
					S.hit(u, T, 2.8, 3 * k, { knock = 8, fx = item.fx, bag = w })
				end)
			end, "uncinetto salto")
		end
		hop(0.8, false)
		hop(1.5, false)
		G.after(2.2, function()
			if not (u.alive and body[1][1].Parent) then
				return
			end
			local T = pos
			S.warn(T, 3.6, 0.6, c)
			S.say(T + UP * 6, "SI SFILA...", c, 0.6)
			S.anim(0.6, function(a)
				st.spin = st.spin + 0.5
				st.sc = 1 - 0.7 * a
			end, function()
				for i = 1, #body do
					S.fade(body[i][1], 0.2)
				end
				for j = 1, 3 do
					S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.6, 3.6), color = cY, mat = "Fabric", transp = 0.2, life = 1.3, cf = CFrame.new(T + UP * (j * 1.3)) * CFrame.Angles(0, 0, math.pi / 2) })
				end
				if not u.alive then
					return
				end
				S.show("label", T + UP * 6, { tx = "UNCINETTATO!", c = c, size = 1.2 })
				local _, list = S.hit(u, T, 3.6, 5 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2, 1, u)
				end
			end)
		end, "uncinetto sfila")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.amiBusy or 0) then
				return
			end
			crochet(ps, item, w)
		end,
	}
end
