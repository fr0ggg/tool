-- KUSARIGAMA (stella J, melee): i colpi di falce a catena restano. Al primo colpo e poi ogni quattro la
-- falce vola oltre il nemico e si pianta da una parte, il peso dall'altra: la catena fra loro diventa una
-- CORDA PER SALTARE che gira da sola attorno a lui. "SALTA!": a ogni giro la catena striscia a terra
-- (il cerchio e' l'avviso), "UNO!", "DUE!"... e al terzo giro "INCIAMPATO!", lo fa ruzzolare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(120, 125, 135)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local WOOD = Color3.fromRGB(125, 85, 50)
	local LINKS = 9
	local TURN = 0.75
	local WORDS = { "UNO!", "DUE!", "INCIAMPATO!" }

	local function rope(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or IRON
		local c = G.fxColor(item.fx, item.colors[2] or STEEL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A, B = P + side * 5.5, P - side * 5.5
		local hand = G.pos(u) + UP * 1.5
		local life = 3.4
		local blade = S.part({ shape = "Wedge", size = Vector3.new(0.3, 2.2, 1.4), color = c, mat = "Metal", life = life })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.35, 0.35), color = item.colors[3] or WOOD, mat = "Wood", life = life })
		local weight = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c1, mat = "Metal", life = life })
		S.fly(blade, hand, A + UP * 1.1, 0.35, 5, nil, 2)
		S.fly(weight, hand, B + UP * 0.65, 0.35, 5)
		local links = {}
		for i = 1, LINKS do
			links[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c1, mat = "Metal", transp = 1, life = life })
		end
		local st = { th = 0, on = false, amp = 3.2, done = 0 }
		S.say(u.model, "SALTA!", c, 0.8)
		G.after(0.35, function()
			if not (u.alive and blade.Parent) then
				return
			end
			S.fx("spikes", { c = c, pos = A, r = 1 })
			blade.CFrame = CFrame.lookAt(A + UP * 1.1, A + UP * 1.1 + d) * CFrame.Angles(math.pi, 0, 0)
			grip.CFrame = CFrame.new(A + UP * 2.6) * CFrame.Angles(0, 0, math.pi / 2)
			S.warn(P, 3.5, 2.4, c)
			for i = 1, LINKS do
				links[i].Transparency = 0
			end
			st.on = true
		end, "kusarigama")
		local seq = 0
		S.loop(function(dt, t)
			if not (links[1].Parent and u.alive) then
				return false
			end
			if not st.on then
				return true
			end
			local prev = st.th
			if t > 0.6 then
				st.th = st.th + dt * math.pi * 2 / TURN
			end
			for i = 1, LINKS do
				local s = i / (LINKS + 1)
				local bow = math.sin(math.pi * s) * st.amp
				local p = A:Lerp(B, s) + UP * 3.4 + (UP * math.cos(st.th) + d * math.sin(st.th)) * bow
				links[i].CFrame = CFrame.new(p)
			end
			-- la catena passa in basso: colpo
			local nb = math.floor((st.th - math.pi) / (math.pi * 2)) - math.floor((prev - math.pi) / (math.pi * 2))
			if nb > 0 and st.done < 3 then
				st.done = st.done + 1
				seq = st.done
				local last = seq == 3
				S.line(u, A + UP * 0.5, B + UP * 0.5, 1.6, (last and 8 or 4) * k, { up = last and 18 or 7, knock = last and 14 or 3, stun = last and 0.5 or nil, fx = item.fx, bag = w })
				S.show("label", P + UP * (5 + seq), { tx = WORDS[seq], c = c, size = 0.8 + seq * 0.2 })
				S.fx("thud", { pos = P, r = 3 })
				if last then
					st.on = false
					for i = 1, LINKS do
						S.fly(links[i], links[i].Position, G.pos(u) + UP * 1.5, 0.35, 2, function()
							S.remove(links[i])
						end)
					end
					S.fly(blade, blade.Position, G.pos(u) + UP * 1.5, 0.35, 3, function()
						S.remove(blade)
					end, 2)
					S.fly(weight, weight.Position, G.pos(u) + UP * 1.5, 0.35, 3, function()
						S.remove(weight)
					end)
					S.fade(grip, 0.3)
					return false
				end
			end
			return true
		end, life)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.cordaT or -10) < 3.5 then
				return
			end
			w.cordaT = G.now()
			rope(ps, item, w)
		end,
	}
end
