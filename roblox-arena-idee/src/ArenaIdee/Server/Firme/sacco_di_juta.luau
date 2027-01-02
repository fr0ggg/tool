-- SACCO DI JUTA (stella S, move): il balzo altissimo che ricade sui nemici resta. In piu' dietro al nemico
-- atterra un vecchio SACCO di juta tutto rattoppato, con la bocca spalancata e una gran fame: "GNAM... GNAM...".
-- Aspira tutto quello che ha intorno, foglie, sassolini e pure il nemico, che viene tirato verso di lui (e i
-- colpi in volo li ingoia). Si gonfia, si gonfia, il fondo si tende (il cerchio e' l'avviso)... "STRAPP!": il
-- fondo si sfonda e tutto quello che ha mangiato frana giu' in una valanga di patate su chi gli sta accanto.
-- Il sacco, vuoto e floscio, sospira: "E ORA HO DI NUOVO FAME...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local JUTE = Color3.fromRGB(190, 160, 110)
	local PATCH = Color3.fromRGB(140, 105, 70)
	local POTATO = Color3.fromRGB(185, 140, 85)
	local LEAF = Color3.fromRGB(120, 150, 60)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cJ = item.colors[1] or JUTE
		local cP = item.colors[2] or PATCH
		local c = G.fxColor(item.fx, POTATO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Q = P + d * 3.5
		local L = 3.6
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 3, 3), color = cJ, mat = "Fabric", life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = cP, mat = "Fabric", life = L })
		local patch = S.part({ size = Vector3.new(1, 1, 0.1), color = cP, mat = "Fabric", life = L })
		local tie = S.part({ size = Vector3.new(0.2, 1.4, 0.2), color = PATCH, mat = "Fabric", life = L })
		local bits = {}
		for i = 1, 5 do
			bits[i] = S.part({ size = Vector3.new(0.7, 0.15, 0.5), color = (i % 2 == 0) and LEAF or Color3.fromRGB(140, 135, 125), life = L, transp = 1 })
		end
		-- y = caduta, fat = gonfiore, hi = altezza del sacco, suck = 0..1 (foglie che girano verso la bocca)
		local st = { y = 10, fat = 1, hi = 1, suck = -1, ate = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local h = 3.6 * st.hi
			local tremble = (st.fat > 1.05) and math.sin(t * 45) * 0.06 or 0
			local F = S.face(Q + UP * st.y, d * -1) * CFrame.Angles(tremble, 0, tremble)
			body.Size = Vector3.new(h, 3 * st.fat, 3 * st.fat)
			body.CFrame = F * CFrame.new(0, h / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = F * CFrame.new(0, h + 0.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
			patch.CFrame = F * CFrame.new(0.4, h * 0.45, -1.5 * st.fat - 0.05)
			tie.CFrame = F * CFrame.new(1.1 * st.fat, h - 0.3, 0) * CFrame.Angles(0, 0, 0.3)
			if st.suck >= 0 and st.suck <= 1 then
				local mouth = Q + UP * (st.y + h)
				for i = 1, #bits do
					local a = (st.suck * 1.6 + i / #bits) % 1
					local ang = t * 6 + i * 1.2
					local r = 8 * (1 - a)
					bits[i].Transparency = 0
					bits[i].CFrame = CFrame.new(mouth:Lerp(Q + Vector3.new(math.cos(ang) * r, 0.5, math.sin(ang) * r), 1 - a)) * CFrame.Angles(t * 7, i, t * 5)
				end
				-- i colpi in volo vicino alla bocca finiscono nel sacco
				local list = S.projectiles(u, Q, 8)
				for i = 1, #list do
					S.absorb(list[i])
					st.ate = st.ate + 1
				end
			elseif st.suck > 1 then
				for i = 1, #bits do
					bits[i].Transparency = 1
				end
			end
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			st.y = 10 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = Q, r = 2.5 })
			S.say(body, "GNAM... GNAM...", cJ, 0.9)
			S.anim(1.5, function(a)
				st.suck = a
				st.fat = 1 + 0.45 * a
			end, function()
				st.suck = 2
			end)
		end)
		for i = 1, 3 do
			G.after(0.75 + (i - 1) * 0.35, function()
				if u.alive and body.Parent then
					S.show("label", Q + UP * 5, { tx = "SLURP!", c = cP, size = 0.8 })
					S.hit(u, Q, 9, 1 * k, { knock = -16, fx = item.fx, bag = bag })
				end
			end, "sacco_di_juta aspira")
		end
		S.seq({
			{ 1.05, function()
				S.warn(Q, 5, 1.0, c)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 6, { tx = "STRAPP!", c = cP, size = 1.3 })
				S.anim(0.2, function(a)
					st.y = 2 * a
					st.hi = 1 - 0.4 * a
					st.fat = 1.45 - 0.4 * a
				end)
				for i = 1, 6 do
					local pot = S.prop("food_round", "potato", { POTATO, PATCH }, 1.1)
					S.remove(pot, 1.5)
					local ang = i / 6 * math.pi * 2
					local to = S.ground(Q + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1.5 + (i % 3) * 1.2)) + UP * 0.5
					S.fly(pot, Q + UP * 2, to, 0.35, 1.5, nil, 1)
				end
				S.fx("thud", { pos = Q, r = 5 })
				S.show("smoke", Q + UP, { c = cJ, n = 5 })
				local extra = math.min(6, st.ate)
				S.hit(u, Q, 5, (11 + extra) * k, { knock = 18, up = 16, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				S.anim(0.3, function(a)
					st.hi = 0.6 - 0.45 * a
					st.y = 2 - 2 * a
				end)
				S.say(Q + UP * 3, "E ORA HO DI NUOVO FAME...", cJ, 0.8)
			end },
			{ 3.3, function()
				S.fade(body, 0.25)
				S.fade(rim, 0.25)
				S.fade(patch, 0.25)
				S.fade(tie, 0.25)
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
				go(ps, item)
			end, "sacco_di_juta")
		end,
	}
end
