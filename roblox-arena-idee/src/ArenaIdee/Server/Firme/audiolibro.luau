-- AUDIOLIBRO (stella P, aura): la voce calma che rimette in sesto te e gli amici resta. In piu' per terra
-- si stende la BARRA DI AVANZAMENTO del racconto, da te fino al nemico, con tre tacche dei capitoli (la barra
-- accesa e' l'avviso). Il pallino bianco scorre lungo la barra e ogni tacca che tocca salta su come un
-- paletto: "CAPITOLO 1!", "CAPITOLO 2!", "CAPITOLO 3!". Sotto il nemico intanto si apre un librone
-- sdraiato per terra: "ULTIMO CAPITOLO..." e le copertine si chiudono di colpo su di lui: "FINE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(45, 40, 55)
	local PAGE = Color3.fromRGB(245, 238, 215)
	local MARKS = { 0.3, 0.55, 0.8 }

	local function story(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or Color3.fromRGB(150, 80, 220)
		local cN = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cV)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		A = A + d * 2.5
		local len = math.max(4, (P - A).Magnitude)
		local function at(f)
			return A + d * (len * f) + UP * 0.12
		end
		local bar = S.part({ size = Vector3.new(1, 0.15, len), color = cN, cf = S.face((A + at(1)) / 2, d), life = L })
		local fill = S.part({ size = Vector3.new(1.1, 0.2, 0.1), color = c, neon = true, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = Color3.new(1, 1, 1), neon = true, life = L })
		local notch = {}
		for i = 1, 3 do
			notch[i] = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, cf = CFrame.new(at(MARKS[i])), life = L })
		end
		local st = { f = 0 }
		S.loop(function()
			if not knob.Parent then
				return false
			end
			local l = math.max(0.1, len * st.f)
			fill.Size = Vector3.new(1.1, 0.2, l)
			fill.CFrame = S.face(A + d * (l / 2) + UP * 0.14, d)
			knob.CFrame = CFrame.new(at(st.f) + UP * 0.8)
			return u.alive
		end, L)
		S.say(knob, "PLAY", cV, 0.6)
		S.warn(P, 3.2, 0.6, c)
		local done = { false, false, false }
		local seen = {}
		local prev = at(0)
		G.after(0.6, function()
			S.anim(1.5, function(a)
				st.f = a * 0.85
				local p = at(st.f) + UP * 0.8
				if u.alive then
					S.sweep(u, prev, p, 1.6, 3 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
				end
				prev = p
				for i = 1, 3 do
					if not done[i] and st.f >= MARKS[i] then
						done[i] = true
						local q = at(MARKS[i])
						local n = notch[i]
						S.anim(0.15, function(b)
							n.Size = Vector3.new(0.6, 0.6 + 3 * b, 0.6)
							n.CFrame = CFrame.new(q + UP * (1.5 * b))
						end)
						S.show("label", q + UP * 5, { tx = "CAPITOLO " .. i .. "!", c = c, size = 0.8 })
						if u.alive then
							S.hit(u, q, 2.2, 2 * k, { up = 10, fx = item.fx, bag = bag })
						end
					end
				end
			end)
		end, "audiolibro barra")
		-- il librone sdraiato sotto il nemico: le copertine si chiudono come una tagliola di carta
		G.after(1.3, function()
			if not u.alive then
				return
			end
			local Q = S.ground(e.alive and G.pos(e) or P)
			local hinge = CFrame.lookAt(Q + UP * 0.25, Q + UP * 0.25 + d)
			local W = 3.6
			local covers, pages = {}, {}
			for i = 1, 2 do
				covers[i] = S.part({ size = Vector3.new(W, 0.3, 4.6), color = cV, life = 2.2 })
				pages[i] = S.part({ size = Vector3.new(W - 0.3, 0.2, 4.2), color = PAGE, mat = "Fabric", life = 2.2 })
			end
			local function pose(th)
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					local cf = hinge * CFrame.Angles(0, 0, s * th) * CFrame.new(s * W / 2, 0, 0)
					covers[i].CFrame = cf
					pages[i].CFrame = cf * CFrame.new(-s * 0.1, 0.22, 0)
				end
			end
			pose(0)
			S.say(Q + UP * 6, "ULTIMO CAPITOLO...", cV, 0.7)
			S.warn(Q, 3.2, 0.75, c)
			G.after(0.75, function()
				S.anim(0.15, function(a)
					pose(a * a * math.pi / 2)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 6, { tx = "FINE!", c = c, size = 1.4 })
					S.fx("thud", { pos = Q, r = 3 })
					S.hit(u, Q, 3.2, 8 * k, { stun = 0.7, knock = 10, fx = item.fx, bag = bag })
				end)
			end, "audiolibro chiude")
			G.after(1.6, function()
				for i = 1, 2 do
					S.fade(covers[i], 0.3)
					S.fade(pages[i], 0.3)
				end
			end, "audiolibro via")
		end, "audiolibro libro")
		G.after(3.1, function()
			S.say(u.model, "...CONTINUA", cV, 0.6)
			S.fade(bar, 0.3)
			S.fade(fill, 0.3)
			S.fade(knob, 0.3)
			for i = 1, 3 do
				S.fade(notch[i], 0.3)
			end
		end, "audiolibro fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				story(ps, item)
			end, "audiolibro")
		end,
	}
end
