-- CALMA (stella K, potere): respiri, e via fuoco, veleno e confusione come sempre. In piu' sopra il nemico
-- compare una gigantesca PALLINA ANTISTRESS sorridente e due manone di nuvola la strizzano piano piano:
-- "STRIZZ... STRIZZ...", e a ogni strizzata la pallina si schiaccia e sbuffa calma. Alla terza strizzata
-- le scivola via dalle dita, "OPS!", e piomba sul nemico (il cerchio avvisa): "SQUISH!". "...SERENITA'."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(250, 250, 255)
	local INK = Color3.fromRGB(40, 50, 70)

	local function squeeze(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or Color3.fromRGB(150, 210, 255)
		local c = G.fxColor(item.fx, cS)
		S.say(u.model, "RESPIRA...", cS, 0.9)
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local L = 2.9
			local D = 3.2
			local ball = S.part({ shape = "Ball", size = Vector3.new(D, D, D), color = cS, mat = "SmoothPlastic", life = L })
			local eyes = {
				S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = INK, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = INK, life = L }),
			}
			local hands = {
				S.part({ shape = "Ball", size = Vector3.new(1.8, 2.4, 1.8), color = CLOUD, transp = 0.15, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(1.8, 2.4, 1.8), color = CLOUD, transp = 0.15, life = L }),
			}
			-- sq = strizzata (0..1), y = altezza, lock = bersaglio fermo, free = le mani si sono aperte
			local st = { at = P, y = 8, sq = 0, lock = false, free = false, spin = 0 }
			local f = G.flatDir(G.pos(u), P)
			if f.Magnitude < 0.1 then
				f = Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-f.Z, 0, f.X)
			S.loop(function(dt, t)
				if not ball.Parent then
					return false
				end
				if not st.lock and e and e.alive then
					st.at = S.ground(G.pos(e))
				end
				local w = D * (1 + 0.45 * st.sq)
				local h = D * (1 - 0.4 * st.sq)
				local cp = st.at + UP * st.y
				ball.Size = Vector3.new(w, h, h)
				ball.CFrame = S.face(cp, f) * CFrame.Angles(st.spin, 0, 0)
				for i = 1, 2 do
					local sg = (i == 1) and 1 or -1
					eyes[i].CFrame = CFrame.new(cp - f * (h / 2 - 0.1) + side * (0.5 * sg) + UP * 0.3)
					local gap = st.free and 4 or (w / 2 + 0.6)
					hands[i].CFrame = CFrame.new(cp + side * (gap * sg) + UP * 0.2)
				end
				return t < L
			end, L)
			local function press(n)
				S.anim(0.35, function(a)
					st.sq = math.sin(a * math.pi)
				end)
				if n < 3 then
					S.say(st.at + UP * 11, "STRIZZ...", CLOUD, 0.4)
					S.show("smoke", st.at + UP * 8, { c = CLOUD, n = 4 })
				end
			end
			S.seq({
				{ 0.1, function()
					press(1)
				end },
				{ 0.55, function()
					press(2)
					local list = S.targets(u.team, st.at, 4)
					for i = 1, #list do
						S.status(list[i].u, "slow", 1, 1, u)
					end
				end },
				{ 0.9, function()
					-- da qui il bersaglio e' fermo
					st.lock = true
					S.warn(st.at, 4, 0.75, c)
					S.show("bubble", st.at + UP * 12, { tx = "OMMM...", c = cS })
				end },
				{ 1.0, function()
					press(3)
				end },
				{ 1.25, function()
					st.free = true
					st.sq = 0
					S.say(st.at + UP * 11, "OPS!", cS, 0.5)
					S.anim(0.4, function(a)
						st.y = 8 - 6.4 * a * a
						st.spin = a * 4
					end)
				end },
				{ 1.65, function()
					if not u.alive then
						return
					end
					st.sq = 0.9
					S.show("label", st.at + UP * 6, { tx = "SQUISH!", c = cS, size = 1.3 })
					S.fx("poof", { c = cS, pos = st.at + UP, r = 4 })
					S.shake(st.at, 0.4)
					S.hit(u, st.at, 4, 11 * k, { knock = 14, up = 6, stun = 0.6, slow = 1.5, fx = item.fx, bag = bag })
					S.anim(0.5, function(a)
						st.sq = 0.9 * (1 - a)
						st.y = 1.6 + math.sin(a * math.pi) * 3
					end)
				end },
				{ 2.3, function()
					S.say(st.at + UP * 4, "...SERENITA'.", cS, 0.7)
					S.fade(ball, 0.4)
					for i = 1, 2 do
						S.fade(eyes[i], 0.4)
						S.fade(hands[i], 0.3)
					end
				end },
			})
		end, "calma")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			squeeze(ps, item)
		end,
	}
end
