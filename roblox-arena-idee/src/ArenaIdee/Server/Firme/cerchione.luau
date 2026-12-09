-- CERCHIONE (stella Q, throw): il copricerchio che rotola e taglia le caviglie resta. In piu' accanto al
-- nemico piomba un CERCHIONE gigante che resta in piedi e comincia a girargli attorno come una moneta che sta
-- per fermarsi: sul cerchio acceso fa giri sempre piu' stretti, piu' inclinati e piu' veloci, "VRRR...",
-- "vrr-vrr-vrr!", e quando arriva in mezzo si stende piatto di colpo: "CLANG!". Poi trema ancora: "tin-tin-tin".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local DARK = Color3.fromRGB(70, 75, 85)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or SILVER
				local cD = item.colors[2] or DARK
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 70))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.3
				local RD = 3 -- raggio del cerchione
				local R0 = 7 -- raggio del primo giro
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, RD * 2, RD * 2), color = cS, mat = "Metal", life = L })
				local inner = S.part({ shape = "Cylinder", size = Vector3.new(0.6, RD * 1.5, RD * 1.5), color = cD, mat = "Metal", life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1.2, 1.2), color = cS, mat = "Metal", life = L })
				local st = { th = 0, r = R0, tilt = 0, spin = 0, y = 14, seen = {}, lap = 0, last = nil }
				local function place()
					local o = Vector3.new(math.cos(st.th), 0, math.sin(st.th))
					local t = Vector3.new(-o.Z, 0, o.X)
					local n = o * math.cos(st.tilt) + UP * math.sin(st.tilt)
					local pos = P + o * st.r + UP * (RD * math.cos(st.tilt) + 0.25 + st.y)
					local cf = CFrame.fromMatrix(pos, n, n:Cross(t)) * CFrame.Angles(st.spin, 0, 0)
					rim.CFrame = cf
					inner.CFrame = cf
					hub.CFrame = cf
					return P + o * st.r
				end
				S.loop(function()
					if not rim.Parent then
						return false
					end
					place()
					return S.alive(rec)
				end, L)
				S.warn(P, R0 + 1, 1.1, c)
				S.say(P + UP * 6, "VRRR...", cS, 0.6)
				S.anim(0.35, function(a)
					st.y = 14 * (1 - a)
				end, function()
					S.fx("thud", { pos = P + Vector3.new(R0, 0, 0), r = 2 })
					-- la "moneta" che gira: giri sempre piu' stretti, inclinati e veloci
					S.anim(1.8, function(a, dt)
						st.th = st.th + (3 + 13 * a) * (dt or 0.03)
						st.spin = st.spin - (4 + 10 * a) * (dt or 0.03)
						st.r = R0 * (1 - a) ^ 0.8
						st.tilt = math.rad(8 + 70 * a * a)
						local lap = math.floor(st.th / (2 * math.pi))
						if lap ~= st.lap then
							st.lap = lap
							st.seen = {}
						end
						local g = P + Vector3.new(math.cos(st.th), 0, math.sin(st.th)) * st.r + UP
						if st.last and S.alive(rec) and u.alive then
							S.sweep(u, st.last, g, 1.6, 3 * k, { knock = 10, fx = item.fx, bag = rec }, st.seen)
						end
						st.last = g
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.r = 0
						st.tilt = math.rad(90)
						S.show("label", P + UP * 6, { tx = "CLANG!", c = c, size = 1.4 })
						S.show("ring", P + UP * 0.5, { c = cS, r = 5 })
						S.shake(P, 0.4)
						S.hit(u, P, 4, 9 * k, { knock = 14, up = 6, stun = 0.6, fx = item.fx, bag = rec })
						-- trema ancora un po' da sdraiato
						S.anim(0.7, function(a)
							st.tilt = math.rad(90 - 6 * math.sin(a * 30) * (1 - a))
						end, function()
							S.say(P + UP * 3, "tin-tin-tin", cS, 0.5)
							S.fade(rim, 0.4)
							S.fade(inner, 0.4)
							S.fade(hub, 0.4)
						end)
					end)
				end)
				S.seq({
					{ 1.35, function()
						S.say(P + UP * 5, "vrr-vrr-vrr!", cS, 0.5)
						S.warn(P, 4, 0.8, c)
					end },
				})
			end, "cerchione")
		end,
	}
end
