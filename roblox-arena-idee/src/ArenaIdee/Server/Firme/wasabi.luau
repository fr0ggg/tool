-- WASABI (stella H, transform): diventi una fiamma verde come sempre. In piu' dalla fiamma salta fuori
-- un ciuffetto di wasabi che rimbalza fino ai piedi del nemico e si gonfia frizzando ("PIZZICA..."),
-- col cerchio verde a terra. Poi "SU PER IL NASO!": una colonna di fuoco verde schizza dritta in cielo
-- e lo lancia in alto. Ricadendo, la colonna si sbriciola in una pioggia di gocce piccanti che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(140, 210, 60)
	local LIME = Color3.fromRGB(200, 240, 110)

	local function dollop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or GREEN)
		local c2 = item.colors[1] or LIME
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		-- il ciuffetto: una pallina con la punta arricciata
		local blob = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.2, 1.4), color = c, mat = "Sand", life = 2.2 })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.7, 0.6), color = c, mat = "Sand", life = 2.2 })
		local st = { p = G.pos(u) + UP * 2, s = 1, wob = 0 }
		S.loop(function(dt, t)
			if not blob.Parent then
				return false
			end
			local s = st.s * (1 + math.sin(t * 30) * 0.08 * st.wob)
			blob.Size = Vector3.new(1.4, 1.2, 1.4) * s
			blob.CFrame = CFrame.new(st.p + UP * 0.6 * s)
			tip.Size = Vector3.new(0.6, 0.7, 0.6) * s
			tip.CFrame = CFrame.new(st.p + UP * 1.35 * s) * CFrame.Angles(0, 0, 0.5)
			return true
		end, 2.2)
		local mid = G.pos(u):Lerp(P, 0.5)
		local from = st.p
		S.say(u.model, "TROPPO PICCANTE!", c, 0.7)
		S.anim(0.3, function(a)
			st.p = from:Lerp(mid, a) + UP * (5 * 4 * a * (1 - a))
		end, function()
			local m0 = st.p
			S.anim(0.3, function(a)
				st.p = m0:Lerp(P, a) + UP * (3 * 4 * a * (1 - a))
			end)
		end)
		S.seq({
			{ 0.6, function()
				S.warn(P, 4, 0.9, c)
				S.say(P + UP * 4, "PIZZICA...", c2, 0.8)
				S.show("sparkle", P + UP, { c = c, c2 = c2, n = 10 })
				st.wob = 1
				S.anim(0.85, function(a)
					st.s = 1 + 1.6 * a
				end)
			end },
			{ 1.5, function()
				S.remove(blob)
				S.remove(tip)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SU PER IL NASO!", c = c, size = 1.2 })
				S.fx("geyser", { c = c, pos = P, r = 4 })
				local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 4, 4), color = c, neon = true, transp = 0.2, life = 1.3 })
				S.anim(0.25, function(a)
					if col.Parent then
						local h = 1 + 29 * S.ease.out(a)
						col.Size = Vector3.new(h, 4, 4)
						col.CFrame = CFrame.new(P + UP * h / 2) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(col, 0.6)
				end)
				S.hit(u, P, 4, 9 * k, { knock = 6, up = 35, burn = 1.5, fx = item.fx, bag = bag })
				S.warn(P, 7, 0.65, c2)
			end },
			-- la pioggia di gocce verdi
			{ 2.15, function()
				if not u.alive then
					return
				end
				for i = 1, 8 do
					local a = i * 2.4
					local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1.5 + (i % 3) * 2)
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.9, 0.6), color = (i % 2 == 0) and c or c2, neon = true, life = 1 })
					S.fly(drop, q + UP * 14, q + UP * 0.3, 0.3)
					S.fade(drop, 0.8)
				end
				S.show("glyphs", P + UP * 3, { tx = "!!", c = c2, n = 6 })
				S.hit(u, P, 7, 4 * k, { knock = 8, slow = 1.5, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				dollop(ps, item)
			end, "wasabi")
		end,
	}
end
