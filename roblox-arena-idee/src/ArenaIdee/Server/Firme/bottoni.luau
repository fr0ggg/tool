-- BOTTONI (stella L, shoot): la raffica di bottoni resta. Alla prima raffica e poi ogni venti colpi ti
-- compare davanti un GILET vuoto che si gonfia da solo come un palloncino: i bottoni tremano, "CRIC...
-- CRAC...", mentre sotto il nemico si accende il cerchio. Poi saltano via uno dopo l'altro, "POP! POP!
-- POP!", dritti su di lui, e l'ultimo, il bottone gigante, gli arriva in fronte: "BONK!". Il gilet si sgonfia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(70, 110, 170)
	local HOLE = Color3.fromRGB(40, 30, 25)
	local NB = 4

	local function pop(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cV = item.colors[3] or CLOTH
		local cB = item.colors[1] or Color3.fromRGB(140, 90, 50)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 200, 150))
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local O = G.pos(u) + d * 3 + UP * 3.5
		local F = CFrame.lookAt(O, O - d)
		local T = 3.2
		local panels = {}
		for i = 1, 2 do
			panels[i] = S.part({ size = Vector3.new(1.8, 4.2, 0.6), color = cV, mat = "Fabric", life = T })
		end
		local buttons = {}
		for i = 1, NB do
			local s = (i == NB) and 1.5 or 0.9
			local b = S.part({ shape = "Cylinder", size = Vector3.new(0.3, s, s), color = cB, life = T })
			local h1 = S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = HOLE, life = T })
			local h2 = S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = HOLE, life = T })
			buttons[i] = { b = b, h = { h1, h2 }, y = 1.4 - (i - 1) * 0.95, free = false, s = s }
		end
		local st = { puff = 0, shake = 0, down = 0 }
		S.loop(function(dt, t)
			if not panels[1].Parent then
				return false
			end
			local cf = F * CFrame.new(0, -st.down, 0)
			local bulge = 1 + st.puff * 0.6
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				local p = panels[i]
				p.Size = Vector3.new(1.8 * bulge, 4.2, 0.6 + st.puff * 1.6)
				p.CFrame = cf * CFrame.new(sx * 0.9 * bulge, 0, 0) * CFrame.Angles(0, -sx * 0.25 * st.puff, 0)
			end
			local front = -(0.4 + st.puff * 1.0)
			for i = 1, NB do
				local bt = buttons[i]
				if not bt.free and bt.b.Parent then
					local j = math.sin(t * 50 + i) * 0.08 * st.shake
					local bc = cf * CFrame.new(j, bt.y, front) * CFrame.Angles(0, math.pi / 2, 0)
					bt.b.CFrame = bc
					bt.h[1].CFrame = bc * CFrame.new(0.16, 0, bt.s * 0.18)
					bt.h[2].CFrame = bc * CFrame.new(0.16, 0, -bt.s * 0.18)
				end
			end
			return t < T - 0.05
		end, T)
		S.anim(0.8, function(a)
			st.puff = S.ease.out(a)
			st.shake = a
		end)
		S.say(O + UP * 3.5, "CRIC... CRAC...", c, 0.8)
		local P = S.ground(G.pos(e))
		S.warn(P, 4, 1.0, c)
		for i = 1, NB do
			G.after(0.95 + (i - 1) * 0.15, function()
				local bt = buttons[i]
				if not (bt.b.Parent and u.alive) then
					return
				end
				bt.free = true
				local big = (i == NB)
				S.say(bt.b, big and "PING!" or "POP!", cB, 0.4)
				for _, h in ipairs(bt.h) do
					S.remove(h)
				end
				S.fly(bt.b, bt.b.Position, P + UP * 2, 0.22, big and 2 or 0.6, function()
					if not u.alive then
						return
					end
					if big then
						S.show("label", P + UP * 6, { tx = "BONK!", c = cB, size = 1.3 })
						S.hit(u, P, 4, 7 * k, { knock = 22, up = 8, stun = 0.4, fx = item.fx, bag = w })
					else
						S.show("props", P + UP * 2, { c = cB, n = 3, mode = "cyl" })
						S.hit(u, P, 4, 3 * k, { knock = 6, fx = item.fx, bag = w })
					end
					S.fade(bt.b, 0.3)
				end, 3)
			end, "bottoni pop")
		end
		G.after(1.9, function()
			S.say(O + UP * 2, "PFFF...", cV, 0.6)
			S.anim(0.7, function(a)
				st.puff = 1 - a
				st.shake = 0
				st.down = 3 * a * a
			end, function()
				for i = 1, 2 do
					if panels[i].Parent then
						S.fade(panels[i], 0.3)
					end
				end
			end)
		end, "bottoni sgonfia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 20 ~= 1 then
				return
			end
			pop(ps, item, w)
		end,
	}
end
