-- CENTRIFUGATRICE (stella I, spinta): la spinta che sputa via frastornati resta. Al primo colpo e poi ogni
-- tre, accanto a te compare la centrifuga: il coperchio si apre, "CLAC!", e quattro PROVETTE colorate
-- saltano fuori e si mettono a girare in tondo attorno al nemico (cerchio = avviso), sempre piu' veloci:
-- "VRRRRR!". Poi "SPLASH!": schizzano via tutte insieme e lui gira come una trottola, frastornato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(225, 240, 245)
	local LIQ = { Color3.fromRGB(255, 80, 120), Color3.fromRGB(80, 220, 120), Color3.fromRGB(80, 160, 255), Color3.fromRGB(255, 200, 60) }

	local function spinTubes(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 120, 255))
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = S.ground(G.pos(u) + side * 3)
		local P = S.ground(G.pos(e))
		local R = 4
		local box = S.model(item, { height = 2.2 })
		S.remove(box, 2.6)
		S.place(box, S.face(M, d))
		local h = S.height(box)
		local lid = S.lid(box, { size = Vector3.new(1.8, 0.25, 1.8), pos = Vector3.new(0, h, 0), color = item.colors[2] or Color3.fromRGB(170, 170, 180) })
		lid:open(0.25, 120)
		S.say(box, "CLAC!", Color3.new(1, 1, 1), 0.6)
		local tubes = {}
		for i = 1, 4 do
			local g = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.5, 0.5), color = GLASS, mat = "Glass", transp = 0.4, life = 2.4 })
			local l = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = LIQ[i], neon = true, life = 2.4 })
			tubes[i] = { g = g, l = l }
		end
		local function putTube(tb, p, tilt)
			if tb.g.Parent then
				tb.g.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2 + tilt)
				tb.l.CFrame = CFrame.new(p - UP * 0.5)
			end
		end
		local start = M + UP * (h + 0.5)
		local function ring(i, ang)
			return P + UP * 2 + CFrame.Angles(0, ang + (i - 1) * math.pi / 2, 0):VectorToWorldSpace(side) * R
		end
		-- le provette saltano fuori e volano attorno al nemico
		S.anim(0.5, function(a)
			for i = 1, 4 do
				local to = ring(i, 0)
				putTube(tubes[i], start:Lerp(to, a) + UP * (5 * 4 * a * (1 - a)), a * 6)
			end
		end)
		G.after(0.5, function()
			if not u.alive then
				return
			end
			S.warn(P, R + 0.5, 1.1, c)
			S.show("meter", box, { tx = "GIRI", c = c, dur = 1 })
			S.say(box, "VRRRRR!", c, 1)
			local ang = 0
			S.anim(1.1, function(a, dt)
				ang = ang + dt * (2 + 16 * a)
				for i = 1, 4 do
					putTube(tubes[i], ring(i, ang), 0.6 * a)
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLASH!", c = LIQ[1], size = 1.2 })
				S.show("confetti", P + UP * 2, { c = LIQ[2], c2 = LIQ[3], n = 14 })
				local _, list = S.hit(u, P, R + 0.5, 8 * k, { knock = 40, up = 10, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, u)
				end
				for i = 1, 4 do
					local tb = tubes[i]
					if tb.g.Parent then
						local p = ring(i, ang)
						local out = P + (p - P - UP * 2).Unit * 9
						S.fly(tb.g, p, S.ground(out), 0.5, 3, nil, 2)
						S.fade(tb.g, 0.6)
						S.fade(tb.l, 0.3)
					end
				end
				lid:close(0.2)
			end)
		end, "centrifugatrice giri")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			spinTubes(ps, item, w)
		end,
	}
end
