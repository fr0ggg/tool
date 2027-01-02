-- GENTILEZZA (stella R, shoot): i complimenti gentili incantano il nemico e a te ridanno vita, come sempre.
-- Al primo colpo e poi ogni tre, ai due lati del nemico spuntano due SIGNORI GENTILISSIMI col cilindro che
-- non la smettono piu' di ringraziarsi a inchini: "GRAZIE!", "PREGO!". Per farlo accomodare srotolano un
-- TAPPETINO a righe proprio sotto i suoi piedi (il cerchio e' l'avviso): il rotolo gli passa sotto, "OPLA'!".
-- Poi "NO, GRAZIE A LEI!", doppio inchino... e uno dei due, per sistemarlo meglio, tira il tappetino con
-- un colpo secco: "ZAC!", il nemico fa una piroetta in aria, tutto incantato da tanta educazione.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 180)
	local SUITS = { Color3.fromRGB(70, 110, 200), Color3.fromRGB(120, 180, 90) }
	local SKIN = Color3.fromRGB(255, 220, 190)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local GAP = 5.5

	local function polite(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.gentT = G.now() + 3.4
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cP)
		local L = 3.3
		local men = {}
		for i = 1, 2 do
			men[i] = {
				body = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.6, 1.6), color = SUITS[i], life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = SKIN, life = L }),
				brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2, 2), color = BLACK, life = L }),
				hat = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = BLACK, life = L }),
				bow = 0,
			}
		end
		local rug = S.part({ size = Vector3.new(0.1, 0.15, 3), color = cP, mat = "Fabric", life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.9, 0.9), color = item.colors[2] or Color3.fromRGB(255, 255, 255), mat = "Fabric", life = L })
		G.after(0.15, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local A, B = P + side * (GAP - 1.5), P - side * (GAP - 1.5)
			-- st.un = quanto e' srotolato (0..1), st.slide = di quanto e' stato tirato via
			local st = { rise = 0, un = 0, slide = 0 }
			S.loop(function()
				if not men[1].body.Parent then
					return false
				end
				for i = 1, 2 do
					local m = men[i]
					local sx = (i == 1) and 1 or -1
					local hip = P + side * sx * GAP + UP * (2 - 6 * (1 - st.rise))
					local cf = CFrame.lookAt(hip, hip - side * sx) * CFrame.Angles(-m.bow * 1.3, 0, 0)
					m.body.CFrame = cf * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					m.head.CFrame = cf * CFrame.new(0, 3.6, 0)
					m.brim.CFrame = cf * CFrame.new(0, 4.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					m.hat.CFrame = cf * CFrame.new(0, 4.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				local off = side * st.slide
				local endp = A:Lerp(B, st.un)
				local len = math.max(0.1, (endp - A).Magnitude)
				rug.Size = Vector3.new(len, 0.15, 3)
				rug.CFrame = CFrame.lookAt((A + endp) / 2 + off + UP * 0.1, (A + endp) / 2 + off + UP * 0.1 + d)
				roll.Size = Vector3.new(3, 0.9 - 0.5 * st.un, 0.9 - 0.5 * st.un)
				roll.CFrame = CFrame.lookAt(endp + off + UP * 0.45, endp + off + UP * 0.45 + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.un * 12, 0, 0)
				return true
			end, L)
			S.anim(0.35, function(a)
				st.rise = S.ease.back(a)
			end)
			local function bow(i, word, deep)
				S.say(men[i].head, word, cP, 0.6)
				S.anim(0.2, function(a)
					men[i].bow = a * (deep and 1 or 0.6)
				end, function()
					S.anim(0.3, function(a)
						men[i].bow = (1 - a) * (deep and 1 or 0.6)
					end)
				end)
			end
			S.seq({
				{ 0.4, function()
					bow(1, "GRAZIE!")
				end },
				{ 0.5, function()
					S.warn(P, 3.2, 0.95, c)
				end },
				{ 0.75, function()
					bow(2, "PREGO!")
				end },
				{ 1.0, function()
					S.anim(0.5, function(a)
						st.un = a
					end)
				end },
				{ 1.25, function()
					if u.alive then
						S.show("label", P + UP * 5, { tx = "OPLA'!", c = cP, size = 0.9 })
						S.hit(u, P, 3.2, 4 * k, { knock = 3, up = 6, fx = item.fx, bag = w })
					end
				end },
				{ 1.6, function()
					S.show("label", P + UP * 8, { tx = "NO, GRAZIE A LEI!", c = cP, size = 1.1 })
					bow(1, "INCHINO!", true)
					bow(2, "INCHINO!", true)
					S.warn(P, 3.6, 0.65, c)
				end },
				{ 2.25, function()
					if not u.alive then
						return
					end
					S.say(men[1].head, "PERMESSO...", cP, 0.6)
					S.anim(0.25, function(a)
						st.slide = 9 * S.ease.out(a)
					end)
					S.show("label", P + UP * 6, { tx = "ZAC!", c = c, size = 1.4 })
					S.show("glyphs", P + UP * 4, { tx = "?", c = cP, n = 3, dur = 0.8 })
					local n, list = S.hit(u, P, 3.6, 9 * k, { knock = 4, up = 20, fx = item.fx, bag = w })
					for j = 1, #list do
						local t = list[j].u
						S.status(t, "charm", 1)
						if t.alive then
							G.knock(t, side * 30)
						end
					end
				end },
				{ 2.7, function()
					S.anim(0.3, function(a)
						st.rise = 1 - a
					end)
					S.fade(rug, 0.3)
					S.fade(roll, 0.3)
				end },
			})
		end, "gentilezza")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.gentT or 0) then
				return
			end
			polite(ps, item, w)
		end,
	}
end
