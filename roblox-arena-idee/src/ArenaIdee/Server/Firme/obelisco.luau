-- OBELISCO (stella J, colpo dal cielo): l'obelisco di pietra con la punta d'oro cade dal cielo e si pianta
-- dietro al nemico (cerchio d'avviso): "TUNK!". Poi il terreno sotto il nemico si gonfia come un grande
-- PALLONE DI TERRA, "GONFIO... GONFIO...", e lo solleva. L'obelisco lo guarda, fa un saltello, si gira a
-- punta in giu' e ci casca sopra come uno spillo su un palloncino (secondo cerchio): "PAF!". Il pallone di
-- terra scoppia in una nuvola di polvere e sassolini e il nemico vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 80)
	local EARTH = Color3.fromRGB(140, 105, 70)
	local DUST = Color3.fromRGB(210, 190, 150)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c = G.fxColor(item.fx, item.colors[2] or GOLD)
			local Hh = 10 * sz
			local R = 4 * sz
			local ob = S.model(item, { height = Hh })
			S.remove(ob, 4.5)
			S.place(ob, CFrame.new(G.pos(u) + UP * 200))
			local dome = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = EARTH, mat = "Ground", transp = 1, life = 4.4 })
			local P, d, e, Lp
			local st = { g = 0 }
			S.loop(function(dt, t)
				if not (dome.Parent and P) then
					return dome.Parent ~= nil
				end
				local g = st.g
				local wob = 1 + math.sin(t * 14) * 0.04 * g
				dome.Size = Vector3.new(7 * g * wob, 4 * g / wob, 7 * g * wob) + Vector3.new(0.1, 0.1, 0.1)
				dome.CFrame = CFrame.new(P + UP * (0.6 * g))
				return true
			end, 4.4)
			S.seq({
				{ 0.2, function()
					e = S.enemy(u, 60)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					Lp = S.ground(P + d * 6)
					S.warn(Lp, R, 0.8, c)
					S.fly(ob, Lp + UP * 40, Lp, 0.8, 0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Lp + UP * (Hh + 2), { tx = "TUNK!", c = c, size = 1.2 })
						S.shake(Lp, 1)
						S.fx("crater", { pos = Lp, r = R })
						S.hit(u, Lp, R, 7 * k, { knock = 18, fx = item.fx, bag = rec })
					end)
				end },
				-- il pallone di terra si gonfia sotto il nemico
				{ 1.1, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					if e and e.alive then
						P = S.ground(G.pos(e))
					end
					dome.Transparency = 0
					S.warn(P, 3.5, 0.6, EARTH)
					S.say(P + UP * 6, "GONFIO... GONFIO...", EARTH, 0.9)
					S.anim(0.8, function(a)
						st.g = S.ease.out(a)
					end)
				end },
				{ 1.7, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.hit(u, P, 3.5, 2 * k, { knock = 0, up = 14, fx = item.fx, bag = rec })
				end },
				-- l'obelisco salta, si gira a punta in giu' e punge
				{ 2.0, function()
					if not (S.alive(rec) and u.alive and ob.Parent and P) then
						return
					end
					S.warn(P, R + 0.5, 0.75, c)
					S.say(Lp + UP * (Hh + 2), "UNO SPILLO?", c, 0.6)
					S.anim(0.75, function(a)
						local p = Lp:Lerp(P, a) + UP * (10 * 4 * a * (1 - a) + (Hh + 3) * a)
						if ob.Parent then
							S.place(ob, S.face(p, d) * CFrame.Angles(math.pi * S.ease.inOut(a), 0, 0))
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.g = 0
						dome.Transparency = 1
						S.show("label", P + UP * 6, { tx = "PAF!", c = c, size = 1.5 })
						S.fx("poof", { c = DUST, pos = P + UP, r = 5 })
						S.show("props", P + UP * 2, { c = EARTH, c2 = DUST, n = 12, size = 0.5 })
						S.shake(P, 1.2)
						S.hit(u, P, R + 0.5, 10 * k, { knock = 22, up = 14, stun = 0.4, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.8, function()
					S.fade(ob, 0.5)
				end },
			})
		end,
	}
end
