-- PASSEGGINO (stella J, throw): lanci il passeggino che rotola sui nemici come sempre. Al primo lancio e
-- poi ogni terzo, un passeggino in piu' rotola da solo fino al nemico e frena davanti a lui. Dentro non
-- c'e' nessun bebe': la cappotta si apre di scatto e "CUCU'!" salta fuori un ORSETTO A MOLLA gigante,
-- che dondola e poi si abbatte sulla testa del nemico (cerchio d'avviso): "BOING!", tutto confuso. "HIHI!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEAR = Color3.fromRGB(170, 115, 70)
	local METAL = Color3.fromRGB(200, 200, 210)

	local function surprise(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local pink = item.colors[1] or Color3.fromRGB(255, 150, 190)
		local blue = item.colors[2] or Color3.fromRGB(150, 200, 255)
		local c = G.fxColor(item.fx, pink)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local stop = S.ground(P - d * 3.5)
		A = S.ground(A + d * 2)
		local pram = S.model(item, { height = 2.6 })
		S.remove(pram, 3.3)
		local hood = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = blue, mat = "Fabric", transp = 0.05, life = 3.2 })
		local spring = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = METAL, mat = "Metal", transp = 1, life = 3.2 })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = BEAR, mat = "Fabric", transp = 1, life = 3.2 })
		local ears = { S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = BEAR, mat = "Fabric", transp = 1, life = 3.2 }),
			S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = BEAR, mat = "Fabric", transp = 1, life = 3.2 }) }
		local st = { pos = A, open = 0, len = 0, lean = 0 }
		local side = Vector3.new(-d.Z, 0, d.X)
		S.loop(function(dt, t)
			if not (pram.Parent and hood.Parent) then
				return false
			end
			local g = st.pos
			S.place(pram, S.face(g, d))
			hood.CFrame = S.face(g + UP * 2.4 - d * 0.4, d) * CFrame.Angles(-st.open * 1.6, 0, 0) * CFrame.new(0, 0.3, 0)
			-- la molla e l'orsetto: si allunga e dondola in avanti
			local top = g + UP * 2.2
			local tip = top + (UP * math.cos(st.lean) + d * math.sin(st.lean)) * (0.5 + st.len)
			spring.Size = Vector3.new(math.max(0.2, (tip - top).Magnitude), 0.5, 0.5)
			spring.CFrame = CFrame.lookAt((top + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
			head.CFrame = CFrame.new(tip + UP * 0.6)
			ears[1].CFrame = CFrame.new(tip + UP * 1.4 + side * 0.7)
			ears[2].CFrame = CFrame.new(tip + UP * 1.4 - side * 0.7)
			return t < 3.2
		end, 3.3)
		-- rotola fino al nemico (la corsia e il cerchio sono l'avviso)
		local len = (stop - A).Magnitude
		S.part({ size = Vector3.new(2, 0.1, math.max(1, len)), cf = S.face(A + d * (len / 2) + UP * 0.07, d), color = c, neon = true, transp = 0.55, life = 0.8 })
		S.warn(P, 3.2, 1.4, c)
		S.anim(0.6, function(a)
			st.pos = A:Lerp(stop, S.ease.out(a)) + UP * (math.abs(math.sin(a * 20)) * 0.15)
		end)
		G.after(0.65, function()
			if not (u.alive and hood.Parent) then
				return
			end
			S.anim(0.15, function(a)
				st.open = a
			end)
			spring.Transparency = 0
			head.Transparency = 0
			ears[1].Transparency = 0
			ears[2].Transparency = 0
			S.say(head, "CUCU'!", pink, 0.6)
			S.anim(0.25, function(a)
				st.len = 4.5 * S.ease.back(a)
				st.lean = math.sin(a * math.pi * 2) * 0.3
			end)
		end, "passeggino cucu")
		G.after(1.15, function()
			if not (u.alive and head.Parent) then
				return
			end
			-- si abbatte in avanti sulla testa del nemico
			S.anim(0.25, function(a)
				st.lean = a * a * 1.25
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BOING!", c = c, size = 1.2 })
				S.show("glyphs", P + UP * 4, { tx = "?!", c = blue, n = 5, mode = "spin", dur = 1 })
				S.hit(u, P, 3.2, 8 * k, { knock = 12, stun = 0.4, fx = item.fx, bag = w })
				local list = G.targets(u.team, P, 3.2)
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, u)
				end
			end)
		end, "passeggino orsetto")
		G.after(1.9, function()
			if head.Parent then
				S.say(head, "HIHI!", blue, 0.6)
				S.anim(0.4, function(a)
					st.lean = 1.25 * (1 - a)
					st.len = 4.5 * (1 - a)
				end)
			end
		end, "passeggino risata")
		G.after(2.5, function()
			S.fade(hood, 0.4)
			S.fade(spring, 0.4)
			S.fade(head, 0.4)
			S.fade(ears[1], 0.4)
			S.fade(ears[2], 0.4)
			S.fade(pram, 0.4)
		end, "passeggino via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			surprise(ps, item, w)
		end,
	}
end
