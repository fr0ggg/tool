-- ROBOT SUMO (stella G, forza): sotto il nemico si apre l'arena delle gare di robot, un disco nero col
-- bordo bianco, e dall'altra parte entra il tuo robottino con la pala a cuneo davanti. Conto alla
-- rovescia "3... 2... 1... VIA!" mentre le ruote sgommano scintille e la corsia si accende. Il robot
-- scatta, infila il cuneo sotto il nemico e lo RIBALTA in aria; poi gira su se stesso: "BIP BIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local STEEL = Color3.fromRGB(170, 175, 185)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(220, 40, 40))
			local R = 8
			local st = {}
			local function putBot(p, d, lift)
				if st.bot and st.bot.Parent then
					S.place(st.bot, S.face(p + UP * 0.2, d))
				end
				if st.wedge and st.wedge.Parent then
					st.wedge.CFrame = S.face(p + UP * 0.5 + d * 2.2, d) * CFrame.Angles(math.rad(lift or 0), 0, 0)
				end
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					local d = G.flatDir(G.pos(u), P)
					st.P, st.d = P, d
					st.ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2 + 1, R * 2 + 1), color = WHITE, life = 4,
						cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2) })
					st.disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = BLACK, life = 4,
						cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					st.from = S.ground(P - d * (R - 1.5))
					st.bot = S.model(item, { height = 2.6 })
					S.remove(st.bot, 4)
					st.wedge = S.part({ shape = "Wedge", size = Vector3.new(3.2, 1, 1.8), color = STEEL, mat = "Metal", life = 4 })
					putBot(st.from, d, 0)
					S.fx("spawn", { c = c, pos = st.from, r = 2 })
					S.show("count", P, { n = 3, tx = "VIA!", c = c, c2 = WHITE, dur = 1.8 })
				end },
				{ 0.6, function()
					if not st.P then
						return
					end
					for i = 1, 3 do
						S.warn(S.ground(st.from:Lerp(st.P, i / 4)), 2.4, 1.1, c)
					end
					S.warn(st.P, 3.8, 1.15, c)
					S.show("sparkle", st.from, { c = Color3.fromRGB(255, 200, 80), n = 12 })
					S.say(st.from + UP * 3, "VRRR VRRR!", c, 0.8)
				end },
				{ 1.7, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P, d = st.P, st.d
					local to = S.ground(P + d * 2)
					local seen, prev = {}, st.from
					S.anim(0.28, function(a)
						local p = st.from:Lerp(to, a * a)
						putBot(p, d, 0)
						S.sweep(u, prev + UP, p + UP, 2, 6 * k, { knock = 20, fx = item.fx, bag = rec }, seen)
						prev = p
					end, function()
						if not S.alive(rec) then
							return
						end
						putBot(to, d, -35)
						S.show("label", P + UP * 6, { tx = "RIBALTATO!", c = c, size = 1.4 })
						S.fx("blast", { c = c, pos = P + UP, r = 4 })
						S.hit(u, P, 3.8, 10 * k, { knock = 55, up = 45, stun = 0.8, fx = item.fx, bag = rec })
						st.to = to
					end)
				end },
				{ 2.3, function()
					if st.bot and st.bot.Parent then
						S.say(st.bot, "BIP BIP!", c, 0.8)
						S.spin(st.bot, 2, 0.8)
					end
					if st.wedge then
						S.remove(st.wedge, 0.1)
					end
				end },
				{ 3.3, function()
					if st.bot and st.bot.Parent then
						S.fade(st.bot, 0.4)
					end
					if st.disc then
						S.fade(st.disc, 0.5)
						S.fade(st.ring, 0.5)
					end
				end },
			})
		end,
	}
end
