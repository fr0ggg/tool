-- SPADONE (stella F, arma): i fendenti larghi restano. Al primo colpo e poi ogni quarto lo spadone diventa
-- GIGANTE e pesantissimo: lo sollevi tremando ("HNNNG!", la barra dei chili sale) mentre a terra si accende
-- la striscia davanti a te. Poi cala come una sbarra: "SBAM!" su tutta la striscia, e in fondo la zolla
-- sotto la punta fa da catapulta e lancia in aria chi c'e' sopra. La lama resta incastrata: "STRAPPO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local LEATHER = Color3.fromRGB(110, 70, 40)
	local DIRT = Color3.fromRGB(120, 90, 55)

	local function heave(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local cs = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 30)
		local dir = foe and G.flatDir(G.pos(u), G.pos(foe)) or S.dir(u, ps.aim)
		if dir.Magnitude < 0.5 then
			dir = S.dir(u, ps.aim)
		end
		item.ready = math.max(item.ready or 0, G.now() + 2.2)
		local L = 15 * math.clamp(item.size or 1, 0.8, 1.4)
		local base = S.ground(G.pos(u))
		local start = base + dir * 1.5
		local tip = start + dir * L
		-- la spada gigante: lama, guardia e impugnatura che girano attorno al punto delle mani
		local blade = S.part({ size = Vector3.new(1.6, 0.35, L), color = cs, mat = "Metal", life = 2.6 })
		local guard = S.part({ size = Vector3.new(3.2, 0.5, 0.6), color = item.colors[3] or Color3.fromRGB(90, 90, 100), mat = "Metal", life = 2.6 })
		local grip = S.part({ size = Vector3.new(0.5, 0.5, 1.6), color = item.colors[2] or LEATHER, life = 2.6 })
		local strip = S.part({ size = Vector3.new(4.4, 0.1, L), cf = S.face(start + dir * L / 2 + UP * 0.06, dir), color = c, neon = true, transp = 0.65, life = 1.1 })
		local ang, shake, sink = 1.5, 0, 0
		local function put()
			local pivot = S.face(base + UP * (0.8 + math.max(0, ang) - sink), dir) * CFrame.Angles(ang + shake, 0, 0)
			if blade.Parent then
				blade.CFrame = pivot * CFrame.new(0, 0, -(0.6 + L / 2))
				guard.CFrame = pivot * CFrame.new(0, 0, -0.4)
				grip.CFrame = pivot * CFrame.new(0, 0, 0.5)
			end
		end
		-- sollevamento: punta verso il cielo, trema sempre di piu'
		S.say(u.model, "HNNNG!", cs, 0.8)
		S.show("meter", u, { tx = "KG", c = c, dur = 0.75 })
		S.warn(tip, 4, 0.9, c)
		S.anim(0.85, function(a)
			ang = 1.5 + 0.3 * a
			shake = math.sin(a * 60) * 0.06 * a
			put()
		end)
		S.seq({
			{ 0.85, function()
				-- cala come una sbarra
				S.anim(0.12, function(a)
					ang = 1.8 - 1.8 * a
					shake = 0
					put()
				end)
			end },
			{ 0.97, function()
				S.remove(strip)
				if not (u.alive and u.root) then
					return
				end
				S.shake(start + dir * L / 2, 2)
				S.fx("crater", { pos = start + dir * L * 0.6, r = 3 })
				S.show("label", start + dir * L * 0.5 + UP * 4, { tx = "SBAM!", c = cs, size = 1.2 })
				S.line(u, start, tip, 2.2, 8 * k, { knock = 15, fx = item.fx, bag = w })
				-- la zolla sotto la punta fa da catapulta
				local slab = S.part({ size = Vector3.new(4, 0.6, 4), color = DIRT, mat = "Grass", life = 1.2 })
				S.anim(0.3, function(a)
					if slab.Parent then
						slab.CFrame = S.face(tip + UP * (0.3 + 2 * math.sin(a * math.pi)), dir) * CFrame.Angles(-0.9 * math.sin(a * math.pi), 0, 0)
					end
				end, function()
					S.fade(slab, 0.4)
				end)
				S.fx("uproot", { pos = tip, r = 3 })
				local _, list = S.hit(u, tip, 4, 6 * k, { knock = 10, up = 45, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.say(list[i].u.model, "UAAAH!", c, 0.8)
				end
			end },
			{ 1.2, function()
				-- incastrata: si dimena e poi viene strappata via
				S.say(u.model, "INCASTRATA...", cs, 0.6)
				S.anim(0.5, function(a)
					shake = math.sin(a * 40) * 0.05
					sink = 0.4 * a
					put()
				end)
			end },
			{ 1.8, function()
				S.say(u.model, "STRAPPO!", cs, 0.6)
				S.fx("poof", { pos = start + dir * L * 0.5, r = 3, c = DIRT })
				S.anim(0.25, function(a)
					ang = 1.4 * a
					sink = 0.4 * (1 - a)
					put()
				end)
				S.fade(blade, 0.5)
				S.fade(guard, 0.5)
				S.fade(grip, 0.5)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return heave(ps, item, w)
		end,
	}
end
