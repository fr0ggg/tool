-- GOCCIA (stella T, transform): diventi una goccia d'acqua e scivoli via da tutto, come sempre. In piu'
-- sotto il nemico compare una lastra di pietra e, sopra, una foglia con appesa una GOCCIOLINA con gli occhi.
-- Si gonfia e si allunga, "PESO... PESO...", e cade: "PLIC!". Poi un'altra: "PLOC!", e sulla pietra si
-- aprono le crepe (il cerchio e' l'avviso). Come dice il proverbio, la goccia scava la pietra: la terza,
-- grossa e decisa, "GOCCIA DOPO GOCCIA...", spacca la lastra in quattro e il nemico salta in aria: "CRAAAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 190, 255)
	local LEAF = Color3.fromRGB(80, 170, 80)
	local ROCK = Color3.fromRGB(130, 128, 125)
	local DARK = Color3.fromRGB(40, 40, 45)
	local DROPS = { { 0.6, "PLIC!", 2, 0.8 }, { 1.15, "PLOC!", 3, 1 }, { 1.8, "CRAAAC!", 9, 1.6 } }

	local function drip(ps, item)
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
		local cW = item.colors[1] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 2.6
		local T = P + UP * 11
		local slab = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6.4, 6.4), color = ROCK, mat = "Slate", life = L, cf = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2) })
		local leaf = S.part({ size = Vector3.new(2.6, 0.15, 1.4), color = LEAF, mat = "Grass", life = L, cf = CFrame.lookAt(T + UP * 0.3 + d * 0.8, T + UP * 0.1 - d) })
		local stem = S.part({ size = Vector3.new(0.15, 0.15, 3), color = LEAF, life = L, cf = CFrame.lookAt(T + UP * 0.6 + d * 2.6, T + UP * 0.6 + d * 5) })
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cW, mat = "Glass", transp = 0.15, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.25, 0.35, 0.25), color = DARK, life = L })
		end
		local cracks = {}
		-- s = grandezza della goccia, stretch = quanto si allunga, y = quanto e' scesa
		local st = { s = 0.4, stretch = 1, y = 0 }
		S.loop(function()
			if not drop.Parent then
				return false
			end
			local Q = T - UP * (0.2 + st.s * st.stretch * 0.5 + st.y)
			drop.Size = Vector3.new(st.s, st.s * st.stretch, st.s)
			drop.CFrame = CFrame.new(Q)
			eyes[1].CFrame = CFrame.new(Q - d * st.s * 0.45 + sd * st.s * 0.2 + UP * st.s * 0.1)
			eyes[2].CFrame = CFrame.new(Q - d * st.s * 0.45 - sd * st.s * 0.2 + UP * st.s * 0.1)
			return u.alive
		end, L)
		S.warn(P, 3.2, 1.8, c)
		S.say(drop, "PESO... PESO...", cW, 0.5)
		for i = 1, #DROPS do
			local dd = DROPS[i]
			local grow = (i == 3) and 0.35 or 0.25
			local t0 = dd[1] - grow - 0.22
			G.after(math.max(0.01, t0), function()
				st.y = 0
				st.stretch = 1
				S.anim(grow, function(a)
					st.s = 0.4 + (dd[4] - 0.4) * a
					st.stretch = 1 + 0.5 * a
				end)
				if i == 3 then
					S.say(P + UP * 13, "GOCCIA DOPO GOCCIA...", cW, 0.6)
					S.warn(P, 3.5, 0.75, c)
				end
			end, "goccia gonfia")
			G.after(dd[1] - 0.22, function()
				S.anim(0.22, function(a)
					st.y = 10 * a * a
					st.stretch = 1.5 + 0.3 * a
				end)
			end, "goccia cade")
			G.after(dd[1], function()
				if not u.alive then
					return
				end
				st.s = 0.01
				S.show("label", P + UP * (4 + i), { tx = dd[2], c = (i == 3) and ROCK or cW, size = 0.7 + i * 0.2 })
				S.show("ring", P + UP * 0.6, { c = cW, r = 1.5 + i })
				if i < 3 then
					cracks[i] = S.part({ size = Vector3.new(0.15, 0.1, 5.5), color = DARK, life = L - dd[1], cf = CFrame.new(P + UP * 0.56) * CFrame.Angles(0, i * 1.2, 0) })
					S.hit(u, P, 3.2, dd[3] * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
				else
					S.remove(slab)
					for j = 1, 2 do
						S.remove(cracks[j])
					end
					for j = 1, 4 do
						local a = j * math.pi / 2 + 0.4
						local o = Vector3.new(math.cos(a), 0, math.sin(a))
						local ch = S.part({ size = Vector3.new(2.4, 0.6, 2.4), color = ROCK, mat = "Slate", life = 0.9 })
						S.fly(ch, P + o * 1.6 + UP * 0.3, S.ground(P + o * 6) + UP * 0.3, 0.6, 4, nil, 2)
						S.fade(ch, 0.7)
					end
					S.fx("crater", { pos = P, r = 3 })
					S.show("smoke", P + UP, { c = cW, n = 6 })
					S.hit(u, P, 3.5, dd[3] * k, { knock = 8, up = 26, stun = 0.4, fx = item.fx, bag = bag })
					S.fade(leaf, 0.4)
					S.fade(stem, 0.4)
					S.fade(eyes[1], 0.2)
					S.fade(eyes[2], 0.2)
					S.fade(drop, 0.2)
				end
			end, "goccia arriva")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				drip(ps, item)
			end, "goccia")
		end,
	}
end
