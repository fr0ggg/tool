-- FIONDA GRAVITAZIONALE (stella O, move): giri attorno a un pianetino e vieni sparato lontanissimo, come sempre.
-- In piu' accanto al nemico resta sospesa una lunetta con la sua orbita tratteggiata, e da te parte una
-- cometina col codino di luce: "AGGANCIO L'ORBITA!". Fa il giro attorno alla luna sempre piu' veloce,
-- "x2!", "x3!", mentre il cerchio sotto il nemico avvisa... poi la gravita' la lancia via come una fionda
-- dritta su di lui: "FIONDATA!". La lunetta saluta "LUNA CALANTE!" e si sgonfia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOON = Color3.fromRGB(200, 200, 215)
	local COMET = Color3.fromRGB(120, 230, 255)
	local ND = 8

	local function sling(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 70)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cM = item.colors[1] or MOON
		local c = G.fxColor(item.fx, COMET)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = P + side * 8 - d * 3 + UP * 5
		local R = 4.5
		local L = 2.8
		local moon = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cM, mat = "Slate", life = L, pos = M })
		local crater = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = Color3.fromRGB(150, 150, 165), mat = "Slate", life = L })
		S.anim(0.3, function(a)
			local s = 0.5 + S.ease.back(a) * 3.5
			moon.Size = Vector3.new(s, s, s)
			crater.CFrame = CFrame.new(M) * CFrame.new(s * 0.3, s * 0.25, -s * 0.3)
		end)
		local dots = {}
		for i = 1, ND do
			local f = i / ND * math.pi * 2
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = c, neon = true, transp = 0.4, life = L, pos = M + Vector3.new(math.cos(f), 0, math.sin(f)) * R })
		end
		local comet = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, life = L, pos = G.pos(u) + UP * 2 })
		local tail = {}
		for i = 1, 2 do
			tail[i] = S.part({ shape = "Ball", size = Vector3.new(0.9 - i * 0.25, 0.9 - i * 0.25, 0.9 - i * 0.25), color = c, neon = true, transp = 0.3 + i * 0.2, life = L, pos = comet.Position })
		end
		local hist = {}
		S.loop(function(dt, t)
			if not comet.Parent then
				return false
			end
			table.insert(hist, 1, comet.Position)
			if #hist > 7 then
				table.remove(hist)
			end
			tail[1].Position = hist[math.min(3, #hist)]
			tail[2].Position = hist[#hist]
			return u.alive
		end, L)
		S.say(comet, "AGGANCIO L'ORBITA!", c, 0.6)
		local start = comet.Position
		local th0 = math.atan2((start - M).Z, (start - M).X)
		local entry = M + Vector3.new(math.cos(th0), 0, math.sin(th0)) * R
		S.anim(0.3, function(a)
			comet.Position = start:Lerp(entry, a)
		end)
		S.warn(P, 4, 1.05, c)
		G.after(0.3, function()
			local said = 1
			S.anim(0.65, function(a)
				local th = th0 + (a * 0.6 + a * a * 1.4) * math.pi * 2
				comet.Position = M + Vector3.new(math.cos(th), 0, math.sin(th)) * R
				if a > said * 0.33 and said < 3 then
					said = said + 1
					S.show("label", M + UP * 4, { tx = "x" .. said .. "!", c = c, size = 0.6 + said * 0.2 })
				end
			end, function()
				if not u.alive then
					return
				end
				local from = comet.Position
				local to = P + UP * 1.5
				local seen = {}
				local prev = from
				S.show("label", M + UP * 6, { tx = "FIONDATA!", c = c, size = 1.2 })
				S.anim(0.18, function(a)
					comet.Position = from:Lerp(to, a)
					S.sweep(u, prev, comet.Position, 2, 6 * k, { knock = 20, up = 6, fx = item.fx, bag = bag }, seen)
					prev = comet.Position
				end, function()
					S.fx("boom", { c = c, pos = P + UP, r = 4 })
					S.hit(u, P, 4, 6 * k, { knock = 28, up = 10, fx = item.fx, bag = bag, skip = seen })
					S.remove(comet)
				end)
			end)
		end, "fionda orbita")
		G.after(1.6, function()
			S.say(moon, "LUNA CALANTE!", cM, 0.6)
			S.anim(0.6, function(a)
				local s = 4 * (1 - a) + 0.1
				moon.Size = Vector3.new(s, s, s)
			end)
			S.fade(crater, 0.4)
			for i = 1, ND do
				S.fade(dots[i], 0.4)
			end
		end, "fionda via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				sling(ps, item)
			end, "fionda gravitazionale")
		end,
	}
end
