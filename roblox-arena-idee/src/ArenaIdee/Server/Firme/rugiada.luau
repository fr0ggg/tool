-- RUGIADA (stella I, buff): il sorso di vita e il passo leggero restano. In piu' sopra il nemico spunta
-- una FOGLIA gigante piegata in giu': quattro gocce di rugiada scivolano lungo la foglia, "PLIC... PLIC...",
-- e si uniscono sulla punta in una goccia enorme che dondola (il cerchio e' l'avviso). Poi "PLOF!": la
-- goccia gli cade in testa e lo inzuppa, e tre goccioline volano da te per un altro sorso di vita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(90, 190, 80)
	local DEW = Color3.fromRGB(170, 230, 255)

	local function dew(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or DEW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local rot = CFrame.lookAt(Vector3.new(0, 0, 0), d) * CFrame.Angles(-0.5, 0, 0)
		local tipOff = (rot * CFrame.new(0, 0, -4)).Position
		local L = rot + (P + UP * 7 - tipOff)
		local leaf = S.part({ size = Vector3.new(0.4, 0.2, 0.8), color = item.colors[2] or LEAF, mat = "Grass", life = 2.6, cf = L })
		local rib = S.part({ size = Vector3.new(0.2, 0.25, 0.8), color = Color3.fromRGB(60, 140, 50), life = 2.6, cf = L })
		S.anim(0.35, function(a)
			local s = S.ease.back(a)
			if leaf.Parent then
				leaf.Size = Vector3.new(4.5 * s, 0.2, 8.5 * s)
				rib.Size = Vector3.new(0.2, 0.25, 8.5 * s)
			end
		end)
		S.say(u.model, "UN PO' DI FRESCO!", c, 0.7)
		S.warn(P, 3.6, 1.5, c)
		-- le gocce scivolano verso la punta e la goccia grossa si gonfia
		local drops = {}
		for i = 1, 4 do
			local x = (i % 2 == 0) and 1.1 or -1.1
			local z0 = 3.5 - (i - 1) * 0.7
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, mat = "Glass", transp = 0.25, life = 1.6, cf = L * CFrame.new(x, 0.4, z0) })
			G.after(0.35 + (i - 1) * 0.2, function()
				local from = drops[i].CFrame
				S.anim(0.5, function(a)
					if drops[i].Parent then
						drops[i].CFrame = L * CFrame.new(x * (1 - a), 0.4, z0 + (-4 - z0) * a)
					end
				end, function()
					S.remove(drops[i])
				end)
				if i % 2 == 1 then
					S.say(L * CFrame.new(0, 1.5, 0), "PLIC...", c, 0.35)
				end
			end, "rugiada")
		end
		local tip = P + UP * 6.4
		local big = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, mat = "Glass", transp = 0.2, life = 2.4, cf = CFrame.new(tip) })
		S.anim(1.2, function(a)
			if big.Parent then
				local s = 0.5 + 2.3 * a
				big.Size = Vector3.new(s, s * 1.1, s)
				big.CFrame = CFrame.new(tip - UP * (s / 2) + d * (math.sin(a * 18) * 0.15))
			end
		end)
		G.after(1.6, function()
			if not big.Parent then
				return
			end
			local from = big.Position
			S.anim(0.22, function(a)
				if big.Parent then
					big.CFrame = CFrame.new(from:Lerp(P + UP * 1.2, a * a))
				end
			end, function()
				S.remove(big)
				S.fade(leaf, 0.5)
				S.fade(rib, 0.5)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PLOF!", c = c, size = 1.3 })
				S.show("ring", P + UP * 0.2, { c = c, r = 4, dur = 0.4 })
				S.show("props", P + UP, { c = c, n = 10, mode = "ball", size = 0.4 })
				S.hit(u, P, 3.6, 7 * k, { knock = 6, up = 8, slow = 1.5, fx = item.fx, bag = bag })
				for i = 1, 3 do
					local g = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 1, cf = CFrame.new(P + UP) })
					S.fly(g, P + UP * 1.5, G.pos(u), 0.5 + i * 0.08, 4, function()
						S.remove(g)
					end)
				end
				G.after(0.6, function()
					if u.alive then
						G.heal(u, 6, u)
						S.say(u.model, "GLU GLU!", c, 0.5)
					end
				end, "rugiada")
			end)
		end, "rugiada")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				dew(ps, item)
			end, "rugiada")
		end,
	}
end
