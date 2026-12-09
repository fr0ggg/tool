-- PALLINE DA GIOCOLIERE (stella M, shoot): le tre palline a parabola restano. Al primo tiro e poi ogni
-- ottavo, dietro al nemico spuntano due GUANTI BIANCHI volanti: il tuo compagno di numero! "A TE!": vi
-- passate le palline avanti e indietro, e i loro archi colorati gli passano sopra la testa come un ponte
-- (il cerchio a terra si accende). Poi i guanti sbagliano la presa: "OPS!", le palline gli piovono in testa
-- una dopo l'altra, "TOC! TOC! TOC!", e lui resta confuso. I guanti si scusano e spariscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOVE = Color3.fromRGB(250, 250, 250)

	local function pass(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cols = {
			item.colors[1] or Color3.fromRGB(230, 50, 50),
			item.colors[2] or Color3.fromRGB(250, 210, 40),
			item.colors[3] or Color3.fromRGB(50, 110, 230),
		}
		local c = G.fxColor(item.fx, cols[2])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + d * 6 + UP * 3.5
		local L = 3
		local gloves = {}
		for i = 1, 2 do
			local g = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.3), color = GLOVE, life = L })
			local cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = GLOVE, life = L })
			gloves[i] = { g = g, cuff = cuff, sx = (i == 1) and -1 or 1 }
		end
		local balls = {}
		for i = 1, 3 do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cols[i], life = L })
		end
		local st = { drop = false, wave = 0 }
		S.loop(function(dt, t)
			if not gloves[1].g.Parent then
				return false
			end
			local H = G.pos(u) + d * 1.5 + UP * 2.5
			for i = 1, 2 do
				local gl = gloves[i]
				local bob = math.sin(t * 8 + i * 2) * 0.25 + st.wave * math.sin(t * 18) * 0.6
				local p = Q + side * gl.sx * 1.2 + UP * bob
				gl.g.CFrame = CFrame.new(p)
				gl.cuff.CFrame = CFrame.lookAt(p + d * 0.7, p + d * 2) * CFrame.Angles(0, math.pi / 2, 0)
			end
			if not st.drop then
				for i = 1, 3 do
					local s = t * 1.6 + (i - 1) / 3
					local leg = math.floor(s)
					local f = s - leg
					local a, b = H, Q
					if leg % 2 == 1 then
						a, b = Q, H
					end
					if balls[i].Parent then
						balls[i].CFrame = CFrame.new(a:Lerp(b, f) + UP * (9 * 4 * f * (1 - f)))
					end
				end
			end
			return t < L - 0.1
		end, L)
		S.say(u.model, "A TE!", cols[1], 0.6)
		G.after(0.6, function()
			S.say(gloves[1].g, "A TE!", GLOVE, 0.6)
		end, "giocoliere a te")
		S.warn(P, 4, 1.6, c)
		G.after(1.3, function()
			st.drop = true
			st.wave = 1
			S.say(gloves[2].g, "OPS!", GLOVE, 0.8)
			for i = 1, 3 do
				local b = balls[i]
				local off = side * (i - 2) * 1.1
				S.fly(b, b.Position, P + off + UP * 0.6, 0.25 + i * 0.08, 0.5, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (4 + i), { tx = "TOC!", c = cols[i], size = 0.8 + i * 0.15 })
					local _, list = S.hit(u, P, 4, 3 * k, { knock = 5, fx = item.fx, bag = w })
					if i == 3 then
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 1.4, 1, u)
						end
					end
					S.fly(b, b.Position, P + off * 3 - d * 2 + UP * 0.6, 0.45, 2.5, function()
						S.fade(b, 0.25)
					end)
				end)
			end
		end, "giocoliere ops")
		G.after(2.2, function()
			S.say(gloves[1].g, "SCUSA!", GLOVE, 0.5)
			for i = 1, 2 do
				S.fade(gloves[i].g, 0.4)
				S.fade(gloves[i].cuff, 0.4)
			end
		end, "giocoliere via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 then
				return
			end
			pass(ps, item, w)
		end,
	}
end
