-- INTANGIBILITA' (stella K, transform): diventi impalpabile come sempre. In piu' una tua copia fantasma,
-- tutta trasparente, passa ATTRAVERSO il nemico tre volte, da tre lati diversi, disegnando una stella per
-- terra (prima di ogni passaggio si accende la striscia): "FIUU!". Ogni passaggio gli lascia un brivido
-- gelato addosso... e al terzo il fantasma gli spunta davanti all'improvviso: "BU!", e lui salta dallo spavento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MIST = Color3.fromRGB(190, 230, 255)

	local function passes(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[1] or MIST)
		local ghost = S.model(item, { height = 4 })
		S.remove(ghost, 3.9)
		for _, p in ipairs(ghost:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Transparency = math.max(p.Transparency, 0.55)
			end
		end
		local st = { pos = G.pos(u) + UP * 2, dir = G.flatDir(G.pos(u), G.pos(e)) }
		if st.dir.Magnitude < 0.1 then
			st.dir = Vector3.new(0, 0, -1)
		end
		S.loop(function(dt, t)
			if not (ghost and ghost.Parent) then
				return false
			end
			S.place(ghost, S.face(st.pos + UP * math.sin(t * 6) * 0.3, st.dir))
			return true
		end, 3.9)
		S.say(ghost, "UUUH...", c, 0.6)
		local base = math.random() * math.pi * 2
		for i = 1, 3 do
			local t0 = 0.15 + (i - 1) * 0.65
			local A, B, P
			S.seq({
				{ t0, function()
					if not (u.alive and ghost.Parent) then
						return
					end
					P = S.ground(e.alive and G.pos(e) or st.pos)
					local a = base + (i - 1) * math.pi * 2 / 3
					local v = Vector3.new(math.cos(a), 0, math.sin(a))
					A = P - v * 9
					B = P + v * 9
					S.part({ size = Vector3.new(2.6, 0.1, 18), color = c, neon = true, transp = 0.55, life = 1.1, cf = CFrame.lookAt(P + UP * 0.08, P + UP * 0.08 + v) })
				end },
				{ t0 + 0.2, function()
					if not (u.alive and A and ghost.Parent) then
						return
					end
					local from = st.pos
					S.anim(0.3, function(x)
						st.pos = from:Lerp(A + UP * 2, x)
						st.dir = (B - A).Unit
					end)
				end },
				{ t0 + 0.55, function()
					if not (u.alive and A and ghost.Parent) then
						return
					end
					local seen = {}
					local prev = A + UP * 2
					S.say(ghost, "FIUU!", c, 0.4)
					S.anim(0.25, function(x)
						st.pos = A:Lerp(B, x) + UP * 2
						S.sweep(u, prev, st.pos, 2.4, 3 * k, { knock = 4, slow = 1, fx = item.fx, bag = bag }, seen)
						prev = st.pos
					end)
					S.show("glyphs", P + UP * 3, { tx = "*", c = c, n = 3 })
				end },
			})
		end
		local Pb
		S.seq({
			{ 2.3, function()
				if not (u.alive and ghost.Parent) then
					return
				end
				Pb = S.ground(e.alive and G.pos(e) or st.pos)
				S.warn(Pb, 3.5, 0.65, c)
				local from = st.pos
				local d = G.flatDir(from, Pb)
				S.anim(0.3, function(x)
					st.pos = from:Lerp(Pb - d * 2 + UP * 1.5, S.ease.inOut(x))
					st.dir = d.Magnitude > 0.1 and d or st.dir
				end)
			end },
			{ 2.95, function()
				if not (u.alive and Pb) then
					return
				end
				S.show("label", Pb + UP * 6, { tx = "BU!", c = c, size = 1.5 })
				S.show("flash", Pb, { c = Color3.new(1, 1, 1), r = 14 })
				if ghost.Parent then
					S.grow(ghost, 1, 1.7, 0.15)
				end
				local _, list = S.hit(u, Pb, 3.5, 7 * k, { knock = 18, up = 16, stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "!?", c = c, n = 4 })
				end
			end },
			{ 3.3, function()
				if ghost and ghost.Parent then
					S.fx("poof", { c = c, pos = st.pos, r = 3 })
					S.fade(ghost, 0.4)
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
			G.after(0.1, function()
				passes(ps, item)
			end, "intangibilita")
		end,
	}
end
