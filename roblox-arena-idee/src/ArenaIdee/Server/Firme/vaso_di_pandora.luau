-- VASO DI PANDORA (stella H, bomba): il vaso di bronzo rotola accanto al nemico e il coperchio comincia
-- a sbatacchiare ("TOC TOC TOC"). Si stappa e ne escono quattro nuvolette scure col loro nome (GUAI!,
-- LITIGI!, RAFFREDDORE!, LUNEDI'!) che girano attorno al nemico e gli piombano addosso una alla volta,
-- ognuna col suo cerchio. Per ultima esce una lucina dorata, "SPERANZA!", che vola da te e ti cura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(170, 110, 50)
	local GLOOM = Color3.fromRGB(70, 40, 100)
	local HOPE = Color3.fromRGB(255, 230, 120)
	local NAMES = { "GUAI!", "LITIGI!", "RAFFREDDORE!", "LUNEDI'!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.8
			rec.expires = G.now() + 4.8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[3] or GLOOM)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local vase = S.model(item, { height = 3 * sz })
			S.remove(vase, 4.8)
			local V = S.ground(spot or (G.pos(u) + dir * 6))
			S.place(vase, S.face(V, dir))
			local lid = S.lid(vase, { size = Vector3.new(1.5, 0.35, 1.5) * sz, pos = Vector3.new(0, S.height(vase) + 0.1, 0), color = item.colors[2] or BRONZE, mat = "Metal" })
			local st = { center = V, wisps = {}, ang = 0 }
			local E
			local function foe()
				if not (E and E.alive) then
					E = S.enemy(u, 55)
				end
				return E
			end
			S.seq({
				-- rotola accanto al nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive and vase.Parent) then
						return
					end
					local e = foe()
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					local side = Vector3.new(-dir.Z, 0, dir.X)
					local to = S.ground(P + side * 3.5)
					st.center = P
					S.fly(vase, S.cf(vase).Position, to, 0.5, 4, nil, 2)
				end },
				{ 0.8, function()
					if vase.Parent then
						S.say(vase, "TOC TOC TOC", item.colors[2] or BRONZE, 0.6)
						for i = 0, 2 do
							G.after(i * 0.15, function() lid:open(0.07, 30) end)
							G.after(i * 0.15 + 0.08, function() lid:close(0.07) end)
						end
					end
				end },
				-- si stappa: escono i guai
				{ 1.25, function()
					if not (S.alive(rec) and u.alive and vase.Parent) then
						return
					end
					lid:open(0.25, 130)
					local top = S.cf(vase).Position + UP * (S.height(vase) + 0.5)
					S.show("smoke", top, { c = c, n = 8, r = 2 })
					for i = 1, 4 do
						local w = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.2, 1.4), cf = CFrame.new(top), color = c, mat = "ForceField", life = 3.4 })
						st.wisps[i] = w
						S.say(w, NAMES[i], Color3.fromRGB(200, 170, 255), 0.9)
					end
					S.loop(function(dt)
						if not S.alive(rec) then
							return false
						end
						st.ang = st.ang + dt * 3
						local e = foe()
						if e then
							st.center = S.ground(G.pos(e))
						end
						local any = false
						for i = 1, 4 do
							local w = st.wisps[i]
							if w and w.Parent and not st[i] then
								any = true
								local a = st.ang + i * math.pi / 2
								local goal = st.center + Vector3.new(math.cos(a) * 4, 4 + math.sin(st.ang * 2 + i) * 0.5, math.sin(a) * 4)
								w.CFrame = CFrame.new(w.Position:Lerp(goal, math.min(1, dt * 6)))
							end
						end
						return any
					end, 3.4)
				end },
			})
			-- una alla volta piombano sul nemico
			for i = 1, 4 do
				G.after(1.45 + (i - 1) * 0.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local w = st.wisps[i]
					local P = st.center
					S.warn(P, 3, 0.6, c)
					G.after(0.4, function()
						if not (w and w.Parent) then
							return
						end
						st[i] = true
						S.fly(w, w.Position, P + UP, 0.2, 1, function()
							S.remove(w)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("poof", { pos = P + UP, r = 3, c = c })
							S.show("label", P + UP * 5, { tx = NAMES[i], c = c, size = 0.8 })
							S.hit(u, P, 3, 4 * k, { knock = 10, fx = item.fx, bag = rec })
						end)
					end, "pandora")
				end, "pandora")
			end
			-- per ultima la speranza
			G.after(3.5, function()
				if not (S.alive(rec) and u.alive and vase.Parent) then
					return
				end
				local top = S.cf(vase).Position + UP * (S.height(vase) + 0.5)
				local h = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), cf = CFrame.new(top), color = HOPE, neon = true, life = 1.2 })
				S.say(h, "SPERANZA!", HOPE, 0.8)
				S.fly(h, top, G.pos(u) + UP * 2, 0.7, 5, function()
					S.remove(h)
					if u.alive then
						S.show("sparkle", u, { c = HOPE, n = 10 })
						G.heal(u, 8, u)
					end
				end)
				lid:close(0.3)
				S.fade(vase, 1)
				S.fade(lid.part, 1)
			end, "pandora")
		end,
	}
end
