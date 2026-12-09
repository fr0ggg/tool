-- TRAPANO (stella F, raggio): al primo colpo e poi uno si' e uno no, "VRRRRR!": la punta si svita dal
-- trapano e parte girando rasoterra lungo la corsia illuminata (l'avviso), trivellando chi incontra. In
-- fondo si infila nel terreno e torna indietro sottoterra: spuntano tre mucchietti di terra, e da ognuno
-- poco dopo salta su un "TRAC!" che spara in aria chi ci sta sopra. Poi la punta si riavvita: "CLIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local DIRT = Color3.fromRGB(125, 90, 55)

	local function drill(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 140, 30))
		local dir = S.dir(u, ps.aim)
		local foe = G.nearestEnemy(u.team, G.pos(u) + dir * 12, 14)
		if foe then
			dir = G.flatDir(G.pos(u), G.pos(foe))
		end
		local range = math.clamp(22 * math.sqrt(item.size or 1), 18, 30)
		local A = S.ground(G.pos(u) + dir * 1.5)
		local B = S.ground(G.pos(u) + dir * range)
		item.ready = math.max(item.ready or 0, G.now() + 2.7)
		S.say(u.model, "VRRRRR!", c, 0.6)
		S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 2.4 })
		S.warn(B, 2.5, 0.6, c)
		local bit = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.7, 0.7), color = item.colors[3] or STEEL, mat = "Metal", life = 3 })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = item.colors[3] or STEEL, mat = "Metal", life = 3 })
		local function put(p, spin)
			bit.CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(spin, 0, 0)
			tip.CFrame = CFrame.new(p + dir * 1.35)
		end
		-- la punta si svita e gira in mano, poi parte
		local hand = G.pos(u) + dir * 1.5 + UP * 1.2
		S.anim(0.6, function(a)
			if bit.Parent then
				put(hand, a * 30)
			end
		end)
		local seen = {}
		S.seq({
			{ 0.6, function()
				if not (u.alive and bit.Parent) then
					return
				end
				local last = hand
				S.anim(0.6, function(a)
					if not bit.Parent then
						return
					end
					local p = hand:Lerp(B + UP * 1.2, a)
					put(p, a * 60)
					if u.alive then
						local hits = S.sweep(u, last, p, 1.8, 9 * k, { knock = 20, stun = 0.3, fx = item.fx, bag = w }, seen)
						for i = 1, #hits do
							S.show("label", G.pos(hits[i]) + UP * 4, { tx = "TRIVELLATO!", c = c, size = 0.9 })
						end
					end
					last = p
				end, function()
					-- si infila nel terreno
					S.fx("uproot", { pos = B, r = 2.5 })
					S.anim(0.2, function(a)
						if bit.Parent then
							put(B + UP * (1.2 - 2.5 * a), 60 + a * 10)
						end
					end, function()
						bit.Transparency = 1
						tip.Transparency = 1
					end)
				end)
			end },
		})
		-- ritorno sottoterra: tre mucchietti, poi tre TRAC! (0,5 s d'avviso ciascuno)
		for i = 1, 3 do
			local p = S.ground(B:Lerp(A, i / 4))
			S.seq({
				{ 1.3 + (i - 1) * 0.25, function()
					if not u.alive then
						return
					end
					local mound = S.part({ shape = "Ball", size = Vector3.new(2, 0.8, 2), cf = CFrame.new(p), color = DIRT, mat = "Sand", life = 1.2 })
					S.warn(p, 2.5, 0.5, c)
					S.fade(mound, 1.1)
				end },
				{ 1.8 + (i - 1) * 0.25, function()
					if not u.alive then
						return
					end
					S.fx("uproot", { pos = p, r = 2.5 })
					S.show("label", p + UP * 3, { tx = "TRAC!", c = DIRT, size = 0.8 })
					S.hit(u, p, 2.5, 4 * k, { knock = 5, up = 35, fx = item.fx, bag = w })
				end },
			})
		end
		S.seq({
			{ 2.4, function()
				if not (u.alive and bit.Parent) then
					return
				end
				bit.Transparency = 0
				tip.Transparency = 0
				put(hand, 0)
				S.say(u.model, "CLIC!", STEEL, 0.6)
				S.fade(bit, 0.4)
				S.fade(tip, 0.4)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return drill(ps, item, w)
		end,
	}
end
