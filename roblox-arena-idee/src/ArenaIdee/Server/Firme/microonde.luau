-- MICROONDE (stella C): un forno a microonde compare davanti a te ("BIP BIP!"), vola sopra il
-- nemico piu' vicino e diventa gigante (avviso a terra), poi gli piomba addosso e lo chiude dentro.
-- Il piatto gira, la luce arancione si accende, il conto alla rovescia scorre e dentro scoppiano
-- i popcorn (POP! POP!). Al "DING!" lo sportello si spalanca: esplosione di scintille e popcorn
-- che sparano fuori il malcapitato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOT = Color3.fromRGB(255, 170, 60)
	local CORN = Color3.fromRGB(255, 240, 190)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, HOT)
		local start = S.ground(G.pos(u) + dir * 5) + UP * 2
		local mw = S.model(item, { height = 1.6 * sz })
		rec.model = mw
		rec.bits = {}
		rec.inside = {}
		S.place(mw, S.face(start, dir))
		S.fx("spawn", { pos = start, r = 2, c = c })
		S.say(mw, "BIP BIP!", c, 0.9)
		local e = u.alive and S.enemy(u, 40)
		local land = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 14)
		local face = G.flatDir(G.pos(u), land)
		local big = 3 * sz

		S.seq({
			-- vola sopra il nemico e diventa gigante
			{ 0.5, function()
				if not (S.alive(rec) and mw.Parent) then
					return
				end
				S.fly(mw, start, land + UP * 9, 0.6, 4)
			end },
			{ 1.1, function()
				if not (S.alive(rec) and mw.Parent) then
					return
				end
				S.place(mw, S.face(land + UP * 9, face))
				S.grow(mw, 1, big, 0.4)
				S.warn(land, 4, 0.9, c)
				S.show("bubble", land + UP * 12, { tx = "A CHE TEMPERATURA?", c = c, dur = 1 })
			end },
			-- SBAM: chiuso dentro
			{ 2.0, function()
				if not (S.alive(rec) and mw.Parent) then
					return
				end
				local from = S.cf(mw)
				S.anim(0.15, function(a)
					if mw.Parent then
						S.place(mw, from:Lerp(S.face(land, face), a))
					end
				end, function()
					if not (S.alive(rec) and mw.Parent) then
						return
					end
					local Hm = 1.6 * sz * big -- (l'attributo Height non segue ScaleTo)
					S.shake(land, 1.5)
					S.show("label", land + UP * (Hm + 3), { tx = "CLANG!", c = c })
					local _, got = S.hit(u, land + UP, 4, 4 * k, { fx = item.fx, knock = 0, bag = rec })
					for i = 1, #got do
						S.status(got[i].u, "grab", 1.8, 1, u)
						rec.inside[got[i].u] = true
					end
					-- piatto che gira e luce accesa dentro
					local W = Hm * 1.6
					local plate = S.part({ size = Vector3.new(0.15, W * 0.45, W * 0.45), shape = "Cylinder", color = Color3.fromRGB(230, 240, 245), mat = "Glass", transp = 0.2, life = 4 })
					local glow = S.part({ size = Vector3.new(W * 0.7, Hm * 0.7, Hm * 0.8), color = HOT, neon = true, transp = 0.6, life = 4 })
					rec.bits[#rec.bits + 1] = plate
					rec.bits[#rec.bits + 1] = glow
					local door = S.lid(mw, {
						size = Vector3.new(W * 0.72, Hm * 0.86, 0.15),
						pos = Vector3.new(-Hm * 0.2, Hm * 0.55, -Hm * 0.56),
						hinge = Vector3.new(-W * 0.36, 0, 0),
						axis = "y",
						color = Color3.fromRGB(30, 30, 35),
						mat = "Glass",
					})
					rec.door = door
					local base = S.cf(mw)
					S.anim(1.5, function(a)
						if plate.Parent and mw.Parent then
							plate.CFrame = base * CFrame.new(-Hm * 0.2, Hm * 0.15, 0) * CFrame.Angles(0, a * 14, math.pi / 2)
							glow.CFrame = base * CFrame.new(-Hm * 0.2, Hm * 0.5, 0)
							glow.Transparency = 0.5 + math.sin(a * 40) * 0.15
							-- chi e' dentro resta dentro (tirato verso il centro)
							for t, _ in pairs(rec.inside) do
								local d = land - G.pos(t)
								d = Vector3.new(d.X, 0, d.Z)
								if t.alive and d.Magnitude > 1 and d.Magnitude < 9 then
									G.pull(t, d * 0.15)
								end
							end
						end
					end)
					S.show("count", mw, { n = 3, tx = "DING!", c = c, c2 = CORN, dur = 1.6 })
					S.warn(land, 6, 1.4, c)
				end)
			end },
			-- dentro scoppiano i popcorn
			{ 2.75, function()
				if S.alive(rec) and mw.Parent then
					S.show("label", land + UP * 5 + face * 2, { tx = "POP!", c = CORN })
					S.show("props", land + UP * 3, { c = CORN, n = 6, mode = "ball", size = 0.4 })
					S.hit(u, land + UP, 4, 2 * k, { fx = item.fx, knock = 0, bag = rec })
				end
			end },
			{ 3.15, function()
				if S.alive(rec) and mw.Parent then
					S.show("label", land + UP * 6 - face * 2, { tx = "POP! POP!", c = CORN })
					S.hit(u, land + UP, 4, 2 * k, { fx = item.fx, knock = 0, bag = rec })
				end
			end },
			-- DING!
			{ 3.6, function()
				if not (S.alive(rec) and mw.Parent) then
					return
				end
				if rec.door then
					rec.door:open(0.15, 120)
				end
				S.say(mw, "DING!", CORN, 1)
				local _, got = S.boom(u, land + UP, 6, 10 * k, { fx = item.fx, knock = 50, up = 40, c = c, bag = rec })
				local done = {}
				for i = 1, #(got or {}) do
					done[got[i].u] = true
				end
				-- chi era chiuso dentro e non e' scappato lontano prende il DING lo stesso
				for t, _ in pairs(rec.inside) do
					if t.alive and not done[t] and (G.pos(t) - land).Magnitude < 10 then
						S.hitOne(u, t, 10 * k, { fx = item.fx, knock = 50, up = 40, bag = rec })
					end
				end
				rec.inside = {}
				S.show("sparkle", land + UP * 2, { c = c, n = 14 })
				for i = 1, 4 do
					local a = (i / 4) * math.pi * 2
					local pc = S.prop("food_dish", "popcorn", { CORN, Color3.fromRGB(220, 60, 60), Color3.new(1, 1, 1) }, 1.2)
					local to = S.ground(land + Vector3.new(math.cos(a), 0, math.sin(a)) * 8)
					S.fly(pc, land + UP * 2, to + UP * 0.5, 0.6, 5, function()
						if pc.Parent then
							S.fade(pc, 0.4)
						end
					end, 1)
				end
			end },
			{ 4.4, function()
				if mw.Parent then
					S.grow(mw, big, 0.2, 0.5, function()
						if mw.Parent then
							S.fx("poof", { pos = land + UP, r = 3, c = c })
							mw:Destroy()
						end
					end)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
