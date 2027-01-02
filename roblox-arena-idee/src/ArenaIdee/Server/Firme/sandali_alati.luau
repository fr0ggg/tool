-- SANDALI ALATI (stella H, mossa): scatti velocissimo come sempre, con due alette d'oro che sbattono
-- alle caviglie. Lungo la strada pero' perdi una fila di piume dorate che restano sospese a mezz'aria,
-- tremolanti. Poi le piume si girano di punta verso il nemico (cerchio d'avviso) e "FRRRUSH!":
-- sfrecciano su di lui una dopo l'altra come frecce, e l'ultima lo fa girare su se stesso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local WHITE = Color3.fromRGB(250, 248, 240)

	local function wings(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local n = math.clamp(math.floor(6 * math.clamp(item.size or 1, 0.8, 1.4) + 0.5), 5, 8)
		-- alette alle caviglie che sbattono durante lo scatto
		local wl = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.8, 1.4), color = WHITE, life = 0.8 })
		local wr = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.8, 1.4), color = WHITE, life = 0.8 })
		S.loop(function(dt, t)
			if not (u.alive and u.root and wl.Parent) then
				return false
			end
			local cf = u.root.CFrame
			local flap = math.sin(t * 40) * 0.6
			wl.CFrame = cf * CFrame.new(-0.7, -2.4, 0.4) * CFrame.Angles(0, -0.5 - flap, 0) * CFrame.new(0, 0, 0.6)
			wr.CFrame = cf * CFrame.new(0.7, -2.4, 0.4) * CFrame.Angles(0, 0.5 + flap, 0) * CFrame.new(0, 0, 0.6)
			return t < 0.75
		end, 0.8)
		S.say(u.model, "FIUUU!", c, 0.5)
		-- una piuma ogni pochi centesimi lungo la strada
		local feathers = {}
		for i = 1, n do
			G.after((i - 1) * 0.08, function()
				if not (u.alive and u.root) then
					return
				end
				local off = Vector3.new(math.random() * 2 - 1, 1.5 + math.random() * 1.5, math.random() * 2 - 1)
				local f = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.6, 1.8), color = (i % 2 == 0) and WHITE or c, neon = (i % 2 == 1), cf = CFrame.new(G.pos(u) + off) * CFrame.Angles(0, math.random() * 6, 0), life = 2.8 })
				feathers[i] = { p = f, home = f.Position, ph = math.random() * 6 }
			end, "sandali")
		end
		local st = { aim = nil }
		S.loop(function(dt, t)
			for i = 1, n do
				local f = feathers[i]
				if f and f.p.Parent and not f.gone then
					local pos = f.home + UP * math.sin(t * 6 + f.ph) * 0.2
					if st.aim then
						f.p.CFrame = CFrame.lookAt(pos, st.aim + UP)
					else
						f.p.CFrame = CFrame.new(pos) * CFrame.Angles(math.sin(t * 9 + f.ph) * 0.3, t + f.ph, 0)
					end
				end
			end
			return t < 2.6
		end, 2.7)
		S.seq({
			-- le piume puntano il nemico
			{ 0.85, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				st.aim = P
				S.warn(P, 3.2, 0.65, c)
				S.show("glyphs", P + UP * 4, { tx = "!", mode = "burst", n = 3, c = c })
			end },
			{ 1.5, function()
				if not (u.alive and st.aim) then
					return
				end
				local P = st.aim
				S.show("label", P + UP * 6, { tx = "FRRRUSH!", c = c, size = 1 })
				for i = 1, n do
					G.after((i - 1) * 0.1, function()
						local f = feathers[i]
						if not (f and f.p.Parent and u.alive) then
							return
						end
						f.gone = true
						S.fly(f.p, f.p.Position, P + UP * 1.2, 0.18, 0, function()
							S.remove(f.p)
							if not u.alive then
								return
							end
							S.fx("pop", { pos = P + UP, r = 1.5, c = c })
							local last = (i == n)
							S.hit(u, P, 3.2, (last and 4 or 1.5) * k, { knock = last and 30 or 3, fx = item.fx, bag = bag })
							if last then
								S.show("label", P + UP * 5, { tx = "PLIN!", c = WHITE, size = 0.8 })
								local list = S.targets(u.team, P, 3.2)
								for j = 1, #(list or {}) do
									S.status(list[j].u, "confuse", 1.2)
								end
							end
						end)
					end, "sandali")
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wings(ps, item)
		end,
	}
end
