-- SCUDO A SPECCHIO (stella H, shield): la bolla che rimanda indietro i colpi resta. In piu' dallo scudo
-- si staccano tre specchi rotondi che si piantano a triangolo attorno al nemico piu' vicino. Fra loro si
-- disegna un triangolo di luce sottile (l'avviso, con il cerchio a terra), poi dallo scudo parte un raggio
-- che rimbalza da uno specchio all'altro: "PING!", "PANG!", "PONG!", due giri sempre piu' veloci che
-- tagliano il triangolo. Al terzo rimbalzo dell'ultimo giro gli specchi si incrinano e cadono: "CRIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(215, 235, 255)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local WORDS = { "PING!", "PANG!", "PONG!" }

	local function bounce(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[3] or GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 6
		local pts, mirrors, guides = {}, {}, {}
		for i = 1, 3 do
			local a = math.pi + (i - 1) * math.pi * 2 / 3
			pts[i] = P + (d * math.cos(a) + side * math.sin(a)) * R + UP * 2.5
			local m = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.2, 3.2), color = GLASS, mat = "Glass", transp = 0.1, life = 3 })
			m.Reflectance = 0.6
			mirrors[i] = m
			S.fly(m, u.root.Position + UP * 2, pts[i], 0.45, 4)
		end
		S.say(u.model, "SPECCHI IN POSIZIONE!", c, 0.7)
		G.after(0.45, function()
			if not u.alive then
				return
			end
			for i = 1, 3 do
				local a, b = pts[i], pts[(i % 3) + 1]
				if mirrors[i].Parent then
					mirrors[i].CFrame = CFrame.lookAt(a, Vector3.new(P.X, a.Y, P.Z)) * CFrame.Angles(0, math.pi / 2, 0)
				end
				guides[i] = S.part({ size = Vector3.new(0.12, 0.12, (b - a).Magnitude), color = c, neon = true, transp = 0.5, life = 0.8,
					cf = CFrame.lookAt((a + b) / 2, b) })
			end
			S.warn(P, R * 0.6, 0.8, c)
		end, "specchio")
		-- il raggio rimbalza: due giri, il secondo piu' veloce
		G.after(1.25, function()
			if not u.alive then
				return
			end
			local dot = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, life = 2 })
			S.fx("line", { c = c, from = u.root.Position + UP * 2, to = pts[1], w = 0.3 })
			local step = 0
			local seens = { {}, {} }
			local function leg()
				step = step + 1
				local lap = (step <= 3) and 1 or 2
				local a, b = pts[((step - 1) % 3) + 1], pts[(step % 3) + 1]
				local seen = seens[lap]
				local last = a
				S.anim(lap == 1 and 0.22 or 0.14, function(t)
					local p = a:Lerp(b, t)
					if dot.Parent then
						dot.CFrame = CFrame.new(p)
					end
					if u.alive then
						S.sweep(u, last, p, 2.6, 5 * k, { knock = 12, fx = item.fx, bag = bag }, seen)
					end
					last = p
				end, function()
					S.fx("line", { c = c, from = a, to = b, w = 0.25 })
					S.show("label", b + UP * 2, { tx = WORDS[((step - 1) % 3) + 1], c = GLASS, size = 0.7 + lap * 0.15 })
					if step < 6 then
						leg()
						return
					end
					S.remove(dot)
					S.show("label", P + UP * 6, { tx = "CRIC!", c = GLASS, size = 1.1 })
					S.show("sparkle", P + UP * 3, { c = GLASS, n = 14 })
					for i = 1, 3 do
						local m = mirrors[i]
						if m.Parent then
							S.fly(m, m.Position, S.ground(m.Position) + UP * 0.3, 0.35, 0.5, function()
								S.fade(m, 0.3)
							end, 1)
						end
					end
				end)
			end
			leg()
		end, "specchio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bounce(ps, item)
		end,
	}
end
