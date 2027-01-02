-- DECOLLO (stella K, move): rombo di motori e ti alzi in volo come un aereo, come sempre. In piu' da te
-- fino al nemico si srotola una PISTA con le lucine che corrono verso di lui (l'avviso): "PISTA LIBERA!".
-- All'inizio della pista un elastico tira indietro un aeroplanino di legno a elica, "TIIIRA...", e "VIA!":
-- sfreccia sulla pista, arrivato sotto il nemico tira su il muso e se lo porta in cielo: "DECOLLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ASPHALT = Color3.fromRGB(70, 72, 80)
	local LIGHT = Color3.fromRGB(255, 230, 120)
	local OFF = Color3.fromRGB(120, 110, 80)
	local WOOD = Color3.fromRGB(190, 140, 85)
	local NL = 6

	local function runway(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or Color3.fromRGB(250, 250, 250)
		local cR = item.colors[2] or Color3.fromRGB(225, 50, 50)
		local c = G.fxColor(item.fx, cR)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local A = S.ground(G.pos(u))
			local d = G.flatDir(A, P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local sd = Vector3.new(-d.Z, 0, d.X)
			A = A + d * 3
			local len = math.max(4, (P - A).Magnitude + 2)
			local L = 3
			local strip = S.part({ size = Vector3.new(3.2, 0.12, 0.2), color = ASPHALT, life = L })
			local lights = {}
			for i = 1, NL do
				lights[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = OFF, life = L })
			end
			local posts = { S.part({ size = Vector3.new(0.4, 2.2, 0.4), color = WOOD, mat = "Wood", life = L }),
				S.part({ size = Vector3.new(0.4, 2.2, 0.4), color = WOOD, mat = "Wood", life = L }) }
			local band = S.part({ size = Vector3.new(0.15, 0.15, 1), color = cR, life = L })
			local body = S.part({ size = Vector3.new(0.9, 0.9, 3), color = cW, life = L })
			local wing = S.part({ size = Vector3.new(4.2, 0.2, 1), color = cR, life = L })
			local tail = S.part({ size = Vector3.new(0.2, 1.1, 0.7), color = cR, life = L })
			local prop = S.part({ size = Vector3.new(0.2, 1.8, 0.25), color = WOOD, mat = "Wood", life = L })
			-- roll = pista srotolata, lit = luce accesa, pos/pitch = aeroplanino, pull = elastico tirato
			local st = { roll = 0, lit = 0, pos = A + UP * 1, pitch = 0, pull = 0, band = true }
			S.loop(function(dt, t)
				if not strip.Parent then
					return false
				end
				local l = len * st.roll + 0.2
				strip.Size = Vector3.new(3.2, 0.12, l)
				strip.CFrame = S.face(A + d * (l / 2) + UP * 0.06, d)
				for i = 1, NL do
					lights[i].CFrame = CFrame.new(A + d * (len * i / (NL + 1)) * st.roll + UP * 0.25)
					lights[i].Color = (st.lit == i) and LIGHT or OFF
					lights[i].Material = (st.lit == i) and Enum.Material.Neon or Enum.Material.SmoothPlastic
				end
				local back = A - d * 1.2
				posts[1].CFrame = CFrame.new(back + sd * 1.6 + UP * 1.1)
				posts[2].CFrame = CFrame.new(back - sd * 1.6 + UP * 1.1)
				local pcf = S.face(st.pos, d) * CFrame.Angles(st.pitch, 0, 0)
				if st.band then
					local M = back - d * st.pull * 1.8 + UP * 1.6
					band.Size = Vector3.new(0.15, 0.15, 3.2)
					band.CFrame = CFrame.lookAt(M, M + sd)
				end
				body.CFrame = pcf
				wing.CFrame = pcf * CFrame.new(0, 0.1, -0.2)
				tail.CFrame = pcf * CFrame.new(0, 0.7, 1.3)
				prop.CFrame = pcf * CFrame.new(0, 0, -1.6) * CFrame.Angles(0, 0, t * 30)
				return t < L - 0.05
			end, L)
			S.anim(0.3, function(a)
				st.roll = S.ease.out(a)
			end)
			S.say(A + UP * 4, "PISTA LIBERA!", cW, 0.7)
			S.warn(P, 3.5, 1.3, c)
			-- le lucine corrono verso il nemico due volte
			S.anim(0.9, function(a)
				st.lit = math.floor((a * 2 % 1) * NL) + 1
			end, function()
				st.lit = 0
			end)
			S.seq({
				{ 0.2, function()
					S.say(body, "TIIIRA...", cR, 0.5)
					local p0 = st.pos
					S.anim(0.55, function(a)
						st.pull = S.ease.out(a)
						st.pos = p0 - d * 1.8 * st.pull
					end)
				end },
				{ 0.85, function()
					st.pull = 0
					st.band = false
					band.Transparency = 1
					S.say(body, "VIA!", cW, 0.4)
					local seen = {}
					local from = st.pos
					local last = from
					S.anim(0.45, function(a)
						st.pos = from:Lerp(P + UP * 1, a * a)
						if u.alive then
							S.sweep(u, last, st.pos, 2.2, 3 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
						end
						last = st.pos
					end)
				end },
				{ 1.3, function()
					local from = st.pos
					S.anim(0.7, function(a)
						st.pitch = 0.9 * math.min(1, a * 3)
						st.pos = from + d * 10 * a + UP * 14 * a * a
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "DECOLLATO!", c = cR, size = 1.3 })
					S.show("smoke", P + UP, { c = cW, n = 6 })
					S.hit(u, P, 3.5, 6 * k, { knock = 10, up = 28, fx = item.fx, bag = bag })
				end },
				{ 2.1, function()
					S.say(body, "ARRIVEDERCI!", cW, 0.5)
				end },
				{ 2.5, function()
					S.fade(strip, 0.3)
					S.fade(band, 0.3)
					for i = 1, NL do
						S.fade(lights[i], 0.3)
					end
					for i = 1, 2 do
						S.fade(posts[i], 0.3)
					end
					S.fade(body, 0.3)
					S.fade(wing, 0.3)
					S.fade(tail, 0.3)
					S.fade(prop, 0.3)
				end },
			})
		end, "decollo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			runway(ps, item)
		end,
	}
end
