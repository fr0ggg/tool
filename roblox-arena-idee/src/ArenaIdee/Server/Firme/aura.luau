-- AURA (stella G, aura): l'aura dorata che protegge resta. In piu' fai il pieno di punti aura: sopra di te
-- schizzano fuori "+100 AURA", "+500 AURA", "+1000 AURA" mentre la barra si riempie, e attorno ai tuoi
-- piedi sei fiamme d'oro crescono a ogni scatto. Un grande cerchio dorato avvisa chi e' vicino, poi
-- "AURA INFINITA!": una colonna di luce ti cade addosso e un anello d'oro esplode verso fuori spingendo via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local LIGHT = Color3.fromRGB(255, 250, 210)

	local function farm(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local R = 15 * math.clamp(item.size or 1, 0.8, 1.4)
		local flames = {}
		for i = 1, 6 do
			flames[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.5, 0.6), color = c, neon = true, transp = 0.15, life = 2.2 })
		end
		local power = 0.3
		S.loop(function(dt, t)
			if not (flames[1].Parent and u.alive) or t > 2.1 then
				return false
			end
			local base = S.ground(G.pos(u))
			for i = 1, 6 do
				local a = i * math.pi / 3 + t * 2
				local h = power * (1.6 + math.sin(t * 14 + i * 1.7) * 0.4)
				local p = base + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2 + UP * (h / 2)
				flames[i].Size = Vector3.new(0.3, h, 0.7)
				flames[i].CFrame = CFrame.lookAt(p, p + Vector3.new(math.cos(a), 0, math.sin(a)))
			end
			return true
		end, 2.3)
		S.show("meter", u, { tx = "AURA", c = c, dur = 1.1 })
		local steps = { "+100 AURA", "+500 AURA", "+1000 AURA" }
		for i = 1, 3 do
			S.seq({ { (i - 1) * 0.35, function()
				if u.alive then
					power = 0.3 + i * 0.7
					S.show("label", G.pos(u) + UP * (4 + i), { tx = steps[i], c = c, size = 0.7 + i * 0.15 })
					S.show("sparkle", u, { c = LIGHT, n = 6 })
				end
			end } })
		end
		local center
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				-- la mira si blocca qui: il cerchio non segue il giocatore
				center = S.ground(G.pos(u))
				S.warn(center, R, 1, c)
			end },
			{ 1.3, function()
				if not (u.alive and center) then
					return
				end
				S.show("label", center + UP * 8, { tx = "AURA INFINITA!", c = c, size = 1.4 })
				S.show("spot", center, { c = LIGHT, r = 3, dur = 0.8 })
				S.fx("nova", { big = true, pos = center + UP, r = R, c = c })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2, 2), cf = CFrame.new(center + UP * 1.2) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.2, life = 0.6 })
				S.anim(0.35, function(a)
					if ring.Parent then
						local s = 2 + (R * 2 - 2) * S.ease.out(a)
						ring.Size = Vector3.new(0.4, s, s)
						ring.Transparency = 0.2 + 0.7 * a
					end
				end, function()
					S.remove(ring)
				end)
				S.hit(u, center, R, 10 * k, { knock = 60, up = 16, fx = item.fx, bag = bag })
				power = 2.6
			end },
			{ 1.8, function()
				for i = 1, 6 do
					S.fade(flames[i], 0.3)
				end
				if u.alive then
					S.show("confetti", u, { c = c, c2 = LIGHT, n = 16 })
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
			farm(ps, item)
		end,
	}
end
