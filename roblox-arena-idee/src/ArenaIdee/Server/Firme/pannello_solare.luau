-- PANNELLO SOLARE (stella L, build): il pannello che raccoglie il sole e cura chi gli sta vicino resta. In
-- piu' accanto a te spunta un pannellone che si apre a fisarmonica: un raggio di sole lo colpisce e la sua
-- batteria si riempie... finche' passa una NUVOLETTA davanti al sole: "EHI! TOGLITI!". La nuvola se ne va,
-- "100%!", il pannello si gira verso il nemico (corsia e cerchio d'avviso) e gli restituisce tutto il sole
-- in un colpo: "RAGGIO SOLARE!", una lama di luce dorata che scotta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NAVY = Color3.fromRGB(25, 45, 110)
	local SILVER = Color3.fromRGB(190, 195, 205)
	local SUN = Color3.fromRGB(255, 220, 70)
	local W, H = 2.6, 3.4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cN = item.colors[1] or NAVY
			local cS = item.colors[2] or SILVER
			local c = G.fxColor(item.fx, SUN)
			local L = 3.6
			local d = G.flatDir(G.pos(u), spot)
			if d.Magnitude < 0.1 then
				d = dir or Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local g = S.ground(G.pos(u) - side * 4)
			local center = g + UP * 4.2
			S.part({ size = Vector3.new(0.4, 4, 0.4), color = cS, mat = "Metal", life = L, cf = CFrame.new(g + UP * 2) })
			local panels = {}
			for i = 1, 3 do
				panels[i] = S.part({ size = Vector3.new(W, 0.2, H), color = cN, mat = "Glass", life = L })
			end
			local batt = S.part({ size = Vector3.new(0.9, 2, 0.9), color = cS, transp = 0.6, life = L, cf = CFrame.new(g + side * 1.4 + UP * 1) })
			local fill = S.part({ size = Vector3.new(0.7, 0.1, 0.7), color = SUN, neon = true, life = L })
			local ray = S.part({ size = Vector3.new(1.6, 30, 1.6), color = SUN, neon = true, transp = 1, life = L, cf = CFrame.new(center + UP * 15) })
			local st = { open = 0, tilt = 0.3, charge = 0, face = d }
			S.loop(function()
				if not panels[1].Parent then
					return false
				end
				local n = (UP * math.cos(st.tilt) + st.face * math.sin(st.tilt)).Unit
				local right = Vector3.new(-st.face.Z, 0, st.face.X)
				local pcf = CFrame.fromMatrix(center, right, n)
				local fold = math.pi * (1 - st.open)
				panels[2].CFrame = pcf
				panels[1].CFrame = pcf * CFrame.new(-W / 2, 0.05, 0) * CFrame.Angles(0, 0, -fold) * CFrame.new(-W / 2, 0, 0)
				panels[3].CFrame = pcf * CFrame.new(W / 2, 0.1, 0) * CFrame.Angles(0, 0, fold) * CFrame.new(W / 2, 0, 0)
				local hgt = math.max(0.1, 1.8 * st.charge)
				fill.Size = Vector3.new(0.7, hgt, 0.7)
				fill.CFrame = CFrame.new(g + side * 1.4 + UP * (0.1 + hgt / 2))
				return S.alive(rec)
			end, L)
			S.say(center + UP * 3, "CLAC-CLAC!", cS, 0.5)
			S.anim(0.4, function(a)
				st.open = S.ease.back(a)
			end)
			local P, cloud
			S.seq({
				{ 0.4, function()
					ray.Transparency = 0.55
					S.anim(0.6, function(a)
						st.charge = 0.6 * a
					end)
				end },
				{ 0.75, function()
					-- la nuvoletta passa davanti al sole
					cloud = {}
					for i = 1, 3 do
						cloud[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4) * (i == 2 and 1.3 or 1), color = Color3.new(1, 1, 1), life = 1.6 })
					end
					S.anim(1.1, function(a)
						local x = (a < 0.5) and (1 - S.ease.out(a * 2)) or -S.ease.inOut((a - 0.5) * 2)
						local cp = center + UP * 7 + side * (x * 10)
						for i = 1, 3 do
							if cloud[i].Parent then
								cloud[i].CFrame = CFrame.new(cp + side * ((i - 2) * 1.7) + UP * (i == 2 and 0.5 or 0))
							end
						end
						ray.Transparency = (a > 0.3 and a < 0.75) and 0.95 or 0.55
					end, function()
						for i = 1, 3 do
							S.remove(cloud[i])
						end
					end)
				end },
				{ 1.15, function()
					S.say(center + UP * 3, "EHI! TOGLITI!", SUN, 0.6)
				end },
				{ 1.6, function()
					S.anim(0.3, function(a)
						st.charge = 0.6 + 0.4 * a
					end)
				end },
				{ 1.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or spot)
					local fd = G.flatDir(center, P)
					local from = st.face
					if fd.Magnitude > 0.1 then
						S.anim(0.3, function(a)
							st.face = from:Lerp(fd, a).Unit
							st.tilt = 0.3 + 1.0 * a
						end)
					end
					S.show("label", center + UP * 4, { tx = "100%!", c = SUN, size = 1 })
					ray.Transparency = 1
					S.warn(P, 3.5, 0.7, c)
					local A = center
					for i = 1, 2 do
						S.warn(S.ground(A):Lerp(P, i / 3), 2.2, 0.7, c)
					end
					S.part({ size = Vector3.new(0.3, 0.3, (P + UP * 2 - A).Magnitude), color = SUN, neon = true, transp = 0.7, life = 0.7, cf = CFrame.lookAt((A + P + UP * 2) / 2, P + UP * 2) })
				end },
				{ 2.6, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local A = center
					local B = P + UP * 2 + (P - S.ground(A)).Unit * 3
					S.show("label", P + UP * 7, { tx = "RAGGIO SOLARE!", c = SUN, size = 1.3 })
					local beam = S.part({ size = Vector3.new(1.4, 1.4, (B - A).Magnitude), color = SUN, neon = true, transp = 0.1, life = 0.6, cf = CFrame.lookAt((A + B) / 2, B) })
					S.fade(beam, 0.5)
					S.fx("beamhit", { c = SUN, pos = P + UP * 2 })
					S.show("flash", P, { c = SUN, r = 9 })
					S.line(u, A, B, 2.2, 7 * k, { knock = 16, burn = 1.5, fx = item.fx, bag = rec })
					S.hit(u, P, 3.5, 6 * k, { knock = 10, fx = item.fx, bag = rec })
					st.charge = 0
				end },
				{ 3.1, function()
					for i = 1, 3 do
						S.fade(panels[i], 0.4)
					end
					S.fade(batt, 0.4)
					S.fade(fill, 0.4)
				end },
			})
		end,
	}
end
