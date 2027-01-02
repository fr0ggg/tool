-- MIRTILLO (stella R, shoot): i pallini blu che macchiano e non fanno vedere niente restano. Al primo colpo e
-- poi ogni cinque, sopra il nemico resta sospeso un MIRTILLO gigante con la sua coroncina. Arriva un MERLO
-- goloso che gli gira attorno ("CIP CIP!") e scende in picchiata per beccarlo: ogni picchiata ha il suo cerchio
-- d'avviso e sfiora il nemico. Due volte sbaglia ("MANCATO!"), alla terza il becco lo buca: "SPLOSH!", tutto blu.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 80, 190)
	local DARK = Color3.fromRGB(30, 30, 90)
	local BIRD = Color3.fromRGB(25, 25, 30)
	local BEAK = Color3.fromRGB(255, 170, 30)
	local ARMS = 5

	local function blackbird(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.merloT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local L = 3.3
		local berry = S.part({ shape = "Ball", size = Vector3.new(3.6, 3.6, 3.6), color = cB, life = L })
		local crown = {}
		for i = 1, ARMS do
			crown[i] = S.part({ size = Vector3.new(0.45, 0.45, 0.9), color = cD, life = L })
		end
		local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.2, 2.2), color = BIRD, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = BIRD, life = L })
		local beak = S.part({ size = Vector3.new(0.3, 0.3, 0.9), color = BEAK, life = L })
		local wl = S.part({ size = Vector3.new(2, 0.15, 1.1), color = BIRD, life = L })
		local wr = S.part({ size = Vector3.new(2, 0.15, 1.1), color = BIRD, life = L })
		-- by = quota del mirtillo, bird = posizione del merlo (nil = gira in tondo), ang = giro in cielo
		local st = { by = 8, wob = 0, bird = nil, ang = 0, prev = P + UP * 12 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			if berry.Parent then
				local bc = CFrame.new(P + UP * st.by) * CFrame.Angles(math.sin(t * 20) * st.wob, t, 0)
				berry.CFrame = bc
				for i = 1, ARMS do
					local a = i * math.pi * 2 / ARMS
					crown[i].CFrame = bc * CFrame.new(math.cos(a) * 0.5, 1.8, math.sin(a) * 0.5) * CFrame.Angles(0, -a, 0) * CFrame.Angles(0.5, 0, 0)
				end
			end
			st.ang = st.ang + dt * 2.5
			local pos = st.bird or (P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 8 + UP * 12)
			local v = pos - st.prev
			if v.Magnitude < 0.01 then
				v = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
			end
			st.prev = pos
			local cf = CFrame.lookAt(pos, pos + v)
			local flap = math.sin(t * 22) * 0.7
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 0.4, -1.2)
			beak.CFrame = cf * CFrame.new(0, 0.3, -1.9)
			wl.CFrame = cf * CFrame.new(-0.6, 0.2, 0) * CFrame.Angles(0, 0, flap) * CFrame.new(-1, 0, 0)
			wr.CFrame = cf * CFrame.new(0.6, 0.2, 0) * CFrame.Angles(0, 0, -flap) * CFrame.new(1, 0, 0)
			return u.alive
		end, L)
		S.say(P + UP * 14, "CIP CIP!", BEAK, 0.7)
		local DIVES = { { 1.0, "MANCATO!", 3 }, { 1.75, "MANCATO DI NUOVO!", 3 }, { 2.5, nil, 7 } }
		for i = 1, #DIVES do
			local tHit, txt, dmg = DIVES[i][1], DIVES[i][2], DIVES[i][3]
			local last = i == #DIVES
			S.seq({
				{ tHit - 0.65, function()
					S.warn(P, last and 4.5 or 3.5, 0.65, c)
				end },
				{ tHit - 0.3, function()
					local from = body.Position
					local low = P + UP * 2.5
					S.anim(0.6, function(a)
						local q
						if a < 0.5 then
							q = from:Lerp(low, a * 2)
						else
							q = low:Lerp(P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * 8 + UP * 12, (a - 0.5) * 2)
						end
						st.bird = q
					end, function()
						st.bird = nil
					end)
				end },
				{ tHit, function()
					if not u.alive then
						return
					end
					if not last then
						st.wob = 0.4
						st.by = st.by - 2
						S.say(P + UP * (st.by + 3), txt, BEAK, 0.5)
						S.hit(u, P, 3.5, dmg * k, { knock = 8, fx = item.fx, bag = bag })
						return
					end
					S.fx("pop", { c = cB, pos = P + UP * st.by, r = 5 })
					S.show("label", P + UP * 7, { tx = "SPLOSH!", c = cB, size = 1.4 })
					S.show("smoke", P + UP * 2, { c = cB, c2 = cD, n = 10 })
					S.remove(berry)
					for j = 1, ARMS do
						S.remove(crown[j])
					end
					local _, list = S.hit(u, P, 4.5, dmg * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
					for j = 1, #list do
						S.show("tint", list[j].u, { c = cB, dur = 1.2 })
					end
				end },
			})
		end
		G.after(2.95, function()
			if body.Parent then
				S.say(body, "CHE BUONO!", BEAK, 0.5)
				for _, p in ipairs({ body, head, beak, wl, wr }) do
					S.fade(p, 0.3)
				end
			end
		end, "mirtillo merlo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.merloT or 0) then
				return
			end
			blackbird(ps, item, w)
		end,
	}
end
