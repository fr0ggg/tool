-- RANA A CARICA (stella N, throw): la ranocchia di latta che rimbalza da un nemico all'altro resta. Al
-- primo lancio e poi ogni quattro arriva anche la sua sorella da bagnetto: sotto il nemico si allarga una
-- POZZANGHERA (l'avviso), la rana gira la chiavetta "CRIC CRIC!", ci si tuffa "SPLASH!" e nuota a rana
-- tutt'attorno a lui facendo le onde. Poi si gira, ritira le zampe... "CALCIO A RANA!": una doppia
-- zampata che lo spedisce fuori dalla pozza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(90, 170, 255)
	local GREEN = Color3.fromRGB(80, 190, 70)
	local KEY = Color3.fromRGB(240, 200, 60)
	local count = setmetatable({}, { __mode = "k" })

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 1
			rec.expires = G.now() + 1
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local ps = rec.ps or u
			count[ps] = (count[ps] or 0) + 1
			if count[ps] % 4 ~= 1 then
				return
			end
			rec.life = 4
			rec.expires = G.now() + 4
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cK = item.colors[2] or KEY
			local c = G.fxColor(item.fx, WATER)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u)) + dir * 2.5
				local L = 3.6
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = c, transp = 0.35, life = L, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				S.anim(0.4, function(a)
					if pool.Parent then
						pool.Size = Vector3.new(0.2, 10 * S.ease.back(a), 10 * S.ease.back(a))
					end
				end)
				S.warn(P, 5, 1.0, c)
				local ok, frog = pcall(S.model, item, { height = 2 })
				if not ok or not frog then
					frog = S.part({ size = Vector3.new(1.6, 1, 2), color = cG })
				end
				S.remove(frog, L)
				local key = S.part({ size = Vector3.new(0.15, 0.7, 0.7), color = cK, mat = "Metal", life = L })
				local legs = {}
				for i = 1, 2 do
					legs[i] = S.part({ size = Vector3.new(0.4, 0.3, 1.6), color = cG, life = L })
				end
				-- kick: 0 = zampe dentro, 1 = zampe tese; swim = bracciate
				local st = { cf = S.face(O + UP * 0.8, dir), kick = 0.3, keySpd = 25, swim = false }
				S.loop(function(dt, t)
					if not (key.Parent and frog.Parent) then
						return false
					end
					S.place(frog, st.cf)
					key.CFrame = st.cf * CFrame.new(0, 0.9, 0.3) * CFrame.Angles(t * st.keySpd, 0, 0)
					local kk = st.swim and (0.5 + 0.5 * math.sin(t * 12)) or st.kick
					for i = 1, 2 do
						local sg = (i == 1) and 1 or -1
						legs[i].CFrame = st.cf * CFrame.new(sg * (0.5 + kk * 0.5), -0.3, 1 + kk * 0.9) * CFrame.Angles(0, sg * (0.6 - kk * 0.6), 0)
					end
					return true
				end, L)
				S.say(key, "CRIC CRIC!", cK, 0.5)
				G.after(0.4, function()
					if not frog.Parent then
						return
					end
					local from = st.cf.Position
					local to = P + Vector3.new(3, 0.5, 0)
					local d = G.flatDir(from, to)
					S.anim(0.5, function(a)
						st.cf = S.face(from:Lerp(to, a) + UP * math.sin(a * math.pi) * 5, d) * CFrame.Angles(-a * 6.28, 0, 0)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SPLASH!", c = c, size = 1 })
						S.fx("geyser", { c = c, pos = to, r = 2 })
						S.hit(u, P, 5, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						-- giro a nuoto attorno al nemico
						st.swim = true
						S.anim(1.1, function(a)
							local an = a * 2 * math.pi
							local p = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 3 + UP * 0.4
							st.cf = S.face(p, Vector3.new(-math.sin(an), 0, math.cos(an)))
						end, function()
							st.swim = false
							st.kick = 0
							st.keySpd = 60
							-- si gira di schiena verso il nemico e carica le zampe
							local p = st.cf.Position
							st.cf = S.face(p, G.flatDir(P, p))
							S.warn(P, 3.5, 0.6, c)
							S.say(frog, "UNO... DUE...", cG, 0.6)
							G.after(0.6, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								st.kick = 1
								S.show("label", P + UP * 6, { tx = "CALCIO A RANA!", c = cG, size = 1.3 })
								S.fx("blast", { c = c, pos = P, r = 3.5 })
								S.hit(u, P, 3.5, 8 * k, { knock = 40, up = 6, fx = item.fx, bag = rec })
								G.after(0.4, function()
									if frog.Parent then
										S.fade(frog, 0.4)
									end
									if pool.Parent then
										S.fade(pool, 0.5)
									end
								end, "rana via")
							end, "rana calcio")
						end)
					end)
				end, "rana tuffo")
			end, "rana mira")
		end,
	}
end
