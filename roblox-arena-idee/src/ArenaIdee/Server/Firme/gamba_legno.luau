-- GAMBA DI LEGNO (stella G, aura): il pestone normale resta. In piu' dal cielo scende una GAMBA DI LEGNO
-- gigante appesa ai fili come una marionetta, con la croce di legno del burattinaio lassu' in alto: "FILI
-- PRONTI!" (il cerchio a terra e' l'avviso). La croce si inclina, la gamba carica all'indietro... e "PEDATA!":
-- un calcione a pendolo che spedisce lontano il nemico. Poi la gamba dondola ancora un po', "DONDOLO...",
-- e i fili la tirano su fino a sparire nel cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 110, 60)
	local DARK = Color3.fromRGB(100, 65, 35)
	local STRING = Color3.fromRGB(235, 235, 235)

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len > 0.05 then
			p.Size = Vector3.new(w, w, len)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	local function puppet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cw = item.colors[1] or WOOD
		local cd = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cw)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local LEG = 6
		local L = 2.8
		local crossA = S.part({ size = Vector3.new(0.5, 0.5, 4), color = cd, mat = "Wood", life = L })
		local crossB = S.part({ size = Vector3.new(0.5, 0.5, 3), color = cd, mat = "Wood", life = L })
		local strings = {}
		for i = 1, 3 do
			strings[i] = S.part({ size = Vector3.new(0.08, 0.08, 1), color = STRING, life = L })
		end
		local thigh = S.part({ size = Vector3.new(1.8, 2.6, 1.8), color = cw, mat = "Wood", life = L })
		local peg = S.part({ size = Vector3.new(0.9, LEG - 2.6, 0.9), color = cw, mat = "Wood", life = L })
		local band = S.part({ size = Vector3.new(1.9, 0.4, 1.9), color = cd, life = L })
		local foot = S.part({ shape = "Ball", size = Vector3.new(1.3, 1, 1.3), color = cd, mat = "Wood", life = L })
		-- ang = oscillazione della gamba (positivo = verso il nemico), y = quanto e' ancora in cielo, tilt = croce
		local st = { ang = 0, y = 12, tilt = 0 }
		local hip0 = P - d * 3.2 + UP * 6.6
		local function footPos()
			local hip = hip0 + UP * st.y
			return (S.face(hip, d) * CFrame.Angles(st.ang, 0, 0) * CFrame.new(0, -LEG, 0)).Position
		end
		S.loop(function()
			if not thigh.Parent then
				return false
			end
			local hip = hip0 + UP * st.y
			local rot = S.face(hip, d) * CFrame.Angles(st.ang, 0, 0)
			thigh.CFrame = rot * CFrame.new(0, -1.3, 0)
			peg.CFrame = rot * CFrame.new(0, -2.6 - (LEG - 2.6) / 2, 0)
			band.CFrame = rot * CFrame.new(0, -2.6, 0)
			foot.CFrame = rot * CFrame.new(0, -LEG, 0)
			local top = hip + UP * 7
			local cross = S.face(top, d) * CFrame.Angles(st.tilt, 0, 0)
			crossA.CFrame = cross
			crossB.CFrame = cross * CFrame.Angles(0, math.pi / 2, 0)
			bar(strings[1], (cross * CFrame.new(0, 0, -2)).Position, (rot * CFrame.new(0, -LEG, 0)).Position, 0.08)
			bar(strings[2], (cross * CFrame.new(-1.4, 0, 0)).Position, (rot * CFrame.new(-0.9, 0, 0)).Position, 0.08)
			bar(strings[3], (cross * CFrame.new(1.4, 0, 0)).Position, (rot * CFrame.new(0.9, 0, 0)).Position, 0.08)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = 12 * (1 - S.ease.out(a))
		end)
		S.say(hip0 + UP * 8, "FILI PRONTI!", cw, 0.7)
		S.warn(P, 3.5, 1.1, c)
		S.seq({
			{ 0.5, function()
				-- carica: la croce si inclina e la gamba va indietro
				S.anim(0.5, function(a)
					local b = S.ease.out(a)
					st.ang = -1.1 * b
					st.tilt = 0.35 * b
				end)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				local seen = {}
				local prev = footPos()
				S.anim(0.18, function(a)
					st.ang = -1.1 + 2.4 * a
					st.tilt = 0.35 - 0.8 * a
					local f = footPos()
					if u.alive then
						S.sweep(u, prev, f, 2.4, 10 * k, { knock = 30, up = 16, stun = 0.4, fx = item.fx, bag = bag }, seen)
					end
					prev = f
				end, function()
					S.show("label", P + UP * 6, { tx = "PEDATA!", c = cw, size = 1.4 })
					S.show("props", P + UP * 2, { mode = "cube", c = cw, c2 = cd, n = 6, size = 0.4 })
					S.shake(P, 0.5)
				end)
			end },
			{ 1.4, function()
				S.say(hip0 + UP * 4, "DONDOLO...", cd, 0.6)
				S.anim(0.7, function(a)
					st.ang = 1.3 * math.cos(a * math.pi * 3) * (1 - a)
					st.tilt = -0.45 * (1 - a)
				end)
			end },
			{ 2.1, function()
				S.anim(0.45, function(a)
					st.y = 16 * a * a
				end, function()
					for _, p in ipairs({ crossA, crossB, thigh, peg, band, foot, strings[1], strings[2], strings[3] }) do
						S.fade(p, 0.15)
					end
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
			puppet(ps, item)
		end,
	}
end
