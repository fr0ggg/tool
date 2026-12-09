-- TAVOLETTA D'ARGILLA (stella S, throw): la tavoletta lanciata in fronte resta. In piu' accanto al nemico
-- si pianta una TAVOLETTA gigante di argilla fresca e uno stilo ci incide tre segni inventati, uno alla
-- volta: "LEGGI QUI!". Ogni segno ricompare grande e luminoso per terra sotto il nemico (l'avviso) e fa
-- quello che dice: l'ONDA fa ondeggiare il pavimento, l'OCCHIO tondo fa saltar su un bordo d'argilla,
-- "BOP!", e la FRECCIA lo spinge via lontano: "VIA DI QUA!". La tavoletta, soddisfatta: "MESSAGGIO RICEVUTO?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(190, 120, 75)
	local OCHRE = Color3.fromRGB(215, 160, 70)
	local DARK = Color3.fromRGB(90, 55, 35)
	-- i tre segni inventati (tratti da punto a punto, coordinate tra -1 e 1) e cosa dicono
	local SIGNS = {
		{ name = "ONDA!", segs = { { -1, 0, -0.33, 0.6 }, { -0.33, 0.6, 0.33, -0.6 }, { 0.33, -0.6, 1, 0 } } },
		{ name = "OCCHIO!", segs = { { -1, 0, 0, 1 }, { 0, 1, 1, 0 }, { 1, 0, 0, -1 }, { 0, -1, -1, 0 } }, dot = true },
		{ name = "FRECCIA!", segs = { { 0, -1, 0, 1 }, { 0, 1, -0.6, 0.4 }, { 0, 1, 0.6, 0.4 } } },
	}

	local function seg(a, b, w, col, life, nrm, neon)
		local len = math.max((b - a).Magnitude, 0.1)
		local p = S.part({ size = Vector3.new(w, 0.12, len), color = col, life = life, neon = neon })
		p.CFrame = CFrame.lookAt((a + b) / 2, b, nrm)
		return p
	end

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or CLAY
		local cO = item.colors[2] or OCHRE
		local cD = item.colors[3] or DARK
		local c = G.fxColor(item.fx, cO)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local T = S.ground(P + sd * 7.5) + UP * 5
		local tab = S.part({ size = Vector3.new(6, 9, 0.8), color = cC, mat = "Slate", life = L, cf = CFrame.fromMatrix(T, sd, UP) })
		local stylus = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.35, 0.35), color = cO, mat = "Wood", life = L })
		S.fly(tab, T + UP * 14, T, 0.25, 0)
		S.say(T + UP * 6, "LEGGI QUI!", cO, 0.7)
		local function tabPt(x, y)
			return T - d * 0.45 + sd * x + UP * y
		end
		local function gPt(x, y)
			return S.ground(P + sd * x + d * y) + UP * 0.07
		end
		local glows = {}
		local function carve(i, t0)
			local sg = SIGNS[i]
			local row = 2.8 - (i - 1) * 2.8
			G.after(t0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local list = {}
				for j = 1, #sg.segs do
					local s = sg.segs[j]
					seg(tabPt(s[1] * 0.9, row + s[2] * 0.9), tabPt(s[3] * 0.9, row + s[4] * 0.9), 0.25, cD, L - t0, -d)
					list[#list + 1] = seg(gPt(s[1] * 3, s[2] * 3), gPt(s[3] * 3, s[4] * 3), 0.6, c, 1.2, UP, true)
				end
				if sg.dot then
					list[#list + 1] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, life = 1.2, cf = CFrame.new(gPt(0, 0)) })
				end
				glows[i] = list
				local tip = tabPt(0, row)
				stylus.CFrame = CFrame.lookAt(tip - d * 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
				S.anim(0.25, function(a)
					local p = tabPt(math.sin(a * 12) * 0.9, row + math.cos(a * 9) * 0.5)
					stylus.CFrame = CFrame.lookAt(p - d * 2 + UP * 0.6, p) * CFrame.Angles(0, math.pi / 2, 0)
				end)
				S.show("label", T + UP * (row + 1), { tx = sg.name, c = cD, size = 0.7 })
				S.warn(P, 3.4, 0.6, c)
			end, "tavoletta incide")
		end
		local function done(i)
			local list = glows[i] or {}
			for j = 1, #list do
				if list[j].Parent then
					S.fade(list[j], 0.3)
				end
			end
		end
		carve(1, 0.3)
		carve(2, 1.15)
		carve(3, 2.0)
		-- 1) l'onda
		G.after(0.95, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("ring", P + UP, { c = cO, r = 4 })
			S.show("label", P + UP * 5, { tx = "ONDULA!", c = cO, size = 1 })
			S.fx("quake", { pos = P, r = 4 })
			S.hit(u, P, 3.4, 4 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
			done(1)
		end, "tavoletta onda")
		-- 2) l'occhio: salta su un bordo d'argilla
		G.after(1.8, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6, 6), color = cC, mat = "Slate", life = 0.8 })
			S.anim(0.15, function(a)
				local h = 2.4 * S.ease.back(a)
				rim.Size = Vector3.new(math.max(h, 0.1), 6, 6)
				rim.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			end, function()
				S.fade(rim, 0.4)
			end)
			S.show("label", P + UP * 5, { tx = "BOP!", c = cC, size = 1.1 })
			S.hit(u, P, 3.4, 4 * k, { knock = 2, up = 24, fx = item.fx, bag = rec })
			done(2)
		end, "tavoletta occhio")
		-- 3) la freccia: via di qua
		G.after(2.65, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.say(P + UP * 6, "VIA DI QUA!", cO, 0.7)
			S.fx("cone", { c = cO, dir = d, from = P - d * 2, range = 10 })
			S.hit(u, P - d * 1.5, 3.8, 7 * k, { knock = 28, stun = 0.4, fx = item.fx, bag = rec })
			done(3)
		end, "tavoletta freccia")
		G.after(3.0, function()
			S.say(tab, "MESSAGGIO RICEVUTO?", cO, 0.7)
			S.fade(stylus, 0.3)
			S.fade(tab, 0.5)
		end, "tavoletta fine")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "tavoletta")
		end,
	}
end
