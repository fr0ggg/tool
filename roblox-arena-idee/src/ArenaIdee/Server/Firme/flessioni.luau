-- FLESSIONI (stella K, buff): cento flessioni e diventi grande e forzuto come sempre. In piu' ti viene
-- dietro anche il pavimento: sotto il nemico un quadrato di parquet mette fuori due braccine coi guanti e
-- fa le flessioni pure lui, "ANCHE IO MI ALLENO!". "UNO!", "DUE!": a ogni spinta il nemico fa un saltello
-- (il cerchio avvisa ogni volta). Al "TRE!" spinge con tutte le forze e lo lancia in alto: "IN FORMA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PARQUET = Color3.fromRGB(205, 160, 105)
	local GLOVE = Color3.fromRGB(245, 245, 245)
	local BAND = Color3.fromRGB(230, 60, 60)

	local function pavimento(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[2] or BAND
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.4
		local tile = S.part({ size = Vector3.new(6, 0.6, 6), color = PARQUET, mat = "WoodPlanks", life = L })
		local arms, gloves, bands = {}, {}, {}
		for i = 1, 2 do
			arms[i] = S.part({ size = Vector3.new(0.6, 1, 0.6), color = PARQUET, mat = "SmoothPlastic", life = L })
			gloves[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = GLOVE, mat = "SmoothPlastic", life = L })
			bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 0.8, 0.8), color = cB, mat = "Fabric", life = L })
		end
		local face = S.face(P, d)
		local st = { h = -0.6 }
		S.loop(function(dt, t)
			if not tile.Parent then
				return false
			end
			local top = st.h + 0.3
			tile.CFrame = face * CFrame.new(0, st.h, 0)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				local len = math.max(0.4, top - 0.6 + 0.8)
				gloves[i].CFrame = face * CFrame.new(sx * 3.9, 0.6, 0)
				arms[i].Size = Vector3.new(0.6, len, 0.6)
				arms[i].CFrame = face * CFrame.new(sx * 3.5, (top + 0.6) / 2, 0)
				bands[i].CFrame = face * CFrame.new(sx * 3.75, 1.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.h = -0.6 + 0.9 * a
		end)
		S.say(tile, "ANCHE IO MI ALLENO!", c, 0.9)
		S.warn(P, 4, 0.6, c)
		local function push(hgt, dur, word, dmg, opts)
			S.anim(dur, function(a)
				st.h = 0.3 + hgt * math.sin(a * math.pi)
			end)
			if not u.alive then
				return
			end
			S.show("label", P + UP * (4 + hgt), { tx = word, c = c, size = 0.8 + hgt * 0.12 })
			S.hit(u, P, 4, dmg * k, opts)
		end
		S.seq({
			{ 0.6, function()
				push(1.2, 0.35, "UNO!", 2, { knock = 0, up = 10, stun = 0.6, fx = item.fx, bag = bag })
				S.warn(P, 4, 0.55, c)
			end },
			{ 1.15, function()
				push(1.2, 0.35, "DUE!", 2, { knock = 0, up = 10, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 1.2, function()
				S.say(tile, "E ORA... CON TUTTE LE FORZE!", PARQUET, 0.7)
				S.warn(P, 4, 0.6, c)
			end },
			{ 1.8, function()
				push(3.2, 0.5, "TRE! IN FORMA!", 8, { knock = 6, up = 32, stun = 0.4, fx = item.fx, bag = bag })
				if u.alive then
					S.show("confetti", P + UP * 4, { c = cB, c2 = GLOVE, n = 12 })
					S.shake(P, 1)
				end
			end },
			{ 2.6, function()
				S.fade(tile, 0.35)
				for i = 1, 2 do
					S.fade(arms[i], 0.35)
					S.fade(gloves[i], 0.35)
					S.fade(bands[i], 0.35)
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
				pavimento(ps, item)
			end, "flessioni")
		end,
	}
end
