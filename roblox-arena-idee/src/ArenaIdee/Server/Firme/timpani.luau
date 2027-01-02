-- TIMPANI (stella I, strike): il BOOM orchestrale normale resta. In piu' sotto il nemico emerge da terra un
-- grande TIMPANO di rame, con la pelle proprio sotto i suoi piedi e un pedale accanto. Due mazze battono tre
-- volte: a ogni colpo il pedale si abbassa, il timpano si accorda piu' acuto ("BOM", "BUM", "BIM!") e il
-- cerchio d'avviso si STRINGE, ma colpisce piu' forte. Finale: il pedale scatta su, "BWOOOOM!", onda larga.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COPPER = Color3.fromRGB(200, 110, 60)
	local SKIN = Color3.fromRGB(245, 240, 225)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cu = item.colors[1] or COPPER
			local c = G.fxColor(item.fx, cu)
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or S.front(u, 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = dir
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local R = 3.8 * math.clamp(item.size or 1, 0.8, 1.4)
			local up = CFrame.Angles(0, 0, math.pi / 2)
			local bowl = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8) * R, color = cu, mat = "Metal", life = 3.6 })
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(1.2, R * 2, R * 2), color = cu, mat = "Metal", life = 3.6 })
			local skin = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 1.9, R * 1.9), color = item.colors[2] or SKIN, mat = "Fabric", life = 3.6 })
			local pedal = S.part({ size = Vector3.new(1.4, 0.3, 2.4), color = Color3.fromRGB(60, 60, 70), mat = "Metal", life = 3.6 })
			local mallets = {}
			for i = 1, 2 do
				mallets[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = Color3.fromRGB(240, 235, 220), mat = "Fabric", life = 3.6 })
			end
			local st = { rise = 0, tune = 0, pedal = 0, beat = { 0, 0 } }
			local PED = S.face(P + side * (R + 1.8) + UP * 0.4, d)
			S.loop(function(dt, t)
				if not bowl.Parent then
					return false
				end
				local y = -2.6 + st.rise * 2.6
				bowl.CFrame = CFrame.new(P + UP * (y - R * 0.6))
				rim.CFrame = CFrame.new(P + UP * (y + 0.6)) * up
				skin.CFrame = CFrame.new(P + UP * (y + 1.25 + st.tune * 0.2)) * up
				pedal.CFrame = PED * CFrame.new(0, 0, 1.2) * CFrame.Angles(math.rad(25 - 30 * st.pedal), 0, 0) * CFrame.new(0, 0, -1.2)
				for i = 1, 2 do
					local s = (i == 1) and -1 or 1
					mallets[i].CFrame = CFrame.new(P + side * s * R * 0.45 + UP * (5 - 4 * st.beat[i]))
				end
				return t < 3.5
			end, 3.6)
			S.anim(0.4, function(a)
				st.rise = S.ease.back(a)
			end)
			S.say(P + UP * 7, "ACCORDO...", c, 0.8)
			local function beat(i, word, r, dmg, tune, nextR, nextT)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local m = (i % 2 == 1) and 1 or 2
				S.anim(0.14, function(a)
					st.beat[m] = math.sin(a * math.pi)
				end)
				local p0 = st.pedal
				S.anim(0.2, function(a)
					st.pedal = p0 + (tune - p0) * a
					st.tune = st.pedal
				end)
				S.show("label", P + UP * (6 + i), { tx = word, c = c, size = 0.7 + i * 0.25 })
				S.show("ring", P + UP * 0.5, { c = c, r = r, dur = 0.4 })
				S.hit(u, P, r, dmg * k, { knock = 4, up = 6 + i * 4, fx = item.fx, bag = rec })
				if nextR then
					S.warn(P, nextR, nextT, c)
				end
			end
			S.warn(P, 7, 0.75, c)
			S.seq({
				{ 0.8, function() beat(1, "BOM", 7, 3, 0.35, 5.5, 0.6) end },
				{ 1.4, function() beat(2, "BUM", 5.5, 4, 0.7, 4, 0.55) end },
				{ 1.95, function() beat(3, "BIM!", 4, 5, 1, 9, 0.85) end },
				-- il pedale scatta su: glissando verso il basso
				{ 2.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.pedal = 1 - a
						st.tune = 1 - a
						st.beat[1] = math.sin(a * math.pi)
						st.beat[2] = math.sin(a * math.pi)
					end)
					S.show("label", P + UP * 9, { tx = "BWOOOOM!", c = c, size = 1.5 })
					S.fx("quake", { pos = P, r = 9, big = true })
					S.fx("nova", { c = c, pos = P + UP, r = 9 })
					S.hit(u, P, 9, 7 * k, { knock = 35, up = 12, stun = 0.5, fx = item.fx, bag = rec })
				end },
				{ 3.1, function()
					S.anim(0.4, function(a)
						st.rise = 1 - a
					end)
					S.fade(mallets[1], 0.3)
					S.fade(mallets[2], 0.3)
					S.fade(pedal, 0.3)
					S.remove(rim, 0.5)
					S.remove(skin, 0.5)
					S.remove(bowl, 0.5)
				end },
			})
		end,
	}
end
