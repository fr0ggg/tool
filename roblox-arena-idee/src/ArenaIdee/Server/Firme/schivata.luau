-- SCHIVATA (stella E, potere): lo scatto normale resta. Dove eri resta una tua copia sbiadita e celeste
-- che saluta "EHI, SONO QUI!" e scivola verso il nemico piu' vicino come un'esca. Arrivata davanti a lui
-- trema e lampeggia (cerchio d'avviso), poi scoppia in coriandoli "PUF!": chi c'e' dentro resta confuso
-- a cercarti, con i punti di domanda che gli girano in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(150, 220, 255)
	-- i pezzi della copia: misura, altezza dal suolo, forma
	local BITS = {
		{ Vector3.new(1.8, 2, 0.9), 1 },
		{ Vector3.new(2, 2, 1), 3 },
		{ Vector3.new(1.3, 1.3, 1.3), 4.7, "Ball" },
		{ Vector3.new(0.6, 1.8, 0.6), 3.6 },
	}

	local function decoy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or SKY)
		local look = S.dir(u, ps.aim)
		local dist = ((item.p and item.p.dist) or 15) * (item.speedMul or 1)
		local at = S.ground(G.pos(u) - look * dist)
		local face = look
		local parts = {}
		for i = 1, #BITS do
			parts[i] = S.part({ size = BITS[i][1], shape = BITS[i][3], color = c, transp = 0.55, life = 2.4 })
		end
		local wob = 0
		local function draw()
			local cf = S.face(at, face) * CFrame.Angles(0, 0, math.sin(wob) * 0.12)
			for i = 1, #parts do
				local off = Vector3.new(i == 4 and 1.4 or 0, BITS[i][2], 0)
				parts[i].CFrame = cf * CFrame.new(off) * (i == 4 and CFrame.Angles(0, 0, -2.6) or CFrame.new())
			end
		end
		draw()
		S.fx("poof", { pos = at + UP * 2, r = 2.5, c = c })
		S.say(parts[3], "EHI, SONO QUI!", c, 1)
		local boom = at
		S.seq({
			-- l'esca sceglie il nemico e gli scivola davanti (punto bloccato)
			{ 0.3, function()
				local t = G.nearestEnemy(u.team, at, 40) or S.enemy(u, 40)
				if t then
					local tp = S.ground(G.pos(t))
					face = G.flatDir(at, tp)
					boom = tp - face * 1.5
				end
				local from = at
				S.anim(0.5, function(a)
					at = from:Lerp(boom, S.ease.inOut(a))
					wob = a * 12
					draw()
				end)
			end },
			{ 0.8, function()
				S.warn(boom, 6, 0.65, c)
				S.show("glyphs", boom + UP * 4, { tx = "?!", c = c, mode = "spin", dur = 0.7 })
				S.anim(0.65, function(a)
					wob = a * 40
					for i = 1, #parts do
						parts[i].Transparency = (math.floor(a * 14) % 2 == 0) and 0.3 or 0.8
					end
					draw()
				end)
			end },
			-- PUF! coriandoli e confusione
			{ 1.45, function()
				for i = 1, #parts do
					S.remove(parts[i])
				end
				if not u.alive then
					return
				end
				S.show("confetti", boom + UP * 2, { c = c, c2 = item.colors[2] or Color3.new(1, 1, 1), n = 18 })
				S.show("label", boom + UP * 4, { tx = "PUF!", c = c })
				local _, list = S.hit(u, boom, 6, 5 * k, { knock = 20, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					local t = list[i].u
					S.status(t, "confuse", 1.3, 1, u)
					S.show("glyphs", t, { tx = "??", c = Color3.new(1, 1, 1), mode = "spin", dur = 1.3 })
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item)
			decoy(ps, item)
		end,
	}
end
