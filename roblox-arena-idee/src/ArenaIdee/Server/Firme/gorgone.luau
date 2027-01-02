-- GORGONE (stella H, raggio): lo sguardo che rallenta resta quello di sempre. Al primo colpo e poi ogni
-- tre, attorno al nemico spuntano dal terreno cinque serpenti di pietra che sibilano "SSSSS..." (cerchio
-- verde a terra). Gli occhi dei serpenti si accendono e lo fissano tutti insieme: chi e' nel cerchio
-- diventa una statua grigia ("PIETRA!") per un attimo, poi i serpenti scattano e lo mordono: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 135, 125)
	local EYE = Color3.fromRGB(120, 255, 120)

	local function stare(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or EYE)
		local P = S.ground(G.pos(e))
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		local N = 5
		S.say(u.model, "GUARDAMI...", c, 0.8)
		S.warn(P, R, 1.2, c)
		S.say(P + UP * 5, "SSSSS...", c, 0.9)
		local snakes = {}
		for i = 1, N do
			local a = i / N * math.pi * 2
			local base = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 0.5)
			local body = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = item.colors[2] or STONE, mat = "Slate", life = 2.6 })
			local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = item.colors[2] or STONE, mat = "Slate", life = 2.6 })
			local eye = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = STONE, life = 2.6 })
			snakes[i] = { base = base, body = body, head = head, eye = eye, h = 0, lean = 0 }
		end
		local function draw(s)
			if not s.body.Parent then
				return
			end
			local inward = G.flatDir(s.base, P)
			local top = s.base + UP * s.h + inward * (s.lean * R)
			s.body.Size = Vector3.new(math.max(0.2, (top - s.base).Magnitude), 1, 1)
			s.body.CFrame = CFrame.lookAt((s.base + top) / 2, top) * CFrame.Angles(0, math.pi / 2, 0)
			s.head.CFrame = CFrame.lookAt(top, P + UP * 2)
			s.eye.CFrame = s.head.CFrame * CFrame.new(0, 0.2, -0.6)
		end
		-- salgono ondeggiando
		S.anim(0.5, function(a)
			for i = 1, N do
				local s = snakes[i]
				s.h = 4 * S.ease.back(a)
				draw(s)
			end
		end)
		-- gli occhi si accendono e fissano: pietra
		G.after(0.7, function()
			if not u.alive then
				return
			end
			for i = 1, N do
				local s = snakes[i]
				if s.eye.Parent then
					s.eye.Color = c
					s.eye.Material = Enum.Material.Neon
					S.fx("line", { c = c, from = s.head.Position, to = P + UP * 2.5, w = 0.2 })
				end
			end
			local list = S.targets(u.team, P, R)
			for i = 1, #list do
				local t = list[i].u
				S.status(t, "freeze", 1, 1, u)
				S.show("tint", t, { c = STONE, dur = 1 })
				S.show("label", t, { tx = "PIETRA!", c = STONE, size = 0.9 })
			end
		end, "gorgone")
		-- lo scatto: si allungano verso il centro e mordono
		G.after(1.2, function()
			if not u.alive then
				return
			end
			S.anim(0.18, function(a)
				for i = 1, N do
					local s = snakes[i]
					s.lean = 0.85 * a
					s.h = 4 - 1.5 * a
					draw(s)
				end
			end, function()
				S.fx("bite", { pos = P + UP * 2 })
				S.show("props", P + UP * 2, { mode = "cube", c = STONE, n = 12, r = 4, size = 0.5 })
				S.show("label", P + UP * 6, { tx = "CRAC!", c = c, size = 1.1 })
				S.hit(u, P, R, 12 * k, { knock = 20, slow = 1.5, fx = item.fx, bag = w })
				for i = 1, N do
					local s = snakes[i]
					S.fade(s.body, 0.6)
					S.fade(s.head, 0.6)
					S.fade(s.eye, 0.6)
				end
			end)
		end, "gorgone")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			stare(ps, item, w)
		end,
	}
end
