-- CROGIOLO (stella L, strike): la pioggia di gocce incandescenti resta. In piu' una PINZA gigante tiene il
-- crogiolo rovente sopra il nemico e lo fa dondolare come un'altalena: a ogni dondolo una schizzata cade a
-- destra e poi a sinistra (i cerchi arancioni sono l'avviso), "SFRIGOLA!". All'ultimo dondolo il crogiolo si
-- rovescia tutto in mezzo: "COLATA!", e per terra resta un LINGOTTO fumante che salta su: "TIEPIDINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(70, 70, 78)
	local LAVA = Color3.fromRGB(255, 120, 30)
	local ARM = 7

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
			local cI = item.colors[1] or IRON
			local c = G.fxColor(item.fx, item.colors[2] or LAVA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 3.2, 3.2), color = cI, mat = "Metal", life = L })
				local melt = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.8, 2.8), color = c, neon = true, life = L })
				local jawL = S.part({ size = Vector3.new(0.4, ARM, 0.5), color = cI, mat = "Metal", life = L })
				local jawR = S.part({ size = Vector3.new(0.4, ARM, 0.5), color = cI, mat = "Metal", life = L })
				local st = { phi = 0, tilt = 0, drop = 6 }
				local function potCF()
					local piv = P + UP * (14 + st.drop)
					local arm = (-UP * math.cos(st.phi) + side * math.sin(st.phi)) * ARM
					local rot = CFrame.fromAxisAngle(d, -(st.phi + st.tilt))
					return piv, piv + arm, rot
				end
				S.loop(function(dt, t)
					if not pot.Parent then
						return false
					end
					local piv, at, rot = potCF()
					local base = CFrame.new(at) * rot
					pot.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
					melt.CFrame = base * CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					local mid = (piv + at) / 2
					jawL.CFrame = CFrame.new(mid) * rot * CFrame.new(0, 0, 1.7)
					jawR.CFrame = CFrame.new(mid) * rot * CFrame.new(0, 0, -1.7)
					return t < L
				end, L)
				S.anim(0.4, function(a)
					st.drop = 6 * (1 - S.ease.out(a))
				end)
				S.say(P + UP * 18, "OPLA'...", c, 0.5)
				-- i due schizzi laterali e la colata finale
				local SPL = { { 0.9, 1, 0.55 }, { 1.45, -1, -0.55 } }
				S.anim(1.5, function(a)
					st.phi = math.sin(a * math.pi * 2) * 0.55
				end)
				for i = 1, 2 do
					local s = SPL[i]
					local T = P + side * (3.5 * s[2])
					G.after(s[1] - 0.6, function()
						S.warn(T, 3, 0.6, c)
					end, "crogiolo")
					G.after(s[1] - 0.25, function()
						local _, at = potCF()
						local blob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, life = 0.3 })
						S.fly(blob, at, T + UP * 0.4, 0.25, 1)
					end, "crogiolo")
					G.after(s[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(T + UP * 3, "SFRIGOLA!", c, 0.35)
						S.fx("pop", { c = c, pos = T + UP * 0.4, r = 2.5 })
						S.hit(u, T, 3, 4 * k, { knock = 6, fx = item.fx, bag = rec })
					end, "crogiolo")
				end
				G.after(1.5, function()
					S.warn(P, 4, 0.7, c)
					S.anim(0.5, function(a)
						st.tilt = 2.4 * S.ease.inOut(a)
					end)
				end, "crogiolo")
				G.after(2.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local _, at = potCF()
					local pour = S.part({ size = Vector3.new(1.2, at.Y - P.Y, 1.2), color = c, neon = true, life = 0.5, cf = CFrame.new((at + P) / 2) })
					S.fade(pour, 0.4)
					S.show("label", P + UP * 8, { tx = "COLATA!", c = c, size = 1.4 })
					S.fx("blast", { c = c, pos = P, r = 4 })
					local _, list = S.hit(u, P, 4, 8 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "burn", 2)
					end
					local ingot = S.part({ size = Vector3.new(2.4, 0.9, 1.3), color = c, neon = true, life = 1.2, cf = S.face(P + UP * 0.5, d) })
					S.anim(0.5, function(a)
						if ingot.Parent then
							ingot.CFrame = S.face(P + UP * (0.5 + 3 * math.sin(a * math.pi)), d) * CFrame.Angles(a * math.pi * 2, 0, 0)
							ingot.Color = c:Lerp(Color3.fromRGB(140, 140, 150), a)
						end
					end, function()
						S.say(ingot, "TIEPIDINO!", Color3.fromRGB(200, 200, 210), 0.5)
						S.show("smoke", P + UP, { c = Color3.fromRGB(200, 200, 200), n = 4 })
						S.fade(ingot, 0.6)
					end)
					for _, p in ipairs({ pot, melt, jawL, jawR }) do
						S.fade(p, 0.6)
					end
				end, "crogiolo")
			end, "crogiolo")
		end,
	}
end
