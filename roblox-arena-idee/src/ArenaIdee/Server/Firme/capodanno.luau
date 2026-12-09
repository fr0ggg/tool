-- CAPODANNO (stella I, aura): la festa con gli scoppi di luce e i salti di gioia resta. In piu' attorno al
-- nemico spunta un cerchio di sei TROMBETTE DA FESTA (quelle con la lingua di carta arrotolata), tutte
-- puntate su di lui. A due a due soffiano "PRRRR!": la lingua si srotola di scatto lungo la riga accesa
-- per terra e gli fa la pernacchia in faccia. Alla fine soffiano tutte insieme: "BUON ANNO!", lo sparano
-- in aria tra fuochi d'artificio e coriandoli, e lui non capisce piu' dov'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local VIOLET = Color3.fromRGB(190, 80, 255)
	local N = 6

	local function party(ps, item)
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
		local cols = { item.colors[1] or GOLD, item.colors[2] or SILVER, item.colors[3] or VIOLET }
		local c = G.fxColor(item.fx, cols[3])
		local P = S.ground(G.pos(e))
		local R = 6.5
		local horns = {}
		for i = 1, N do
			local a = (i - 1) * math.pi * 2 / N
			local B = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 1.4
			local inward = (P + UP * 1.4 - B).Unit
			local col = cols[(i - 1) % 3 + 1]
			local mouth = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.7, 0.7), color = col, life = 3.4,
				cf = CFrame.lookAt(B, B + inward) * CFrame.Angles(0, math.pi / 2, 0) })
			local tongue = S.part({ size = Vector3.new(0.8, 0.1, 0.5), color = cols[i % 3 + 1], life = 3.4,
				cf = CFrame.lookAt(B + inward * 0.9, B + inward * 2) })
			horns[i] = { B = B, dir = inward, mouth = mouth, tongue = tongue }
			S.fx("spawn", { c = col, pos = S.ground(B), r = 1 })
		end
		S.say(u.model, "AUGURIII!", cols[1], 0.8)
		local function blow(h, reach, seen, dmg)
			local start = h.B + h.dir * 0.9
			local prev = start
			S.anim(0.35, function(a)
				if not h.tongue.Parent then
					return
				end
				local f = (a < 0.6) and S.ease.out(a / 0.6) or (1 - (a - 0.6) / 0.4 * 0.85)
				local len = math.max(0.5, reach * f)
				local tipP = start + h.dir * len
				h.tongue.Size = Vector3.new(0.8, 0.1, len)
				h.tongue.CFrame = CFrame.lookAt(start + h.dir * (len / 2), tipP)
				if dmg and u.alive and a < 0.6 then
					S.sweep(u, prev, tipP, 1.3, dmg, { knock = 10, fx = item.fx, bag = bag }, seen)
				end
				prev = tipP
			end)
		end
		-- tre coppie di trombette, una dopo l'altra: prima la riga accesa, poi la pernacchia
		for pair = 1, 3 do
			local h1, h2 = horns[pair], horns[pair + 3]
			S.seq({
				{ 0.2 + (pair - 1) * 0.55, function()
					if not u.alive then
						return
					end
					S.part({ size = Vector3.new(1.2, 0.1, R * 2), color = c, neon = true, transp = 0.45, life = 0.6,
						cf = CFrame.lookAt(S.ground(h1.B) + UP * 0.1, S.ground(h2.B) + UP * 0.1) })
				end },
				{ 0.75 + (pair - 1) * 0.55, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (5 + pair * 0.6), { tx = "PRRRR!", c = cols[pair], size = 0.9 })
					local seen = {}
					blow(h1, R + 0.5, seen, 3 * k)
					blow(h2, R + 0.5, seen, 3 * k)
				end },
			})
		end
		-- gran finale: tutte insieme
		S.seq({
			{ 1.8, function()
				if u.alive then
					S.warn(P, 4.5, 0.75, cols[1])
				end
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				for i = 1, N do
					blow(horns[i], R - 0.5, nil, nil)
				end
				S.show("label", P + UP * 8, { tx = "BUON ANNO!", c = cols[1], size = 1.4 })
				S.show("firework", P + UP * 14, { c = cols[1], c2 = cols[3], n = 14 })
				S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[2], n = 18 })
				local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 6, up = 38, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6, 1, u)
				end
				for i = 1, N do
					S.fade(horns[i].mouth, 0.6)
					S.fade(horns[i].tongue, 0.6)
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
			party(ps, item)
		end,
	}
end
