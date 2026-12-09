-- SPAZZATURA SPAZIALE (stella L, strike): dal cielo piovono sei rottami di vecchi satelliti (un pannello
-- solare, una lattina, un bullone gigante, un'antenna, un tubo e... un calzino spaziale!) che non cadono:
-- si mettono a girare in ORBITA attorno al nemico, sempre piu' stretti (l'anello e' l'avviso, e chi lo
-- attraversa prende una botta). "RACCOLTA DIFFERENZIATA!": tutti i rottami si schiacciano al centro in
-- un cubo compatto, "CRUNCH!", che poi rimbalza via: "DONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(160, 85, 45)
	local GREY = Color3.fromRGB(140, 140, 150)
	local PANEL = Color3.fromRGB(40, 70, 160)
	local SOCK = Color3.fromRGB(240, 120, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cR = item.colors[1] or RUST
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local T = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local R = 6.5 * math.clamp(item.size or 1, 0.8, 1.4)
				S.warn(T, R, 1.6, c)
				S.show("ring", T + UP * 0.2, { c = c, r = R, dur = 1.6 })
				local specs = {
					{ size = Vector3.new(3, 0.2, 1.6), color = PANEL, mat = "Glass" },
					{ size = Vector3.new(1.4, 1, 1), color = cG, mat = "Metal", shape = "Cylinder" },
					{ size = Vector3.new(0.6, 1.4, 1.4), color = cR, mat = "CorrodedMetal", shape = "Cylinder" },
					{ size = Vector3.new(0.2, 0.2, 2.6), color = cG, mat = "Metal" },
					{ size = Vector3.new(2.2, 0.7, 0.7), color = cR, mat = "CorrodedMetal", shape = "Cylinder" },
					{ size = Vector3.new(0.6, 1.4, 0.5), color = SOCK, mat = "Fabric" },
				}
				local junk = {}
				for i = 1, #specs do
					local sp = specs[i]
					sp.life = 2.2
					junk[i] = S.part(sp)
				end
				local st = { r = R, y = 30, ang = 0 }
				local seen = {}
				local prev = {}
				S.loop(function(dt, t)
					if not (junk[1].Parent and S.alive(rec)) then
						return false
					end
					st.ang = st.ang + dt * (3 + t * 2)
					for i = 1, #junk do
						local j = junk[i]
						if j.Parent then
							local a = st.ang + i * math.pi / 3
							local p = T + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (1.5 + st.y + math.sin(t * 5 + i) * 0.4)
							j.CFrame = CFrame.new(p) * CFrame.Angles(t * 3 + i, t * 2, i)
							if prev[i] and t > 0.55 and u.alive then
								S.sweep(u, prev[i], p, 1.2, 2 * k, { knock = 8, fx = item.fx, bag = rec }, seen)
							end
							prev[i] = p
						end
					end
					return true
				end, 2.2)
				S.anim(0.4, function(a)
					st.y = 30 * (1 - a) * (1 - a)
				end, function()
					S.show("label", T + UP * 7, { tx = "IN ORBITA!", c = cG, size = 0.9 })
				end)
				S.anim(1.3, function(a)
					st.r = R - (R - 4) * a
				end)
				S.say(T + UP * 8, "RACCOLTA DIFFERENZIATA!", cR, 1.2)
				S.seq({
					{ 1.35, function()
						if not S.alive(rec) then
							return
						end
						local r0 = st.r
						S.anim(0.25, function(a)
							st.r = r0 * (1 - a * a)
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, #junk do
							S.remove(junk[i])
						end
						local cube = S.part({ size = Vector3.new(3, 3, 3), color = cR, mat = "CorrodedMetal", life = 1.6, cf = CFrame.new(T + UP * 1.5) })
						S.show("label", T + UP * 6, { tx = "CRUNCH!", c = c, size = 1.4 })
						S.show("props", T + UP * 2, { mode = "wedge", c = cG, n = 8, size = 0.5 })
						S.shake(T, 0.6)
						S.hit(u, T, R - 1, 10 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
						local away = G.flatDir(G.pos(u), T)
						if away.Magnitude < 0.1 then
							away = dir
						end
						local L = S.ground(T + away * 6)
						S.warn(L, 3.5, 0.6, c)
						S.fly(cube, T + UP * 1.5, L + UP * 1.5, 0.6, 5, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", L + UP * 5, { tx = "DONK!", c = cG, size = 1.1 })
							S.fx("thud", { pos = L, r = 3.5 })
							S.hit(u, L, 3.5, 4 * k, { knock = 20, fx = item.fx, bag = rec })
							S.fade(cube, 0.5)
						end, 1)
					end },
				})
			end, "spazzatura spaziale")
		end,
	}
end
