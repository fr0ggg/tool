-- POLTRONA (stella J, buff): sprofondi nella poltrona e niente ti scalfisce, come sempre. In piu' alle
-- spalle del nemico compare una poltrona reclinabile di velluto: i braccioli si allungano come braccia
-- ("SIEDITI COMODO!") e lo tirano a sedere. Si accende il cerchio sotto la poltrona, "CLIC!": scatta la
-- leva del relax, lo schienale va giu' di colpo e il poggiapiedi salta su come una catapulta, lanciandolo
-- in aria a gambe all'aria: "RELAX TOTALE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VELVET = Color3.fromRGB(130, 25, 45)
	local GOLD = Color3.fromRGB(230, 185, 70)

	local function recline(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VELVET
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local C = S.ground(P + d * 3)
		local L = 3.6
		local seat = S.part({ size = Vector3.new(4, 1.4, 3.6), color = cV, mat = "Fabric", life = L })
		local back = S.part({ size = Vector3.new(4, 4.4, 0.9), color = cV, mat = "Fabric", life = L })
		local armL = S.part({ size = Vector3.new(0.9, 1, 3.6), color = cV, mat = "Fabric", life = L })
		local armR = S.part({ size = Vector3.new(0.9, 1, 3.6), color = cV, mat = "Fabric", life = L })
		local pawL = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cG, mat = "Metal", life = L })
		local pawR = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cG, mat = "Metal", life = L })
		local foot = S.part({ size = Vector3.new(3.6, 1.6, 0.6), color = cV, mat = "Fabric", life = L })
		local lever = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = cG, mat = "Metal", life = L })
		-- rb = schienale (0 dritto), fr = poggiapiedi (0 giu'), ext = braccioli allungati, lv = leva
		local st = { y = -6, rb = 0.15, fr = 0, ext = 0, lv = 0 }
		S.loop(function()
			if not seat.Parent then
				return false
			end
			local base = S.face(C + UP * st.y, -d)
			seat.CFrame = base * CFrame.new(0, 1.3, 0)
			back.CFrame = base * CFrame.new(0, 2, 1.8) * CFrame.Angles(st.rb, 0, 0) * CFrame.new(0, 2.2, 0)
			for s = -1, 1, 2 do
				local a = base * CFrame.new(s * 2.4, 2.4, -st.ext)
				if s < 0 then
					armL.CFrame = a
					pawL.CFrame = a * CFrame.new(0, 0, -1.9)
				else
					armR.CFrame = a
					pawR.CFrame = a * CFrame.new(0, 0, -1.9)
				end
			end
			foot.CFrame = base * CFrame.new(0, 1.2, -1.8) * CFrame.Angles(st.fr, 0, 0) * CFrame.new(0, -0.8, 0)
			lever.CFrame = base * CFrame.new(2.95, 1.6, 0.4) * CFrame.Angles(-st.lv, 0, 0) * CFrame.new(0, 0.7, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = -6 * (1 - S.ease.back(a))
		end)
		S.warn(P, 3, 0.7, c)
		S.seq({
			{ 0.3, function()
				S.say(back, "SIEDITI COMODO!", cG, 0.8)
				S.anim(0.4, function(a)
					st.ext = 3.2 * S.ease.out(a)
				end)
			end },
			-- i braccioli lo afferrano e lo tirano a sedere
			{ 0.7, function()
				if not (u.alive and e.alive) then
					return
				end
				S.hitOne(u, e, 3 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
				G.knock(e, G.flatDir(G.pos(e), C) * 22 + UP * 6)
				S.anim(0.35, function(a)
					st.ext = 3.2 * (1 - a)
				end)
				S.warn(C, 3.5, 0.8, c)
			end },
			{ 1.4, function()
				S.show("label", C + UP * 6, { tx = "CLIC!", c = cG, size = 0.9 })
				S.anim(0.1, function(a)
					st.lv = 1.2 * a
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.rb = 0.15 + 1.1 * a
					st.fr = 2.4 * a
				end)
				S.show("label", C + UP * 7, { tx = "RELAX TOTALE!", c = cV, size = 1.2 })
				S.show("sparkle", C + UP * 3, { c = cG, n = 10 })
				S.hit(u, C, 3.5, 9 * k, { knock = 12, up = 45, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				S.anim(0.5, function(a)
					st.y = -6 * a * a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			recline(ps, item)
		end,
	}
end
