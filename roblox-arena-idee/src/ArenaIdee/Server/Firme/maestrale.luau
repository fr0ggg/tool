-- MAESTRALE (stella I, scatto): col maestrale in poppa schizzi avanti come sempre, e sulla schiena ti si
-- gonfia una vela bianca. Il maestrale e' un vento lungo, costante e asciutto: niente strappi, niente gelo.
-- Fra te e il nemico il prato diventa una striscia di mare blu (l'avviso) e "VIRA!": tre creste di
-- schiuma, le "pecorelle", corrono in fila lungo la striscia e travolgono chi c'e'. Poi "CIELO PULITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 120, 200)
	local FOAM = Color3.fromRGB(245, 250, 255)
	local SUN = Color3.fromRGB(255, 220, 110)

	local function mistral(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or SEA)
		local white = item.colors[1] or FOAM
		-- la vela sulla schiena, gonfia di vento
		local mast = S.part({ size = Vector3.new(0.25, 6, 0.25), color = Color3.fromRGB(120, 85, 50), mat = "Wood", life = 2.8 })
		local sail = S.part({ shape = "Wedge", size = Vector3.new(0.2, 4.5, 3), color = white, mat = "Fabric", life = 2.8 })
		local st = { puff = 0 }
		S.loop(function(dt, t)
			if not (u.alive and u.root and mast.Parent) then
				S.remove(mast)
				S.remove(sail)
				return false
			end
			local cf = u.root.CFrame
			mast.CFrame = cf * CFrame.new(0, 2.5, 1)
			sail.CFrame = cf * CFrame.new(0, 2.7, 2.6 + st.puff) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.05)
			st.puff = math.min(0.6, st.puff + dt)
			return t < 2.6
		end, 2.8)
		S.say(u.model, "MAESTRALE IN POPPA!", white, 0.8)
		local L = 30
		local A, d
		S.seq({
			-- la striscia di mare verso il nemico
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local me = G.pos(u)
				d = G.flatDir(me, e and G.pos(e) or S.front(u, 14, ps.aim))
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				A = S.ground(me - d * 3)
				local mid = A + d * (L / 2)
				local lane = S.part({ size = Vector3.new(5, 0.2, L), color = c, mat = "Glass", transp = 0.4, life = 2.4, cf = S.face(mid + UP * 0.1, d) })
				S.fade(lane, 2.3)
				for i = 1, 3 do
					S.warn(S.ground(A + d * (6 + i * 7)), 3, 0.8, c)
				end
				S.show("glyphs", mid + UP * 2, { tx = "~", c = white, n = 8, mode = "orbit", r = 4, dur = 0.8 })
			end },
			-- VIRA! tre creste di schiuma in fila, una dopo l'altra, sempre alla stessa velocita'
			{ 1.1, function()
				if not (u.alive and A) then
					return
				end
				S.show("label", G.pos(u) + UP * 6, { tx = "VIRA!", c = white, size = 1.1 })
				for n = 1, 3 do
					G.after((n - 1) * 0.22, function()
						if not u.alive then
							return
						end
						local crest = S.part({ shape = "Wedge", size = Vector3.new(4.5, 1.8, 2.2), color = white, transp = 0.1, life = 1 })
						local seen = {}
						local prev = A + UP
						S.anim(0.7, function(a)
							local p = A + d * (L * a) + UP * (1 + math.sin(a * 18) * 0.25)
							if crest.Parent then
								crest.CFrame = S.face(p, d)
							end
							S.sweep(u, prev, p, 2.6, 4 * k, { knock = 22, up = 6, fx = item.fx, bag = bag }, seen)
							prev = p
						end, function()
							S.show("smoke", A + d * L + UP, { c = white, n = 3 })
							S.fade(crest, 0.25)
						end)
					end, "maestrale")
				end
			end },
			-- cielo pulito
			{ 2.4, function()
				if not (u.alive and A) then
					return
				end
				S.show("label", A + d * L + UP * 5, { tx = "CIELO PULITO!", c = SUN, size = 1.1 })
				S.show("sparkle", G.pos(u) + UP * 8, { c = SUN, n = 12 })
				S.show("spot", A + d * L, { c = SUN, r = 3, dur = 0.8 })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			mistral(ps, item)
		end,
	}
end
