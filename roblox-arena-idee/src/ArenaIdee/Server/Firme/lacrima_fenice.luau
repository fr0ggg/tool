-- LACRIMA DI FENICE (stella H, potere): la lacrima ti fa rinascere poco a poco, come sempre. In piu'
-- scende piano dal cielo e ti si posa in testa accendendoti un'aureola di fiamma; poi ne scivola giu'
-- una goccia di fuoco dorato che rotola per terra fino al nemico, lasciando una scia di braci (cerchio
-- d'avviso). La' "SBOCCIA!": diventa un grande fiore di fiamme che brucia, e i petali tornano da te curandoti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAME = Color3.fromRGB(255, 120, 30)
	local GOLD = Color3.fromRGB(255, 210, 80)

	local function tear(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or FLAME)
		local gold = item.colors[3] or GOLD
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.3, 0.9), color = gold, neon = true, life = 2.2 })
		local halo = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.4, 2.4), color = c, neon = true, transp = 0.2, life = 3.6 })
		halo.Transparency = 1
		local st = {}
		-- la lacrima scende piano sulla testa
		S.anim(0.5, function(a)
			if u.alive and u.root and drop.Parent then
				drop.CFrame = CFrame.new(u.root.Position + UP * (3 + 10 * (1 - a)))
			end
		end, function()
			S.fx("pulse", { c = gold, pos = G.pos(u), r = 4 })
			halo.Transparency = 0.2
		end)
		S.say(u.model, "UNA LACRIMA...", gold, 0.6)
		S.loop(function(dt, t)
			if not (u.alive and u.root and halo.Parent) then
				return false
			end
			halo.CFrame = CFrame.new(u.root.Position + UP * (3.4 + math.sin(t * 5) * 0.15)) * CFrame.Angles(0, t * 3, math.pi / 2)
			return t < 3.5
		end, 3.6)
		S.seq({
			-- la goccia rotola fino al nemico
			{ 0.6, function()
				if not (u.alive and drop.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				st.P = P
				local A = S.ground(G.pos(u))
				S.warn(P, 4.5, 1.2, c)
				local nextEmber = 0
				S.anim(0.9, function(a)
					if not drop.Parent then
						return
					end
					local q = A:Lerp(P, a) + UP * (0.6 + math.abs(math.sin(a * 12)) * 0.6)
					drop.CFrame = CFrame.new(q)
					if a >= nextEmber then
						nextEmber = nextEmber + 0.13
						local em = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), cf = CFrame.new(S.ground(q) + UP * 0.3), color = c, neon = true, life = 1.5 })
						S.fade(em, 1.4)
					end
				end)
			end },
			-- SBOCCIA! il fiore di fuoco
			{ 1.5, function()
				S.remove(drop)
				if not (u.alive and st.P) then
					return
				end
				local P = st.P
				local petals = {}
				st.petals = petals
				for i = 1, 6 do
					petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.4, 3), color = (i % 2 == 0) and gold or c, neon = true, life = 2.2 })
				end
				S.anim(0.3, function(a)
					for i = 1, 6 do
						local ang = i * math.pi / 3
						local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local base = P + UP * 0.5 + d * 1.6 * a
						if petals[i].Parent then
							petals[i].CFrame = CFrame.lookAt(base, base + d) * CFrame.Angles(math.rad(80 - 60 * a), 0, 0) * CFrame.new(0, 0, -1.2)
						end
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SBOCCIA!", c = gold, size = 1.2 })
					S.fx("blast", { c = c, pos = P, r = 4.5 })
					S.hit(u, P, 4.5, 8 * k, { knock = 20, up = 8, burn = 2, fx = item.fx, bag = bag })
				end)
			end },
			-- i petali tornano da te e ti curano
			{ 2.4, function()
				local petals = st.petals or {}
				for i = 1, #petals do
					local p = petals[i]
					if p.Parent and u.alive then
						G.after(i * 0.08, function()
							if not (p.Parent and u.alive) then
								return
							end
							S.fly(p, p.Position, G.pos(u) + UP * 1.5, 0.5, 4, function()
								S.remove(p)
								if u.alive then
									G.heal(u, 2, u)
									S.fx("heal", { amt = 2, pos = G.pos(u) + UP * 3 })
								end
							end)
						end)
					end
				end
				S.say(u.model, "RINASCO!", gold, 0.7)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			tear(ps, item)
		end,
	}
end
