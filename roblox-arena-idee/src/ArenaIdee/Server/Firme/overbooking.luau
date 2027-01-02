-- OVERBOOKING (stella R, force): "Non c'e' posto!" e tutti spinti fuori, come sempre. Al primo uso e poi ogni
-- terzo, attorno al nemico scivolano due SEDILI imbottiti, uno per lato, entrambi col numero "12B!", e lo
-- stringono in mezzo: "PIGIA PIGIA!" (il cerchio e' l'avviso). Ma sotto di lui spunta pure un terzo sedile,
-- sempre "12B", che protesta: "MI SCUSI, E' IL MIO POSTO!". Il cuscino si carica su una molla gigante e lo
-- EIETTA in alto come un tappo: "BOIOIOING!". I tre sedili si sistemano soddisfatti: "POSTI ESAURITI".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEAT = Color3.fromRGB(200, 40, 50)
	local TRIM = Color3.fromRGB(245, 245, 245)
	local COIL = Color3.fromRGB(170, 175, 185)

	local function bump(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.postiT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SEAT
		local cT = item.colors[2] or TRIM
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local face = CFrame.lookAt(Vector3.new(0, 0, 0), -d)
		local L = 3.3
		local seats = {}
		for i = 1, 3 do
			seats[i] = {
				S.part({ size = Vector3.new(2.4, 0.7, 2.2), color = cS, mat = "Fabric", life = L }),
				S.part({ size = Vector3.new(2.4, 2.3, 0.5), color = cS, mat = "Fabric", life = L }),
				S.part({ size = Vector3.new(2, 0.5, 0.55), color = cT, life = L }),
			}
		end
		local coil = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.2, 1.2), color = COIL, mat = "Metal", life = L })
		-- sx: distanza dei sedili laterali; my: salita del sedile di mezzo; sp: molla (altezza)
		local st = { sx = 9, my = -3, sp = 0, sq = 0 }
		local function draw(s, cf)
			s[1].CFrame = cf
			s[2].CFrame = cf * CFrame.new(0, 1.4, 1)
			s[3].CFrame = cf * CFrame.new(0, 2.6, 1)
		end
		S.loop(function(dt, t)
			if not coil.Parent then
				return false
			end
			local jig = math.sin(t * 30) * 0.12 * st.sq
			draw(seats[1], CFrame.new(P - side * (st.sx + jig) + UP * 0.4) * face)
			draw(seats[2], CFrame.new(P + side * (st.sx + jig) + UP * 0.4) * face)
			draw(seats[3], CFrame.new(P + UP * (0.4 + st.my + st.sp)) * face)
			coil.Size = Vector3.new(math.max(0.2, st.sp + 0.2), 1.2, 1.2)
			coil.CFrame = CFrame.new(P + UP * (st.my + st.sp / 2 + 0.05)) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.say(u.model, "NON C'E' POSTO!", cS, 0.6)
		S.anim(0.4, function(a)
			st.sx = 9 - 5.6 * S.ease.out(a)
		end, function()
			S.say(seats[1][2], "12B!", cT, 0.5)
			S.say(seats[2][2], "12B!", cT, 0.5)
		end)
		S.warn(P, 3.2, 0.75, c)
		S.seq({
			{ 0.75, function()
				S.anim(0.15, function(a)
					st.sx = 3.4 - 1.4 * a
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				st.sq = 1
				S.show("label", P + UP * 6, { tx = "PIGIA PIGIA!", c = cT, size = 1.1 })
				S.hit(u, P, 3.2, 3 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
			end },
			{ 1.1, function()
				S.warn(P, 3.2, 0.75, c)
				S.anim(0.3, function(a)
					st.my = -3 + 2.8 * S.ease.back(a)
				end)
				S.say(P + UP * 4, "MI SCUSI, E' IL MIO POSTO!", cT, 0.8)
			end },
			{ 1.5, function()
				S.show("meter", P + UP * 6, { tx = "MOLLA", c = c, dur = 0.35 })
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				st.sq = 0
				S.anim(0.12, function(a)
					st.sp = 4 * S.ease.out(a)
				end)
				S.show("label", P + UP * 8, { tx = "BOIOIOING!", c = c, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "ball", c = cT, n = 6, size = 0.4 })
				S.hit(u, P, 3.2, 9 * k, { knock = 8, up = 32, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.anim(0.5, function(a)
					st.sp = 4 * (1 - S.ease.bounce(a))
					st.sx = 2 + 0.6 * a
				end)
			end },
			{ 2.4, function()
				S.say(P + UP * 4, "POSTI ESAURITI", cT, 0.8)
			end },
			{ 2.85, function()
				for i = 1, 3 do
					for j = 1, 3 do
						S.fade(seats[i][j], 0.4)
					end
				end
				S.fade(coil, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.postiT or 0) then
				return
			end
			bump(ps, item, w)
		end,
	}
end
