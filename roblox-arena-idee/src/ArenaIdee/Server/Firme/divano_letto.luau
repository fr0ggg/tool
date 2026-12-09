-- DIVANO LETTO (stella J, build): il divano dove si riposa e si recupera vita resta. In piu' davanti al
-- nemico cade un divano letto: i cuscini saltano via ("SI DORME!"), sul pavimento si accende la striscia
-- e il materasso pieghevole si spiega tutto d'un fiato verso di lui, "CLAC! CLAC! CLAC!", schiaffeggiando
-- chi c'e' sopra. Poi l'ultimo pezzo si richiude di scatto a libro proprio sopra di lui come un panino:
-- "BUONANOTTE!". Alla fine il materasso si ripiega dentro il divano e il divano sprofonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(120, 125, 135)
	local NAVY = Color3.fromRGB(40, 55, 110)
	local SHEET = Color3.fromRGB(235, 240, 250)
	local PI = math.pi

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or GREY
			local cD = item.colors[2] or NAVY
			local c = G.fxColor(item.fx, Color3.fromRGB(150, 190, 255))
			local L = 4
			local seat = S.part({ size = Vector3.new(5, 1.4, 2.4), color = cS, mat = "Fabric", life = L })
			local back = S.part({ size = Vector3.new(5, 2.6, 0.8), color = cS, mat = "Fabric", life = L })
			local armL = S.part({ size = Vector3.new(0.8, 2.2, 2.6), color = cD, mat = "Fabric", life = L })
			local armR = S.part({ size = Vector3.new(0.8, 2.2, 2.6), color = cD, mat = "Fabric", life = L })
			local cush = {}
			for i = 1, 2 do
				cush[i] = S.part({ size = Vector3.new(2.3, 0.8, 2), color = cD, mat = "Fabric", life = L })
			end
			local pan = {}
			for i = 1, 3 do
				pan[i] = S.part({ size = Vector3.new(4.2, 0.45, 2.6), color = SHEET, mat = "Fabric", life = L })
			end
			local pillow = S.part({ size = Vector3.new(2.6, 0.6, 1.2), color = Color3.new(1, 1, 1), mat = "Fabric", life = L })
			-- a1 = primo pannello (90 gradi = chiuso in piedi), a2/a3 = pieghe relative degli altri due
			local st = { S0 = nil, d = dir, y = 10, a1 = PI / 2, a2 = -PI, a3 = PI, cushOff = 0 }
			S.loop(function()
				if not seat.Parent then
					return false
				end
				if not st.S0 then
					return true
				end
				local base = S.face(st.S0 + UP * st.y, st.d)
				seat.CFrame = base * CFrame.new(0, 0.7, 0)
				back.CFrame = base * CFrame.new(0, 2, 1.1)
				armL.CFrame = base * CFrame.new(-2.9, 1.1, 0)
				armR.CFrame = base * CFrame.new(2.9, 1.1, 0)
				for i = 1, 2 do
					if cush[i].Parent then
						cush[i].CFrame = base * CFrame.new((i - 1.5) * 2.4, 1.8 + st.cushOff * 4, -0.2 - st.cushOff * 2)
							* CFrame.Angles(st.cushOff * 3 * (i - 1.5), 0, 0)
					end
				end
				local c1 = base * CFrame.new(0, 0.9, -1.2) * CFrame.Angles(st.a1, 0, 0)
				pan[1].CFrame = c1 * CFrame.new(0, 0, -1.3)
				local c2 = c1 * CFrame.new(0, 0, -2.6) * CFrame.Angles(st.a2, 0, 0)
				pan[2].CFrame = c2 * CFrame.new(0, 0, -1.3)
				local c3 = c2 * CFrame.new(0, 0, -2.6) * CFrame.Angles(st.a3, 0, 0)
				pan[3].CFrame = c3 * CFrame.new(0, 0, -1.3)
				pillow.CFrame = c3 * CFrame.new(0, 0.5, -1.6)
				return true
			end, L)
			local P, H0
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.d = d
					H0 = P - d * 4
					st.S0 = S.ground(H0 - d * 1.2)
					S.anim(0.35, function(a)
						st.y = 10 * (1 - S.ease.bounce(a))
					end, function()
						S.fx("thud", { pos = st.S0, r = 3 })
					end)
				end },
				{ 0.55, function()
					if not (P and S.alive(rec)) then
						return
					end
					S.say(back, "SI DORME!", c, 0.8)
					S.anim(0.4, function(a)
						st.cushOff = a
					end, function()
						S.fade(cush[1], 0.2)
						S.fade(cush[2], 0.2)
					end)
					local lane = S.part({ size = Vector3.new(4.4, 0.1, 8), color = c, neon = true, transp = 0.55, life = 1.4, shadow = false,
						cf = S.face(S.ground(H0 + st.d * 4) + UP * 0.08, st.d) })
					S.fade(lane, 1.3)
				end },
				{ 1.2, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local said = 0
					S.anim(0.45, function(a)
						st.a1 = PI / 2 * (1 - math.clamp(a * 3, 0, 1))
						st.a2 = -PI * (1 - math.clamp(a * 3 - 1, 0, 1))
						st.a3 = PI * (1 - math.clamp(a * 3 - 2, 0, 1))
						local n = math.floor(a * 3 + 0.001)
						if n > said and n <= 3 then
							said = n
							S.show("label", S.ground(H0 + st.d * (n * 2.6 - 1.3)) + UP * 4, { tx = "CLAC!", c = SHEET, size = 0.7 + n * 0.1 })
						end
					end, function()
						if not u.alive then
							return
						end
						S.line(u, S.ground(H0) + UP * 1, S.ground(H0 + st.d * 7.8) + UP * 1, 2.4, 5 * k, { knock = 10, up = 6, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 0.75, c)
						S.say(P + UP * 6, "...E BUONANOTTE!", cD, 0.7)
					end)
				end },
				-- l'ultimo pannello si richiude a libro sopra il nemico
				{ 2.4, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.14, function(a)
						st.a3 = PI * 0.97 * a
					end, function()
						S.show("label", P + UP * 6, { tx = "BUONANOTTE!", c = cD, size = 1.3 })
						S.fx("poof", { c = SHEET, pos = P + UP, r = 3 })
						S.hit(u, P, 3.5, 9 * k, { knock = 8, up = 10, stun = 1, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.0, function()
					S.anim(0.4, function(a)
						st.a1 = PI / 2 * a
						st.a2 = -PI * a
						st.a3 = PI * (0.97 + 0.03 * a)
					end, function()
						S.anim(0.5, function(a)
							st.y = -5 * a * a
						end)
					end)
				end },
			})
		end,
	}
end
