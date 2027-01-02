-- SALVATAGGIO EROICO (stella Q, buff): rimetti in piedi tutti quelli vicini, come sempre. In piu' sopra il
-- nemico compare una clessidra rossa e oro: la sabbia scende, "3... 2... 1..." (il cerchio e' l'avviso), e
-- all'ULTIMO SECONDO arriva in picchiata un cuore gigante che lo raccoglie al volo: "PRESO!". Il cuore lo
-- porta su, gira su se stesso tutto contento e scoppia in una pioggia di cuoricini: "TUTTI SALVI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 70)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local GLASS = Color3.fromRGB(220, 240, 255)
	local SAND = Color3.fromRGB(245, 215, 130)
	local HS = 1.5

	local function rescue(ps, item)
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
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.6
		-- clessidra: due dischi d'oro, due bolle di vetro, la sabbia che passa da sopra a sotto
		local discT = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = cG, mat = "Metal", life = L })
		local discB = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = cG, mat = "Metal", life = L })
		local glT = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = GLASS, transp = 0.6, mat = "Glass", life = L })
		local glB = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = GLASS, transp = 0.6, mat = "Glass", life = L })
		local sdT = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = SAND, life = L })
		local sdB = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = SAND, life = L })
		local st = { y = 18, sand = 0, wob = 0, hpos = nil, hspin = 0 }
		-- cuore: due palle e un rombo
		local hb1 = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * HS, color = cR, life = L })
		local hb2 = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * HS, color = cR, life = L })
		local hd = S.part({ size = Vector3.new(2.2 * HS, 2.2 * HS, 1.6 * HS), color = cR, life = L })
		local hide = CFrame.new(0, -500, 0)
		hb1.CFrame = hide
		hb2.CFrame = hide
		hd.CFrame = hide
		S.loop(function(dt, t)
			if not discT.Parent then
				return false
			end
			local base = CFrame.new(P + UP * st.y) * CFrame.Angles(0, t * 1.5, math.sin(t * 30) * 0.08 * st.wob)
			local up = math.pi / 2
			discT.CFrame = base * CFrame.new(0, 2.1, 0) * CFrame.Angles(0, 0, up)
			discB.CFrame = base * CFrame.new(0, -2.1, 0) * CFrame.Angles(0, 0, up)
			glT.CFrame = base * CFrame.new(0, 0.95, 0)
			glB.CFrame = base * CFrame.new(0, -0.95, 0)
			local a = 1.6 * (1 - st.sand) + 0.1
			local b = 1.6 * st.sand + 0.1
			sdT.Size = Vector3.new(a, a, a)
			sdT.CFrame = base * CFrame.new(0, 0.95, 0)
			sdB.Size = Vector3.new(b, b, b)
			sdB.CFrame = base * CFrame.new(0, -1.75 + b / 2, 0)
			if st.hpos then
				local F = CFrame.lookAt(st.hpos, st.hpos + d) * CFrame.Angles(0, st.hspin, 0)
				hb1.CFrame = F * CFrame.new(-0.85 * HS, 0.55 * HS, 0)
				hb2.CFrame = F * CFrame.new(0.85 * HS, 0.55 * HS, 0)
				hd.CFrame = F * CFrame.new(0, -0.45 * HS, 0) * CFrame.Angles(0, 0, math.pi / 4)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = 18 - 9 * S.ease.back(a)
		end)
		S.say(P + UP * 13, "ULTIMO SECONDO...", cG, 0.9)
		S.warn(P, 4, 1.45, c)
		S.show("count", P + UP * 11, { n = 3, tx = "ADESSO!", c = cR, c2 = cG, dur = 1.4 })
		S.anim(1.3, function(a)
			st.sand = a
			st.wob = a
		end)
		local from = G.pos(u) + UP * 10 - d * 4
		S.seq({
			-- il cuore parte in picchiata da dietro di te
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.anim(0.45, function(a)
					local p = from:Lerp(P + UP * 2.5, a)
					st.hpos = p + UP * math.sin(a * math.pi) * 3
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PRESO!", c = cR, size = 1.3 })
				S.show("sparkle", P + UP * 3, { c = cG, n = 10 })
				S.hit(u, P, 4, 4 * k, { knock = 2, up = 14, stun = 0.8, fx = item.fx, bag = bag })
				S.fade(discT, 0.3)
				S.fade(discB, 0.3)
				S.fade(glT, 0.3)
				S.fade(glB, 0.3)
				S.fade(sdT, 0.3)
				S.fade(sdB, 0.3)
				S.warn(P, 4.5, 0.85, c)
				local h0 = st.hpos
				S.anim(0.8, function(a)
					st.hpos = h0 + UP * 6 * S.ease.out(a)
					st.hspin = a * math.pi * 4
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				local hp = st.hpos or (P + UP * 8)
				S.show("label", hp + UP * 3, { tx = "TUTTI SALVI!", c = cG, size = 1.4 })
				S.show("glyphs", hp, { tx = "♥", c = cR, n = 12, mode = "burst" })
				S.show("confetti", hp, { c = cR, c2 = cG, n = 14 })
				S.hit(u, P, 4.5, 6 * k, { knock = 8, up = 24, fx = item.fx, bag = bag })
				S.fade(hb1, 0.25)
				S.fade(hb2, 0.25)
				S.fade(hd, 0.25)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				rescue(ps, item)
			end, "salvataggio_eroico")
		end,
	}
end
