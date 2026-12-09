-- NASO (stella R, force): l'annusata che risucchia resta. Al primo colpo e poi ogni quattro sopra il nemico
-- compare un NASONE gigante tondo che si guarda attorno curioso: "SNIF? SNIF SNIF...". Poi fa
-- un'inspirata lunghissima, "SNIIIIF!", si gonfia come un palloncino e il nemico viene tirato su in aria
-- verso di lui (il cerchio e' l'avviso). Il naso trema, "AH... AH...", tutti aspettano lo starnuto... e
-- invece: "HONK!", una trombettata da clown che lo spara lontano tra coriandoli e note musicali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(245, 175, 150)
	local DARK = Color3.fromRGB(120, 60, 60)

	local function honk(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		local k = S.mul(item)
		local s = math.clamp(item.size or 1, 0.8, 1.5)
		local skin = item.colors[1] or SKIN
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 150))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.2
		local bulb = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3) * s, color = skin, life = L })
		local bridge = S.part({ size = Vector3.new(1.6, 3.4, 1.6) * s, color = skin, life = L })
		local wingL = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7) * s, color = skin, life = L })
		local wingR = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7) * s, color = skin, life = L })
		local holeL = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * s, color = DARK, life = L })
		local holeR = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * s, color = DARK, life = L })
		local st = { yaw = 0, puff = 1, sq = 0, h = 20 }
		S.loop(function(dt, t)
			if not bulb.Parent then
				return false
			end
			local c0 = P + UP * st.h
			local f = CFrame.lookAt(c0, c0 - d) * CFrame.Angles(0, st.yaw, 0)
			local p = st.puff
			local b = 3 * s * p
			bulb.Size = Vector3.new(b * (1 + st.sq), b * (1 - st.sq), b)
			bulb.CFrame = f * CFrame.new(0, 0, -0.6 * s)
			bridge.CFrame = f * CFrame.new(0, 1.9 * s, 0.3 * s) * CFrame.Angles(-0.35, 0, 0)
			wingL.Size = Vector3.new(1.7, 1.7, 1.7) * s * p
			wingR.Size = wingL.Size
			wingL.CFrame = f * CFrame.new(-1.5 * s * p, -0.5 * s, 0)
			wingR.CFrame = f * CFrame.new(1.5 * s * p, -0.5 * s, 0)
			holeL.CFrame = f * CFrame.new(-0.7 * s * p, -1.35 * s * p, -0.5 * s)
			holeR.CFrame = f * CFrame.new(0.7 * s * p, -1.35 * s * p, -0.5 * s)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.h = 20 - 11 * S.ease.out(a)
		end)
		S.say(P + UP * 13, "SNIF? SNIF SNIF...", skin, 0.7)
		S.anim(0.6, function(a)
			st.yaw = 0.6 * math.sin(a * math.pi * 3)
		end)
		S.seq({
			{ 0.6, function()
				S.warn(P, 4, 0.7, c)
				S.show("label", P + UP * 13, { tx = "SNIIIIF!", c = c, size = 1 })
				S.anim(0.7, function(a)
					st.puff = 1 + 0.45 * a
				end)
				S.show("ring", P + UP * 6, { c = Color3.new(1, 1, 1), r = 4 })
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				-- l'inspirata lo tira su verso le narici
				S.hit(u, P, 4, 3 * k, { knock = 1, up = 28, fx = item.fx, bag = w })
				S.show("glyphs", P + UP * 4, { tx = "~", c = Color3.new(1, 1, 1), n = 6, mode = "rise" })
				S.warn(P, 5, 1.0, c)
			end },
			{ 1.45, function()
				S.say(P + UP * 14, "AH...", skin, 0.4)
				S.anim(0.8, function(a)
					st.sq = 0.06 * math.sin(a * math.pi * 14)
				end)
			end },
			{ 1.85, function()
				S.say(P + UP * 14, "AH... AH...", skin, 0.4)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.sq = 0.35 * a
					st.puff = 1.45 - 0.45 * a
				end, function()
					S.anim(0.3, function(a)
						st.sq = 0.35 * (1 - a)
					end)
				end)
				S.show("label", P + UP * 8, { tx = "HONK!", c = Color3.fromRGB(255, 230, 60), size = 1.5 })
				S.show("glyphs", P + UP * 5, { tx = "♪♫", c = c, n = 8, mode = "burst" })
				S.show("confetti", P + UP * 4, { c = c, n = 16 })
				S.fx("blast", { c = c, pos = P + UP * 2, r = 5 })
				S.hit(u, P, 5, 8 * k, { knock = 42, up = 6, stun = 0.5, fx = item.fx, bag = w })
			end },
			{ 2.8, function()
				for _, p in ipairs({ bulb, bridge, wingL, wingR, holeL, holeR }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.nasT or -10) < 3.2 then
				return
			end
			w.nasT = G.now()
			honk(ps, item, w)
		end,
	}
end
