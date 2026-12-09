-- MURO DI CRISTALLO (stella M, build): il muro di cristallo durissimo resta. In piu' arriva una seconda
-- LASTRA di cristallo con l'adesivo rosso "FRAGILE!" che cammina da sola su due gambette, di traverso come
-- quando si porta un vetro in trasloco. Si ferma proprio accanto al nemico e comincia a traballare:
-- "ATTENTO... FRAGILE!" (il cerchio e' l'avviso). Troppo tardi: gli cade addosso di piatto, "CRASH!", in mille
-- brillantini che schizzano via. Le gambette restano li', fanno "OPS..." e scappano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(215, 200, 255)
	local RED = Color3.fromRGB(230, 50, 60)
	local LEG = Color3.fromRGB(120, 110, 150)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or GLASS)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local W, Hh = 5 * sz, 6 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local H0 = P + side * 1.5
				local pane = S.part({ size = Vector3.new(W, Hh, 0.4), color = c, mat = "Glass", transp = 0.35, life = 2.5 })
				local tag = S.part({ size = Vector3.new(1.8, 0.8, 0.45), color = RED, life = 2.5 })
				local legs = {}
				for i = 1, 2 do
					legs[i] = S.part({ size = Vector3.new(0.35, 1.3, 0.35), color = LEG, life = 3.6 })
				end
				local st = { at = H0 - d * 8, tilt = 0, step = 0, legsOn = true }
				S.loop(function()
					if not pane.Parent then
						return false
					end
					local hinge = CFrame.lookAt(st.at + UP * 1.3, st.at + UP * 1.3 + side) * CFrame.Angles(st.tilt, 0, 0)
					pane.CFrame = hinge * CFrame.new(0, Hh / 2, 0)
					tag.CFrame = hinge * CFrame.new(0, Hh * 0.6, -0.1)
					if st.legsOn then
						for i = 1, 2 do
							local sg = i == 1 and 1 or -1
							local lift = math.max(0, math.sin(st.step + (i - 1) * math.pi)) * 0.5
							legs[i].CFrame = CFrame.new(st.at + d * (sg * W * 0.3) + UP * (0.65 + lift))
						end
					end
					return true
				end, 2.5)
				S.say(tag, "FRAGILE!", RED, 1)
				-- cammina di traverso fino al nemico
				local a0 = st.at
				S.anim(0.8, function(a)
					st.at = a0:Lerp(H0, a)
					st.step = a * 16
				end, function()
					S.warn(P - side * 1.5, 4.5, 1.15, c)
					S.say(pane, "ATTENTO... FRAGILE!", c, 0.9)
					S.anim(0.75, function(a)
						st.tilt = 0.12 * math.sin(a * math.pi * 6)
					end)
				end)
				S.seq({
					{ 1.65, function()
						S.anim(0.25, function(a)
							st.tilt = (math.pi / 2) * a * a
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local mid = P - side * 1.5
						S.show("label", mid + UP * 6, { tx = "CRASH!", c = c, size = 1.4 })
						S.show("sparkle", mid + UP, { c = c, n = 16, r = 4 })
						S.shake(mid, 0.7)
						S.hit(u, mid, 3.8, 10 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = rec })
						S.remove(pane)
						S.remove(tag)
						for i = 1, 6 do
							local a = i * math.pi / 3
							local v = Vector3.new(math.cos(a), 0, math.sin(a))
							local sh = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1, 0.8), color = c, mat = "Glass", transp = 0.3, life = 1 })
							S.fly(sh, mid + UP, mid + v * 6 + UP * 0.3, 0.5, 2, nil, 2)
						end
					end },
					{ 2.1, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P - side * 1.5, 4.5, 3 * k, { knock = 20, fx = item.fx, bag = rec })
						end
					end },
					-- le gambette scappano
					{ 2.4, function()
						st.legsOn = false
						if legs[1].Parent then
							S.say(legs[1], "OPS...", LEG, 0.7)
						end
						for i = 1, 2 do
							local p0 = legs[i].Position
							S.fly(legs[i], p0, p0 + side * 10 + d * ((i - 1.5) * 4), 0.8, 1.5, function()
								S.remove(legs[i])
							end)
						end
					end },
				})
			end, "muro di cristallo")
		end,
	}
end
