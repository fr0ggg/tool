-- FAGIOLO NEL COTONE (stella M, build): la piantina che spara semi resta. In piu' davanti a te compare il
-- barattolo di vetro col batuffolo di cotone dell'esperimento di classe e il diario conta i giorni:
-- "GIORNO 1... GIORNO 4... GIORNO 9!", il germoglio cresce a vista d'occhio. Sopra il nemico si accende un
-- sole (il cerchio e' l'avviso) e la piantina si piega verso la luce fino a dargli una frustata: "FOTOTROPISMO!".
-- Alla fine il batuffolo di cotone scoppia in fiocchi bianchi che rallentano: "PUF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 190, 70)
	local COTTON = Color3.fromRGB(250, 250, 245)
	local SUN = Color3.fromRGB(255, 220, 80)
	local BEAN = Color3.fromRGB(150, 90, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cW = item.colors[2] or COTTON
			local c = G.fxColor(item.fx, SUN)
			local L = 3.6
			local J = S.ground(G.pos(u) + dir * 5 + Vector3.new(-dir.Z, 0, dir.X) * 3)
			S.part({ shape = "Cylinder", size = Vector3.new(3, 2.6, 2.6), color = Color3.fromRGB(200, 230, 255), mat = "Glass", transp = 0.6, life = L, cf = CFrame.new(J + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2) })
			local cotton = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.6, 2.2), color = cW, mat = "Fabric", life = L, cf = CFrame.new(J + UP * 1) })
			S.part({ shape = "Ball", size = Vector3.new(0.8, 0.6, 0.6), color = BEAN, life = L, cf = CFrame.new(J + UP * 1.9) })
			local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = cG, mat = "Grass", life = L })
			local leaves = {}
			for i = 1, 2 do
				leaves[i] = S.part({ size = Vector3.new(1.6, 0.2, 1), color = cG, mat = "Grass", life = L })
			end
			local B = J + UP * 2
			local st = { len = 0.2, phi = 0, h = dir, open = 0 }
			S.loop(function(dt, t)
				if not stem.Parent then
					return false
				end
				local d = UP * math.cos(st.phi) + st.h * math.sin(st.phi)
				local tip = B + d * st.len
				local side = Vector3.new(-st.h.Z, 0, st.h.X)
				stem.Size = Vector3.new(st.len, 0.5, 0.5)
				stem.CFrame = CFrame.lookAt(B + d * st.len / 2, tip, side) * CFrame.Angles(0, math.pi / 2, 0)
				for i = 1, 2 do
					local s = i == 1 and 1 or -1
					local wig = math.sin(t * 7 + i) * 0.15
					leaves[i].CFrame = CFrame.new(tip) * CFrame.fromAxisAngle(st.h, s * (0.4 + st.open + wig)) * CFrame.new(side * s * 0.8)
				end
				return true
			end, L)
			S.say(J + UP * 4, "GIORNO 1", cG, 0.4)
			S.anim(0.9, function(a)
				st.len = 0.2 + a * 6
				st.open = a * 0.6
			end)
			S.seq({
				{ 0.35, function() S.say(J + UP * 6, "GIORNO 4", cG, 0.35) end },
				{ 0.7, function() S.say(J + UP * 8, "GIORNO 9!", cG, 0.4) end },
			})
			local P = S.ground(spot)
			G.after(0.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local h = G.flatDir(B, P)
				if h.Magnitude < 0.1 then
					h = dir
				end
				st.h = h
				local sun = S.part({ shape = "Ball", size = Vector3.new(2.5, 2.5, 2.5), color = c, neon = true, life = 1.6, cf = CFrame.new(P + UP * 11) })
				S.show("spot", P, { c = c, r = 3, dur = 1 })
				S.say(sun, "LUCE!", c, 0.6)
				S.warn(P, 4.5, 0.85, c)
				local v = P + UP * 0.6 - B
				local D = Vector3.new(v.X, 0, v.Z).Magnitude
				local goalLen = v.Magnitude + 0.5
				local goalPhi = math.atan2(D, v.Y)
				S.anim(0.6, function(a)
					st.phi = 0.9 * a
					st.len = 6.2 + (goalLen - 6.2) * a * 0.8
				end, function()
					S.anim(0.15, function(a)
						st.phi = 0.9 + (goalPhi - 0.9) * a * a
						st.len = 6.2 + (goalLen - 6.2) * (0.8 + 0.2 * a)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = "FOTOTROPISMO!", c = cG, size = 1.2 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 4.5, 9 * k, { knock = 14, up = 4, fx = item.fx, bag = rec })
						S.fade(sun, 0.3)
					end)
				end)
			end, "fagiolo sole")
			S.seq({
				{ 2.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.phi = st.phi * (1 - a * 0.3)
					end)
					S.say(cotton, "...", cW, 0.5)
					S.warn(P, 5, 0.75, cW)
					S.show("glyphs", P + UP * 3, { tx = "*", c = cW, n = 12, mode = "rain", dur = 0.8 })
				end },
				{ 2.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "PUF!", c = cW, size = 1.2 })
					S.fx("poof", { c = cW, pos = P + UP * 2, r = 5 })
					S.show("props", P + UP * 2, { c = cW, n = 10, mode = "ball" })
					S.hit(u, P, 5, 4 * k, { knock = 4, slow = 2, fx = item.fx, bag = rec })
					S.fade(cotton, 0.4)
				end },
				{ 3.2, function()
					S.fade(stem, 0.3)
					S.fade(leaves[1], 0.3)
					S.fade(leaves[2], 0.3)
				end },
			})
		end,
	}
end
