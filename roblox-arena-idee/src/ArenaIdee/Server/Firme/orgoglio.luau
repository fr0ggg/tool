-- ORGOGLIO (stella K, potere): petto in fuori, e i colpi ti rimbalzano addosso come sempre. In piu' ti
-- vanti cosi' tanto ("GUARDATE CHE BRAVO!") che diventi un PALLONE GONFIATO: sopra la testa si gonfia un
-- palloncino d'oro con la coroncina e il naso all'insu'. Vola sopra il nemico e si gonfia ancora ("SONO IL
-- MIGLIORE!") dentro il cerchio d'avviso, finche' "POP!": scoppia in coriandoli e la coroncina cade: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local PURPLE = Color3.fromRGB(150, 80, 200)
	local BLACK = Color3.fromRGB(30, 30, 35)

	local function balloon(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cP = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cG)
		local life = 3
		S.say(u.model, "GUARDATE CHE BRAVO!", cG, 0.9)
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = cG, mat = "Glass", transp = 0.1, life = life })
		local eyeL = S.part({ size = Vector3.new(0.5, 0.12, 0.1), color = BLACK, life = life })
		local eyeR = S.part({ size = Vector3.new(0.5, 0.12, 0.1), color = BLACK, life = life })
		local nose = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cG:Lerp(Color3.new(1, 0.6, 0.4), 0.4), life = life })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = cP, life = life })
		local gems = {}
		for i = 1, 3 do
			gems[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cG, neon = true, life = life })
		end
		local cord = S.part({ size = Vector3.new(0.08, 1, 0.08), color = Color3.new(1, 1, 1), life = life })
		-- st.s = misura del palloncino, st.at = dove sta, st.crown = la corona cade per conto suo
		local st = { s = 1.5, at = nil, crownAt = nil }
		local d = S.dir(u, ps.aim)
		S.loop(function(dt, t)
			if not ball.Parent then
				if st.crownAt and band.Parent then
					band.CFrame = CFrame.new(st.crownAt) * CFrame.Angles(0, t * 3, math.pi / 2)
					for i = 1, 3 do
						local a = i * math.pi * 2 / 3 + t * 3
						gems[i].CFrame = CFrame.new(st.crownAt + Vector3.new(math.cos(a) * 0.6, 0.45, math.sin(a) * 0.6))
					end
					return t < life
				end
				return false
			end
			if not (u.alive and u.root) then
				return false
			end
			local hand = u.root.Position + UP * 1
			local at = st.at or (u.root.Position + UP * (4 + st.s * 0.5))
			local wob = math.sin(t * 9) * 0.04 * st.s
			local s = st.s * (1 + wob)
			ball.Size = Vector3.new(s, s, s)
			local f = S.face(at, d)
			ball.CFrame = f
			eyeL.CFrame = f * CFrame.new(-s * 0.18, s * 0.12, -s * 0.47) * CFrame.Angles(0, 0, 0.25)
			eyeR.CFrame = f * CFrame.new(s * 0.18, s * 0.12, -s * 0.47) * CFrame.Angles(0, 0, -0.25)
			nose.CFrame = f * CFrame.new(0, s * 0.02, -s * 0.5) * CFrame.Angles(0.6, 0, 0)
			local top = (f * CFrame.new(0, s * 0.5 + 0.2, 0)).Position
			band.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				local a = i * math.pi * 2 / 3
				gems[i].CFrame = CFrame.new(top + Vector3.new(math.cos(a) * 0.6, 0.45, math.sin(a) * 0.6))
			end
			local bottom = (f * CFrame.new(0, -s * 0.5, 0)).Position
			if st.at then
				cord.Transparency = 1
			else
				local L = math.max(0.2, (bottom - hand).Magnitude)
				cord.Size = Vector3.new(0.08, L, 0.08)
				cord.CFrame = CFrame.lookAt((bottom + hand) / 2, bottom) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			return t < life
		end, life)
		S.anim(0.5, function(a)
			st.s = 1.5 + 2.5 * S.ease.back(a)
		end)
		G.after(0.3, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 14))
			local from = u.root.Position + UP * 6
			local to = P + UP * 8
			st.at = from
			S.say(u.model, "SONO IL MIGLIORE!", cP, 0.9)
			S.anim(0.6, function(a)
				st.at = from:Lerp(to, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
			end)
			S.seq({
				{ 0.35, function()
					S.warn(P, 4.5, 1, c)
				end },
				{ 0.7, function()
					S.say(ball, "ANCORA PIU' BRAVO!", cG, 0.6)
					S.anim(0.6, function(a)
						st.s = 4 + 3.5 * a
					end)
				end },
				{ 1.35, function()
					if not u.alive then
						return
					end
					local pos = st.at or to
					st.crownAt = (pos + UP * (st.s * 0.5 + 0.2))
					S.show("label", pos + UP * 2, { tx = "POP!", c = cG, size = 1.5 })
					S.show("confetti", pos, { c = cG, c2 = cP, n = 18 })
					S.flash(pos, cG, 6)
					S.remove(ball)
					S.remove(eyeL)
					S.remove(eyeR)
					S.remove(nose)
					S.remove(cord)
					S.hit(u, P, 4.5, 8 * k, { knock = 25, up = 12, fx = item.fx, bag = bag })
					S.warn(P, 2.6, 0.6, cP)
					local c0 = st.crownAt
					S.anim(0.6, function(a)
						st.crownAt = c0:Lerp(P + UP * 3, a * a)
					end)
					S.say(u.model, "...OPS.", cP, 0.8)
				end },
				{ 1.95, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TOC!", c = cP, size = 1 })
					S.hit(u, P, 2.6, 3 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = bag })
				end },
				{ 2.3, function()
					S.fade(band, 0.3)
					for i = 1, 3 do
						S.fade(gems[i], 0.3)
					end
				end },
			})
		end, "orgoglio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			balloon(ps, item)
		end,
	}
end
