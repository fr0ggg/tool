-- CORNETTO (stella G, potere): la cura della colazione resta. In piu' davanti a te compare un cornetto
-- gigante che si SROTOLA: la sfoglia dorata corre per terra fino oltre il nemico (la striscia e' l'avviso).
-- Poi si riarrotola di colpo dal fondo verso di te: chi c'e' sopra finisce ARROTOLATO dentro la pasta,
-- resta stordito e viene trascinato verso di te. Alla fine il cornetto torna intero e sparisce in briciole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(225, 165, 80)
	local CREAM = Color3.fromRGB(255, 235, 170)

	local function unroll(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or DOUGH
		local c2 = item.colors[2] or CREAM
		local fxc = G.fxColor(item.fx, c2)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local from = S.ground(G.pos(u))
		local e = S.enemy(u, 40)
		local d = e and G.flatDir(from, G.pos(e)) or S.dir(u, ps.aim)
		local gap = e and Vector3.new(G.pos(e).X - from.X, 0, G.pos(e).Z - from.Z).Magnitude or 14
		local L = math.clamp(gap + 4, 10, 26)
		local W = 3.6 * sz
		local start = from + d * 2
		-- il cornetto: un rotolo centrale e due punte piegate
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(W, 2.2 * sz, 2.2 * sz), color = c, mat = "Sand", life = 3 })
		local tipL = S.part({ shape = "Wedge", size = Vector3.new(1, 1.2 * sz, 1.6 * sz), color = c, mat = "Sand", life = 1 })
		local tipR = S.part({ shape = "Wedge", size = Vector3.new(1, 1.2 * sz, 1.6 * sz), color = c, mat = "Sand", life = 1 })
		local sheet = S.part({ size = Vector3.new(W, 0.25, 0.1), color = c2, mat = "Sand", life = 3 })
		local side = Vector3.new(-d.Z, 0, d.X)
		local function place(dist, r)
			local p = start + d * dist + UP * (r / 2 + 0.1)
			if roll.Parent then
				roll.Size = Vector3.new(W, r, r)
				roll.CFrame = CFrame.lookAt(p, p + side) * CFrame.Angles(0, math.pi / 2, 0)
			end
			if sheet.Parent then
				sheet.Size = Vector3.new(W, 0.25, math.max(0.1, dist))
				sheet.CFrame = S.face(start + d * (dist / 2) + UP * 0.15, d)
			end
			return p
		end
		local p0 = place(0, 2.2 * sz)
		tipL.CFrame = CFrame.lookAt(p0 + side * (W / 2 + 0.4), p0 + side * 3 + d) * CFrame.Angles(0, math.pi / 2, 0)
		tipR.CFrame = CFrame.lookAt(p0 - side * (W / 2 + 0.4), p0 - side * 3 + d) * CFrame.Angles(0, -math.pi / 2, 0)
		S.say(roll, "SROTOLO!", c, 0.7)
		S.seq({
			{ 0.2, function()
				S.fade(tipL, 0.2)
				S.fade(tipR, 0.2)
				-- si srotola: il rotolo corre in avanti e diventa piu' sottile
				S.anim(0.45, function(a)
					place(L * S.ease.out(a), (2.2 - 1.6 * a) * sz)
				end)
				S.warn(S.ground(start + d * (L * 0.6)), 3.5, 1.0, fxc)
			end },
			{ 0.7, function()
				S.show("glyphs", start + d * (L / 2) + UP * 1.5, { tx = "~", c = c2, n = 6, mode = "rise" })
				S.say(start + d * L + UP * 2, "E ORA... SI RIARROTOLA!", c, 0.8)
			end },
			{ 1.25, function()
				if not (u.alive and roll.Parent) then
					return
				end
				-- si riarrotola dal fondo verso di te: chi c'e' sopra finisce dentro
				local seen, caught = {}, {}
				local last = start + d * L + UP * 1.2
				S.anim(0.45, function(a)
					local dist = L * (1 - S.ease.inOut(a))
					local p = place(dist, (0.6 + 2.4 * a) * sz)
					local hits = S.sweep(u, last, p, W / 2 + 0.5, 9 * k, { knock = 0, stun = 1, fx = item.fx, bag = bag }, seen)
					for j = 1, #hits do
						caught[#caught + 1] = hits[j]
						S.show("label", G.pos(hits[j]) + UP * 4, { tx = "ARROTOLATO!", c = c, size = 0.9 })
					end
					last = p
				end, function()
					for j = 1, #caught do
						local o = caught[j]
						if o.alive then
							G.knock(o, -d * 30 + UP * 18)
						end
					end
					S.fx("poof", { c = c2, pos = start + UP, r = 3 })
					S.show("props", start + UP, { c = c, n = 10, mode = "cube", size = 0.35 })
					S.say(start + UP * 3, "BURROSO!", c2, 0.7)
					S.fade(roll, 0.4)
					S.fade(sheet, 0.2)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			unroll(ps, item)
		end,
	}
end
