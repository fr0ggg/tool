-- NONTISCORDARDIME (stella Q, aura): chi lo annusa si scorda chi doveva attaccare, come sempre. In piu'
-- accanto al nemico spunta un nontiscordardime gigante che ha paura di essere dimenticato: "NON SCORDARTI
-- DI ME!". Attorno ai piedi del nemico sbuca un praticello di fiorellini celesti, uno dopo l'altro, "POP!
-- POP!" (il cerchio e' l'avviso). Tutti girano le loro faccine verso di lui e gridano in coro "RICORDATI DI
-- NOI!": il grido lo spinge via in una nuvola di petali, piu' confuso di prima.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(130, 190, 255)
	local YELLOW = Color3.fromRGB(255, 220, 70)
	local LEAF = Color3.fromRGB(80, 160, 80)
	local NF = 10

	local function chorus(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SKY
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = P - d * 3 + side * 5
		local L = 3.2
		local stem = S.part({ size = Vector3.new(0.4, 4, 0.4), color = LEAF, mat = "Grass", life = L, cf = CFrame.new(F + UP * 2) })
		local eye = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.2, 1.2), color = cY, life = L })
		local petals = {}
		for i = 1, 5 do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 0.5), color = cS, life = L })
		end
		-- i fiorellini del prato: g = quanto sono cresciuti, lean = quanto si piegano verso il nemico
		local buds = {}
		for i = 1, NF do
			local a = i * math.pi * 2 / NF
			buds[i] = {
				p = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.35), color = (i % 3 == 0) and cY or cS, neon = true, life = L }),
				at = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.6,
				g = 0,
			}
		end
		local st = { lean = 0, shout = 0 }
		S.loop(function(dt, t)
			if not eye.Parent then
				return false
			end
			local head = CFrame.lookAt(F + UP * 4.6, P + UP * 4.6) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.15)
			eye.CFrame = head * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 5 do
				petals[i].CFrame = head * CFrame.Angles(0, 0, i * math.pi * 2 / 5) * CFrame.new(0, 0.9, 0.05)
			end
			for i = 1, NF do
				local b = buds[i]
				local h = 0.3 + 1.2 * b.g + 0.25 * st.shout * math.sin(t * 30 + i)
				local pos = b.at + UP * h + (P - b.at) * 0.12 * st.lean
				b.p.CFrame = CFrame.lookAt(pos, Vector3.new(P.X, pos.Y, P.Z)) * CFrame.Angles(-0.5 * st.lean, 0, math.sin(t * 4 + i) * 0.2)
			end
			return true
		end, L)
		S.say(F + UP * 7, "NON SCORDARTI DI ME!", cS, 0.9)
		S.warn(P, 4, 1.4, c)
		for i = 1, NF do
			S.seq({ { 0.2 + i * 0.06, function()
				S.anim(0.2, function(a)
					buds[i].g = S.ease.back(a)
				end)
				if i % 3 == 1 then
					S.show("label", buds[i].at + UP * 2.5, { tx = "POP!", c = cS, size = 0.5 })
				end
			end } })
		end
		S.seq({
			{ 0.95, function()
				S.anim(0.3, function(a)
					st.lean = a
				end)
				S.show("glyphs", P + UP * 4, { tx = "!", c = cY, n = 4, mode = "rise" })
				S.say(F + UP * 7, "E NEMMENO DI LORO!", cY, 0.6)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				st.shout = 1
				S.show("label", P + UP * 6, { tx = "RICORDATI DI NOI!", c = cS, size = 1.3 })
				S.show("ring", P + UP, { c = cS, n = 3, r = 7 })
				S.show("confetti", P + UP * 3, { c = cS, c2 = cY, n = 18 })
				S.shake(P, 0.3)
				local _, list = S.hit(u, P, 4, 10 * k, { knock = 20, up = 6, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.5, 1, u)
				end
			end },
			{ 2.0, function()
				st.shout = 0
				S.say(P + UP * 3, "CI SIAMO ANCHE NOI!", cY, 0.6)
			end },
			{ 2.6, function()
				for _, p in ipairs({ stem, eye }) do
					S.fade(p, 0.4)
				end
				for i = 1, 5 do
					S.fade(petals[i], 0.4)
				end
				for i = 1, NF do
					S.fade(buds[i].p, 0.3)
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
			G.after(0.2, function()
				chorus(ps, item)
			end, "nontiscordardime")
		end,
	}
end
