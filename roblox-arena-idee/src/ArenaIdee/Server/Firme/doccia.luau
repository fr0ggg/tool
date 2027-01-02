-- DOCCIA (stella F, potere): la doccia che cura resta. In piu' sopra di te spunta il soffione e attorno
-- ti si chiude una tenda da doccia a strisce che gira piano: dentro canti a squarciagola ("LA LA LAAA",
-- note che salgono) e intanto ti curi. Poi arriva l'ACUTO: "LAAAAAA!!!", un anello azzurro si accende
-- largo attorno a te (l'avviso) e la tenda si spalanca di colpo: l'onda della voce spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 190, 255)
	local CHROME = Color3.fromRGB(200, 205, 215)
	local STRIPE = Color3.fromRGB(255, 170, 200)
	local LINES = { "LA LA LAAA", "DU-BI-DU", "OH YEAH~", "LALALA" }

	local function sing(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, WATER)
		local R = 14 * math.clamp(item.size or 1, 0.9, 1.3)
		local head = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.6, 1.6), color = CHROME, mat = "Metal", life = 2.6 })
		local panels = {}
		for i = 1, 6 do
			panels[i] = S.part({ size = Vector3.new(1.9, 5, 0.1), color = (i % 2 == 0) and STRIPE or Color3.new(1, 1, 1), transp = 0.25, life = 2.6 })
		end
		local open = 0
		local spin = 0
		S.loop(function(dt, t)
			if t > 2.4 or not (u.alive and u.root and head.Parent) then
				S.remove(head)
				for i = 1, 6 do
					S.remove(panels[i])
				end
				return false
			end
			spin = spin + dt * (0.6 + open * 4)
			local p = u.root.Position
			head.CFrame = CFrame.new(p + UP * 4.2) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 6 do
				local a = i * math.pi / 3 + spin
				local r = 1.9 + open * (R - 1.9)
				local at = p + Vector3.new(math.cos(a), 0, math.sin(a)) * r
				panels[i].CFrame = CFrame.lookAt(at, Vector3.new(p.X, at.Y, p.Z))
				panels[i].Transparency = 0.25 + open * 0.75
			end
			return true
		end, 3)
		S.say(u.model, LINES[math.random(1, #LINES)], c, 0.8)
		for i = 1, 3 do
			G.after(i * 0.3, function()
				if u.alive then
					S.show("glyphs", G.pos(u) + UP * 3, { tx = "~", c = c, n = 4, mode = "rise", dur = 0.6 })
					S.fx("drop", { pos = G.pos(u) + UP * 3.5, c = WATER })
					G.heal(u, 3, u)
				end
			end, "canto")
		end
		G.after(1.0, function()
			if not u.alive then
				return
			end
			S.say(u.model, "LAAAAAA!!!", STRIPE, 1.1)
			S.warn(S.ground(G.pos(u)), R, 0.7, c)
			S.show("meter", G.pos(u) + UP * 5, { tx = "ACUTO", c = c, dur = 0.7 })
		end, "acuto")
		G.after(1.7, function()
			if not (u.alive and u.root) then
				return
			end
			local p = S.ground(G.pos(u))
			S.anim(0.35, function(a)
				open = S.ease.out(a)
			end)
			S.show("ring", p + UP, { c = c, r = R, n = 3 })
			S.show("shake", p, { r = R + 6, size = 0.8 })
			S.fx("pulse", { pos = p, r = R, c = c })
			S.hit(u, p, R, 7 * k, { knock = 55, up = 6, fx = item.fx, bag = bag })
		end, "tenda")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sing(ps, item)
		end,
	}
end
