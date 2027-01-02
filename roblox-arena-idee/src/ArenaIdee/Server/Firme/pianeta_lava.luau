-- PIANETA DI LAVA (stella L, strike): il pianetino di lava fusa piomba dal cielo come sempre. La lava
-- avanzata non si spreca: sul nemico cala una LAMPADA DI LAVA gigante (il cerchio avvisa) e lo chiude
-- dentro il vetro: "SOTTOVETRO!". Le bolle arancioni salgono e scendono piano, "BLOB!"... "BLOB!", e
-- scottano. Poi la lampada trema, "TROPPO CALDO!", il tappo salta via e le bolle schizzano fuori: "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAVA = Color3.fromRGB(255, 110, 30)
	local DARK = Color3.fromRGB(40, 35, 40)
	local GLASS = Color3.fromRGB(255, 180, 120)
	local V = CFrame.Angles(0, 0, math.pi / 2)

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
			local cL = G.fxColor(item.fx, item.colors[1] or LAVA)
			local cD = item.colors[2] or DARK
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.2
				local foot = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 4.6, 4.6), color = cD, mat = "Metal", life = L })
				local glass = S.part({ shape = "Cylinder", size = Vector3.new(7, 4.2, 4.2), color = GLASS, mat = "Glass", transp = 0.6, life = L })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 3, 3), color = cD, mat = "Metal", life = L })
				local blobs = {}
				for i = 1, 3 do
					blobs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cL, neon = true, life = L })
				end
				local st = { y = 18, shake = 0, capY = 0, free = {} }
				S.loop(function(dt, t)
					if not glass.Parent then
						return false
					end
					local base = E + UP * st.y + Vector3.new(math.sin(t * 50) * st.shake, 0, math.cos(t * 43) * st.shake)
					foot.CFrame = CFrame.new(base + UP * 0.8) * V
					glass.CFrame = CFrame.new(base + UP * 5.1) * V
					if cap.Parent then
						cap.CFrame = CFrame.new(base + UP * (9.3 + st.capY)) * CFrame.Angles(st.capY * 0.3, 0, 0) * V
					end
					for i = 1, 3 do
						local b = blobs[i]
						if b.Parent and not st.free[i] then
							local h = 2.6 + 2.4 * (1 + math.sin(t * (1.6 + i * 0.4) + i * 2.1))
							local s = 1.3 + 0.4 * math.sin(t * 3 + i)
							b.Size = Vector3.new(s, s * 1.3, s)
							b.CFrame = CFrame.new(base + UP * h + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 0.6)
						end
					end
					return true
				end, L)
				S.warn(E, 3.2, 0.7, cL)
				S.anim(0.7, function(a)
					st.y = 18 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = E, r = 3 })
				end)
				S.seq({
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", E + UP * 11, { tx = "SOTTOVETRO!", c = cL, size = 1 })
						S.hit(u, E, 3.2, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
						S.warn(E, 2.8, 0.55, cL)
					end },
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", E + UP * 10, { tx = "BLOB!", c = cL, size = 0.8 })
						S.hit(u, E, 2.8, 2.5 * k, { knock = 0, burn = 1, fx = item.fx, bag = rec })
						S.warn(E, 2.8, 0.55, cL)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", E + UP * 10, { tx = "BLOB!", c = cL, size = 0.9 })
						S.hit(u, E, 2.8, 2.5 * k, { knock = 0, burn = 1, fx = item.fx, bag = rec })
					end },
					{ 1.9, function()
						S.say(glass, "TROPPO CALDO!", cL, 0.6)
						S.warn(E, 5, 0.6, cL)
						S.anim(0.6, function(a)
							st.shake = 0.35 * a
							glass.Color = GLASS:Lerp(cL, a)
						end)
					end },
					{ 2.5, function()
						st.shake = 0
						S.anim(0.5, function(a)
							st.capY = 12 * S.ease.out(a)
						end, function()
							S.fade(cap, 0.2)
						end)
						for i = 1, 3 do
							local b = blobs[i]
							if b.Parent then
								st.free[i] = true
								local an = i * 2.1
								local out = S.ground(E + Vector3.new(math.cos(an), 0, math.sin(an)) * 7) + UP * 0.5
								S.fly(b, b.Position, out, 0.5, 6, function()
									S.fade(b, 0.3)
								end)
							end
						end
						S.fade(glass, 0.3)
						S.fade(foot, 0.5)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", E + UP * 8, { tx = "POP!", c = cL, size = 1.4 })
						S.boom(u, E, 5, 7 * k, { knock = 14, up = 18, fx = item.fx, c = cL, bag = rec })
					end },
				})
			end, "pianeta_lava")
		end,
	}
end
