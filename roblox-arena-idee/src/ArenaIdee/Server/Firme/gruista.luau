-- GRUISTA (stella Q, strike): dall'alto della gru sganci il container sul nemico, come sempre. In piu' accanto
-- a lui si alza una gru a torre con il gruista nella cabina che saluta: "SI LAVORA!". Dal braccio scende una
-- TRAVE arancione appesa al cavo che si mette a girare come una giostra all'altezza della pancia (il cerchio
-- e' l'avviso): "OCCHIO ALLA TRAVE!", "DONG!". Poi la gru la tira su e la posa di piatto proprio su di lui:
-- "TRAVE POSATA!". Dalla cabina: "PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(240, 140, 30)
	local YEL = Color3.fromRGB(250, 200, 40)
	local STEEL = Color3.fromRGB(70, 70, 80)
	local H = 16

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cO = item.colors[1] or ORANGE
			local c = G.fxColor(item.fx, YEL)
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
				local Q = P - side * 9
				local L = 3.6
				local mast = S.part({ size = Vector3.new(1.2, H, 1.2), color = YEL, mat = "Metal", life = L })
				local jib = S.part({ size = Vector3.new(0.9, 0.9, 13), color = YEL, mat = "Metal", life = L })
				local cab = S.part({ size = Vector3.new(2, 1.8, 2), color = Color3.fromRGB(240, 240, 235), life = L })
				local weight = S.part({ size = Vector3.new(2, 1.6, 2), color = STEEL, mat = "Concrete", life = L })
				local cable = S.part({ size = Vector3.new(0.15, 1, 0.15), color = STEEL, life = L })
				local beam = S.part({ size = Vector3.new(1, 0.9, 9), color = cO, mat = "Metal", life = L })
				local web = S.part({ size = Vector3.new(0.3, 1.5, 9), color = cO, mat = "Metal", life = L })
				local st = { rise = -H, by = H - 2, spin = 0, w = 0 }
				local hookAt = P
				S.loop(function(dt, t)
					if not mast.Parent then
						return false
					end
					local base = Q + UP * st.rise
					mast.CFrame = CFrame.new(base + UP * H / 2)
					local top = base + UP * (H + 0.5)
					local mid = top + side * 4
					jib.CFrame = CFrame.lookAt(mid, mid + side)
					cab.CFrame = S.face(top - side * 0.2 - UP * 1.2 + d * 1.3, side)
					weight.CFrame = CFrame.new(top - side * 2)
					st.spin = st.spin + dt * st.w
					local bp = hookAt + UP * (st.by + st.rise)
					local tipJ = Vector3.new(hookAt.X, top.Y, hookAt.Z)
					local len = math.max(0.2, tipJ.Y - bp.Y - 0.6)
					cable.Size = Vector3.new(0.15, len, 0.15)
					cable.CFrame = CFrame.new(tipJ - UP * len / 2)
					local bcf = CFrame.new(bp) * CFrame.Angles(0, st.spin, 0)
					beam.CFrame = bcf
					web.CFrame = bcf * CFrame.new(0, -0.5, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = -H * (1 - S.ease.out(a))
				end)
				S.say(cab, "SI LAVORA!", cO, 0.6)
				S.seq({
					{ 0.4, function()
						S.say(cab, "BIP BIP BIP", YEL, 0.5)
						st.w = 3
						S.anim(0.5, function(a)
							st.by = (H - 2) + (2.3 - (H - 2)) * S.ease.out(a)
							st.w = 3 + 9 * a
						end)
						S.warn(P, 4.5, 1.0, c)
						S.say(P + UP * 7, "OCCHIO ALLA TRAVE!", cO, 0.7)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "DONG!", c = cO, size = 1.3 })
						S.show("ring", P + UP * 2, { c = c, r = 5 })
						S.hit(u, P, 4.5, 6 * k, { knock = 16, fx = item.fx, bag = rec })
					end },
					{ 1.65, function()
						S.anim(0.4, function(a)
							st.w = 12 * (1 - a)
							st.by = 2.3 + 7 * S.ease.out(a)
						end)
						S.say(cab, "POSO LA TRAVE!", cO, 0.6)
						S.warn(P, 3.4, 0.85, c)
					end },
					{ 2.4, function()
						S.anim(0.12, function(a)
							st.by = 9.3 - 8.8 * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TRAVE POSATA!", c = cO, size = 1.2 })
							S.fx("thud", { pos = P, r = 4 })
							S.shake(P, 0.4)
							S.hit(u, P, 3.4, 7 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.8, function()
						S.say(cab, "PERFETTO!", YEL, 0.6)
						S.show("sparkle", cab.Position, { c = YEL, n = 5 })
					end },
					{ 3.2, function()
						for _, p in ipairs({ mast, jib, cab, weight, cable, beam, web }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "gruista")
		end,
	}
end
