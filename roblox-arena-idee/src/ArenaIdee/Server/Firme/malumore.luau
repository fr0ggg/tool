-- MALUMORE (stella K, colpo): la nuvoletta del malumore segue il nemico e gli piove in testa, come sempre.
-- In piu' sopra di lui compare la LUNA STORTA: una falce di luna tutta inclinata, con il broncio, che
-- brontola "CHE GIORNATACCIA!" e "UFF! UFF!". Poi si lascia cadere sulla schiena, "TUMP!", e si mette a
-- dondolare come una sedia a dondolo sopra di lui (cerchio d'avviso) fino al "TUMP-TUMP!" finale. Alla
-- fine si raddrizza, il broncio diventa un sorriso: "...MI E' PASSATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOON = Color3.fromRGB(250, 230, 150)
	local BLACK = Color3.fromRGB(40, 40, 55)
	local N = 7
	local R = 2.6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = item.colors[3] or MOON
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 190, 255))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local life = 3.4
				local balls = {}
				for i = 1, N do
					local a = -1.75 + (i - 1) / (N - 1) * 3.5
					local s = 0.7 + 1.1 * math.cos(a / 2)
					balls[i] = { p = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = cM, mat = "Neon", life = life }),
						off = CFrame.new(math.sin(a) * R, -math.cos(a) * R, 0) }
				end
				local eye = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK, life = life })
				local brow = S.part({ size = Vector3.new(0.7, 0.15, 0.1), color = BLACK, life = life })
				local mL = S.part({ size = Vector3.new(0.45, 0.14, 0.1), color = BLACK, life = life })
				local mR = S.part({ size = Vector3.new(0.45, 0.14, 0.1), color = BLACK, life = life })
				-- st.y = altezza del centro, st.roll = inclinazione, st.mood = -1 broncio / +1 sorriso
				local st = { y = 10, roll = math.pi / 2 + 0.6, mood = -1, rock = 0 }
				S.loop(function(dt, t)
					if not eye.Parent then
						return false
					end
					local wob = (st.rock == 0) and math.sin(t * 7) * 0.08 or math.sin(t * 6.5) * 0.55 * st.rock
					local cf = S.face(P + UP * st.y, d) * CFrame.Angles(0, 0, st.roll + wob)
					for i = 1, N do
						balls[i].p.CFrame = cf * balls[i].off
					end
					local mid = CFrame.new(0, -R, 0)
					eye.CFrame = cf * mid * CFrame.new(0.35, 0.35, -0.85)
					brow.CFrame = cf * mid * CFrame.new(0.35, 0.65, -0.88) * CFrame.Angles(0, 0, 0.45 * -st.mood)
					local tilt = 0.5 * st.mood
					mL.CFrame = cf * mid * CFrame.new(-0.2, -0.3, -0.9) * CFrame.Angles(0, 0, -tilt)
					mR.CFrame = cf * mid * CFrame.new(0.2, -0.3, -0.9) * CFrame.Angles(0, 0, tilt)
					return t < life
				end, life)
				S.say(P + UP * 13, "CHE GIORNATACCIA!", cM, 1)
				S.warn(P, 3.8, 0.8, c)
				S.seq({
					{ 0.4, function()
						S.say(P + UP * 12, "UFF! UFF!", c, 0.5)
					end },
					-- si lascia cadere sulla schiena
					{ 0.55, function()
						local r0 = st.roll
						S.anim(0.25, function(a)
							st.y = 10 - (10 - (R + 0.8)) * a * a
							st.roll = r0 * (1 - a)
						end)
					end },
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUMP!", c = cM, size = 1.1 })
						S.shake(P, 0.5)
						S.hit(u, P, 3.8, 5 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
						st.rock = 1
					end },
					{ 1.3, function()
						S.say(P + UP * 7, "DONDOLO...", cM, 0.6)
						S.warn(P, 4.6, 0.8, c)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUMP-TUMP!", c = c, size = 1.3 })
						S.fx("quake", { pos = P, r = 6 })
						S.hit(u, P, 4.6, 7 * k, { knock = 20, up = 10, slow = 1.5, fx = item.fx, bag = rec })
						st.rock = 0
					end },
					-- si raddrizza e sorride
					{ 2.35, function()
						S.anim(0.35, function(a)
							st.y = (R + 0.8) + 2.5 * a
							st.roll = (math.pi / 2) * S.ease.back(a)
							st.mood = -1 + 2 * a
						end)
					end },
					{ 2.7, function()
						S.say(P + UP * 8, "...MI E' PASSATA!", cM, 0.8)
						S.show("sparkle", P + UP * 5, { c = cM, n = 10 })
					end },
					{ 3, function()
						for i = 1, N do
							S.fade(balls[i].p, 0.35)
						end
						S.fade(eye, 0.3)
						S.fade(brow, 0.3)
						S.fade(mL, 0.3)
						S.fade(mR, 0.3)
					end },
				})
			end, "malumore")
		end,
	}
end
