-- ASSAGGIO GRATIS (stella P, buff): l'assaggino che ti ridà un po' di vita resta. In piu' sopra il nemico
-- arriva un vassoio d'argento con la campana a cupola: "UN ASSAGGINO?". La campana gli cala addosso, "TOC!",
-- e si rialza... "UN ALTRO?", "TOC!" (ogni volta il cerchio avvisa). Per finire dal vassoio salta giu' un
-- cubetto di formaggio gigante con lo stecchino e la bandierina, e gli piomba in testa: "UNO SOLO A TESTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local CHEESE = Color3.fromRGB(250, 210, 80)
	local FLAG = Color3.fromRGB(230, 60, 60)

	local function tasting(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or CHEESE
		local cS = SILVER
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local T = P + UP * 9
		local tray = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.6, 5.6), color = cS, mat = "Metal", cf = CFrame.new(T) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(4.6, 3.6, 4.6), color = cS, mat = "Metal", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cS, mat = "Metal", life = L })
		local cube = S.part({ size = Vector3.new(2.2, 2.2, 2.2), color = cY, transp = 1, life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.18, 0.18), color = Color3.fromRGB(225, 200, 150), mat = "Wood", transp = 1, life = L })
		local flag = S.part({ size = Vector3.new(0.05, 0.6, 0.9), color = FLAG, transp = 1, life = L })
		local st = { y = 0.6, cube = T + UP * 1.25, spin = 0 }
		S.loop(function(dt, t)
			if not dome.Parent then
				return false
			end
			local D = T + UP * st.y
			dome.CFrame = CFrame.new(D)
			knob.CFrame = CFrame.new(D + UP * 1.9)
			local cf = CFrame.new(st.cube) * CFrame.Angles(0, st.spin, 0)
			cube.CFrame = cf
			stick.CFrame = cf * CFrame.new(0, 1.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			flag.CFrame = cf * CFrame.new(0, 2.8, 0.5) * CFrame.Angles(math.sin(t * 9) * 0.3, 0, 0)
			return true
		end, L)
		S.say(T + UP * 3, "UN ASSAGGINO?", cY, 0.8)
		-- la campana scende sul nemico e torna sul vassoio
		local function slam(at, text)
			S.seq({
				{ at - 0.6, function()
					S.warn(P, 3, 0.6, c)
					if text then
						S.say(T + UP * 3, text, cY, 0.5)
					end
				end },
				{ at - 0.12, function()
					S.anim(0.12, function(a)
						st.y = 0.6 - 7.4 * a * a
					end)
				end },
				{ at, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5.5, { tx = "TOC!", c = cS, size = 0.9 })
					S.shake(P, 0.3)
					S.hit(u, P, 3, 4 * k, { knock = 3, stun = 0.3, fx = item.fx, bag = bag })
					S.anim(0.3, function(a)
						st.y = -6.8 + 7.4 * S.ease.out(a)
					end)
				end },
			})
		end
		slam(0.7, nil)
		slam(1.6, "UN ALTRO?")
		S.seq({
			-- la campana si alza: sul vassoio c'e' il cubetto
			{ 2.0, function()
				cube.Transparency = 0
				stick.Transparency = 0
				flag.Transparency = 0
				S.anim(0.3, function(a)
					st.y = 0.6 + 4 * S.ease.out(a)
				end)
				S.warn(P, 3.5, 0.75, c)
				S.say(T + UP * 6, "ULTIMO ASSAGGIO!", cY, 0.6)
			end },
			{ 2.3, function()
				local from = st.cube
				S.anim(0.45, function(a)
					st.cube = from:Lerp(P + UP * 1.1, a) + UP * math.sin(a * math.pi) * 3
					st.spin = a * 8
				end)
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "UNO SOLO A TESTA!", c = FLAG, size = 1.2 })
				S.show("props", P + UP * 2, { mode = "cube", c = cY, n = 10, size = 0.5 })
				S.hit(u, P, 3.5, 8 * k, { knock = 20, up = 6, fx = item.fx, bag = bag })
			end },
			{ 3.1, function()
				for _, p in ipairs({ tray, dome, knob, cube, stick, flag }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				tasting(ps, item)
			end, "assaggio_gratis")
		end,
	}
end
