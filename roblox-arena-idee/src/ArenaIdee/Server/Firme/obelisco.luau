-- OBELISCO (stella J, colpo dal cielo): l'obelisco di pietra con la punta d'oro cade dal cielo e si pianta
-- dritto sul nemico (cerchio d'avviso): "TUNK!". Sopra spunta un piccolo sole e l'obelisco diventa una
-- MERIDIANA gigante: la sua lunga ombra gira per terra come la lancetta di un orologio, "TIC... TAC...",
-- e chi ci finisce sopra viene spinto e rallenta. A "MEZZOGIORNO!" l'ombra sparisce, l'obelisco salta,
-- fa una capriola in aria e ricade a punta in giu' sul nemico (secondo cerchio): "DONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 220, 80)
	local SHADOW = Color3.fromRGB(25, 25, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c = G.fxColor(item.fx, item.colors[2] or SUN)
			local Hh = 10 * sz
			local R = 4.5 * sz
			local L = 15
			local ob = S.model(item, { height = Hh })
			S.remove(ob, 4.9)
			S.place(ob, CFrame.new(G.pos(u) + UP * 200))
			local P, d, e
			local st = { ang = 0, on = false }
			local shadow = S.part({ size = Vector3.new(2.2, 0.12, L), color = SHADOW, transp = 1, life = 4.6, shadow = false })
			local sun = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = c, neon = true, transp = 1, life = 4.6 })
			S.seq({
				{ 0.2, function()
					e = S.enemy(u, 60)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					S.warn(P, R, 0.8, c)
					S.fly(ob, P + UP * 40, P, 0.8, 0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (Hh + 2), { tx = "TUNK!", c = c, size = 1.3 })
						S.shake(P, 1)
						S.fx("crater", { pos = P, r = R })
						S.hit(u, P, R, 9 * k, { knock = 24, fx = item.fx, bag = rec })
					end)
				end },
				-- la meridiana: il sole e l'ombra che gira
				{ 1.1, function()
					if not (S.alive(rec) and P) then
						return
					end
					st.ang = math.atan2(d.X, d.Z)
					st.on = true
					S.warn(P, L, 0.7, SHADOW)
					S.say(P + UP * (Hh + 3), "TIC... TAC...", c, 1.2)
					local seen = {}
					local half = 0
					S.loop(function(dt, t)
						if not (S.alive(rec) and shadow.Parent and st.on) then
							return false
						end
						if t > 0.7 then
							st.ang = st.ang + dt * math.pi * 1.3
							local n = math.floor((t - 0.7) * 1.3)
							if n ~= half then
								half = n
								seen = {}
							end
						end
						local v = Vector3.new(math.sin(st.ang), 0, math.cos(st.ang))
						shadow.Transparency = 0.35
						shadow.CFrame = S.face(P + v * (L / 2 + 1) + UP * 0.08, v)
						sun.Transparency = 0
						sun.CFrame = CFrame.new(P - v * 12 + UP * 16)
						if t > 0.7 and u.alive then
							S.sweep(u, P + v * 1.5, P + v * (L + 1), 1.4, 3 * k, { knock = 10, slow = 1.2, fx = item.fx, bag = rec }, seen)
						end
						return t < 2.3
					end, 2.4)
				end },
				-- mezzogiorno: l'ombra sparisce e la mira si blocca
				{ 3.3, function()
					st.on = false
					if not (S.alive(rec) and u.alive and P and ob.Parent) then
						return
					end
					S.fade(shadow, 0.2)
					S.fly(sun, sun.Position, P + UP * 22, 0.3, 0)
					S.say(P + UP * (Hh + 3), "MEZZOGIORNO!", c, 0.8)
					local T = S.ground(e and e.alive and G.pos(e) or (P + d * 6))
					S.warn(T, R, 0.75, c)
					S.anim(0.7, function(a)
						local p = P:Lerp(T, a) + UP * (12 * 4 * a * (1 - a) + Hh * a)
						if ob.Parent then
							S.place(ob, S.face(p, d) * CFrame.Angles(math.pi * S.ease.inOut(a), 0, 0))
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", T + UP * 6, { tx = "DONG!", c = c, size = 1.4 })
						S.shake(T, 1.3)
						S.fx("spikes", { c = c, pos = T, r = R })
						S.hit(u, T, R, 10 * k, { knock = 20, up = 16, stun = 0.5, fx = item.fx, bag = rec })
					end)
				end },
				{ 4.3, function()
					S.fade(ob, 0.5)
					S.fade(sun, 0.4)
				end },
			})
		end,
	}
end
