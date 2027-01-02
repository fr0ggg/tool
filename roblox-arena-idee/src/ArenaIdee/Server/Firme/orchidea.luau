-- ORCHIDEA (stella S, aura): il profumo esotico che fa innamorare i nemici resta. In piu' accanto al
-- nemico atterra un'ORCHIDEA in vaso di vetro, viziatissima come le orchidee vere: "SOLO TRE CUBETTI DI
-- GHIACCIO, GRAZIE!". Dal cielo cadono i cubetti uno alla volta, ognuno sul suo cerchio: "UNO...",
-- "DUE...", "TRE.". Ma ne arriva un QUARTO: "QUATTRO?!". Capriccio da diva: il vaso trema, le radici
-- aeree grigie frustano tutto attorno (il cerchio grande avvisa), "INACCETTABILE!", e il nemico vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(230, 60, 170)
	local WHITE = Color3.fromRGB(250, 240, 250)
	local ROOT = Color3.fromRGB(155, 175, 145)
	local ICE = Color3.fromRGB(185, 235, 255)
	local NR = 6

	local function diva(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or FUCHSIA
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cF)
		local L = 3.8
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 4.5
		local st = { shake = 0, whip = 0, on = true }
		local pot = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 2, 2), color = ICE, mat = "Glass", transp = 0.35, life = L })
		local stem = S.part({ size = Vector3.new(0.18, 2.6, 0.18), color = ROOT, life = L })
		local petals = {}
		for i = 1, 4 do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 1.5, 0.9), color = cW, life = L })
		end
		local lip = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.8, 0.7), color = cF, life = L })
		local roots = {}
		for i = 1, NR do
			roots[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.25, 0.25), color = ROOT, life = L })
		end
		S.loop(function(dt, t)
			if not (st.on and pot.Parent) then
				return false
			end
			local O = B + side * math.sin(t * 45) * 0.18 * st.shake
			pot.CFrame = CFrame.new(O + UP * 1) * CFrame.Angles(0, 0, math.pi / 2)
			stem.CFrame = CFrame.new(O + UP * 3.3)
			local H = O + UP * 4.8
			local face = CFrame.lookAt(H, H - side)
			for i = 1, 4 do
				local a = i * math.pi / 2 + math.pi / 4 + math.sin(t * 3) * 0.08
				petals[i].CFrame = face * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.8, 0)
			end
			lip.CFrame = face * CFrame.new(0, -0.4 - 0.15 * st.shake * math.abs(math.sin(t * 30)), -0.35)
			for i = 1, NR do
				local a = i * math.pi * 2 / NR + t * 0.6 * st.whip * 6
				local len = 1.4 + 4.6 * st.whip
				local droop = 0.9 - 0.75 * st.whip
				roots[i].Size = Vector3.new(len, 0.25, 0.25)
				roots[i].CFrame = CFrame.new(O + UP * 1.4) * CFrame.Angles(0, a, -droop) * CFrame.new(len / 2, 0, 0)
			end
			return true
		end, L)
		S.say(lip, "SOLO TRE CUBETTI DI GHIACCIO, GRAZIE!", cF, 1.1)
		local words = { "UNO...", "DUE...", "TRE." }
		local function cube(i, t0, real)
			G.after(t0, function()
				local Q
				if real then
					Q = S.ground((e.alive and G.pos(e)) or P) + side * (i - 2) * 0.6
					S.warn(Q, 2.6, 0.6, ICE)
				else
					Q = B
				end
				local ic = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = ICE, mat = "Glass", transp = 0.2, life = 1.6 })
				S.fly(ic, Q + UP * 18, Q + UP * (real and 0.8 or 2.4), 0.6, 0, nil, 0.5)
				G.after(0.6, function()
					S.fade(ic, 0.5)
					if not u.alive then
						return
					end
					if real then
						S.show("label", Q + UP * 5, { tx = words[i], c = ICE, size = 0.8 })
						S.show("props", Q + UP, { c = ICE, n = 5, mode = "cube" })
						S.hit(u, Q, 2.6, 4 * k, { knock = 4, slow = 1, fx = item.fx, bag = bag })
					else
						st.shake = 1
						S.show("label", B + UP * 7, { tx = "QUATTRO?!", c = cF, size = 1.1 })
						S.warn(B, 6.5, 0.7, c)
					end
				end, "orchidea cubetto")
			end, "orchidea cade")
		end
		cube(1, 0.4, true)
		cube(2, 0.95, true)
		cube(3, 1.5, true)
		cube(4, 1.75, false)
		S.seq({
			{ 2.75, function()
				S.say(lip, "INACCETTABILE!", cF, 0.8)
				S.anim(0.2, function(a)
					st.whip = S.ease.back(a)
				end)
			end },
			{ 3.0, function()
				if not u.alive then
					return
				end
				S.show("glyphs", B + UP * 3, { tx = "♥", c = cF, n = 8, mode = "burst", r = 4 })
				local _, list = S.hit(u, B, 6.5, 8 * k, { knock = 26, up = 10, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "charm", 1.2, 1, u)
				end
			end },
			{ 3.3, function()
				st.on = false
				S.fade(pot, 0.4)
				S.fade(stem, 0.4)
				S.fade(lip, 0.4)
				for i = 1, 4 do
					S.fade(petals[i], 0.4)
				end
				for i = 1, NR do
					S.fade(roots[i], 0.4)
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
			G.after(0.2, function()
				diva(ps, item)
			end, "orchidea")
		end,
	}
end
