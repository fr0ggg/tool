-- PAVESE (stella J, shield): il muro portatile resta davanti a te. In piu' accanto si pianta un PAVESE
-- gigante dipinto: si apre uno sportellino e dalla feritoia spunta una balestra, "PRONTI...". Sotto il
-- nemico si accende il cerchio, poi "TAC! TAC! TAC!": tre quadrelli di fila. Lo sportello si richiude,
-- "CLAC!", la striscia a terra davanti al pavese si illumina... "ATTENTI, CADE!": il pavese si ribalta in
-- avanti come un portone e "PATAPUM!", schiaccia chi c'e' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(190, 40, 40)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local DARK = Color3.fromRGB(40, 30, 25)

	local function wall(ps, item)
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
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local me = S.ground(G.pos(u))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local W = me + d * 4
		local H = math.clamp((P - W).Magnitude + 1.5, 8, 15)
		local life = 4
		local board = S.part({ size = Vector3.new(7, H, 0.8), color = c1, mat = "Wood", life = life })
		local band = S.part({ size = Vector3.new(1.4, H, 0.9), color = c2, mat = "Wood", life = life })
		local slit = S.part({ size = Vector3.new(2, 1.4, 0.95), color = DARK, life = life })
		local door = S.part({ size = Vector3.new(2, 1.4, 0.3), color = WOOD, mat = "Wood", life = life })
		local stock = S.part({ size = Vector3.new(0.4, 0.4, 2.4), color = WOOD, mat = "Wood", life = life })
		local bow = S.part({ size = Vector3.new(2.6, 0.25, 0.25), color = DARK, mat = "Metal", life = life })
		local st = { rise = -H, tip = 0, door = 0, peek = 0 }
		local hy = 0.55 * H -- altezza della feritoia
		S.loop(function()
			if not board.Parent then
				return false
			end
			-- cardine in basso davanti: il pavese cade verso il nemico
			local base = CFrame.lookAt(W, W + d) * CFrame.new(0, st.rise, 0) * CFrame.Angles(-st.tip, 0, 0)
			board.CFrame = base * CFrame.new(0, H / 2, 0)
			band.CFrame = base * CFrame.new(0, H / 2, -0.05)
			slit.CFrame = base * CFrame.new(1.8, hy, -0.02)
			door.CFrame = base * CFrame.new(0.8, hy, -0.55) * CFrame.Angles(0, -st.door, 0) * CFrame.new(1, 0, 0)
			stock.CFrame = base * CFrame.new(1.8, hy, 0.6 - st.peek * 1.6)
			bow.CFrame = base * CFrame.new(1.8, hy, -0.2 - st.peek * 2)
			return true
		end, life)
		S.anim(0.3, function(a)
			st.rise = -H * (1 - S.ease.back(a))
		end)
		S.fx("build", { c = c1, pos = W, r = 4 })
		S.seq({
			{ 0.4, function()
				S.anim(0.25, function(a)
					st.door = a * 1.8
					st.peek = a
				end)
				S.say(board, "PRONTI...", c2, 0.7)
				S.warn(P, 3, 0.75, c)
			end },
			{ 1.15, function()
				-- tre quadrelli verso il punto bloccato
				for i = 0, 2 do
					G.after(i * 0.25, function()
						if not (u.alive and bow.Parent) then
							return
						end
						local from = bow.Position
						local to = P + UP * 2.5
						local bolt = S.part({ size = Vector3.new(0.2, 0.2, 1.6), color = DARK, mat = "Metal", life = 0.6 })
						local seen = {}
						local last = from
						S.anim(0.14, function(a)
							local p = from:Lerp(to, a)
							bolt.CFrame = CFrame.lookAt(p, to)
							S.sweep(u, last, p, 1.6, 4 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
							last = p
						end, function()
							S.remove(bolt)
							S.show("label", to + UP * (2 + i), { tx = "TAC!", c = c2, size = 0.8 })
						end)
					end, "pavese")
				end
			end },
			{ 2.0, function()
				S.anim(0.2, function(a)
					st.door = 1.8 * (1 - a)
					st.peek = 1 - a
				end)
				S.show("label", W + UP * (hy + 2), { tx = "CLAC!", c = c2, size = 0.8 })
				S.warn(W + d * (H / 2), H / 2 + 0.5, 0.8, c)
				S.say(W + UP * (H + 1), "ATTENTI, CADE!", c, 0.8)
			end },
			{ 2.8, function()
				if not (u.alive and board.Parent) then
					return
				end
				S.anim(0.35, function(a)
					st.tip = a * a * math.pi / 2
				end, function()
					S.line(u, W + d * 1, W + d * H, 3.5, 10 * k, { knock = 18, up = 6, stun = 0.4, fx = item.fx, bag = bag })
					S.fx("quake", { pos = W + d * (H / 2), r = 6 })
					S.show("label", W + d * (H / 2) + UP * 4, { tx = "PATAPUM!", c = c, size = 1.3 })
					S.show("smoke", W + d * (H / 2), { c = Color3.fromRGB(190, 170, 140), n = 8 })
					for _, p in ipairs({ board, band, slit, door, stock, bow }) do
						S.fade(p, 0.6)
					end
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
			wall(ps, item)
		end,
	}
end
