-- MEDAGLIONE (stella S, buff): apri il ciondolo e la foto della nonna rincuora te e gli amici, come sempre.
-- In piu' il CIONDOLO A CUORE diventa gigante e parte verso il nemico facendo le capriole, e a ogni
-- atterraggio batte come un cuore: "TUM!"... "TUM!"... (ogni volta il cerchio avvisa dove cade). All'ultimo
-- salto gli piomba addosso, si apre come un libro e dentro la cornice si accende la foto: "CIAO TESORO!",
-- e un'onda di cuoricini dorati lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local RED = Color3.fromRGB(220, 50, 70)
	local PHOTO = Color3.fromRGB(255, 240, 200)
	local SC = 1.6

	-- un mezzo cuore piatto: due lobi (dischi) e la punta (quadrato girato)
	local LOCAL = {
		CFrame.new(-0.9 * SC, 0.5 * SC, 0) * CFrame.Angles(0, math.pi / 2, 0),
		CFrame.new(0.9 * SC, 0.5 * SC, 0) * CFrame.Angles(0, math.pi / 2, 0),
		CFrame.new(0, -0.45 * SC, 0) * CFrame.Angles(0, 0, math.pi / 4),
	}

	local function go(ps, item)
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
		local cG = item.colors[1] or GOLD
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local halves = {}
		for h = 1, 2 do
			halves[h] = {}
			for i = 1, 3 do
				local size = (i < 3) and Vector3.new(0.5, 2.6 * SC, 2.6 * SC) or Vector3.new(1.85 * SC, 1.85 * SC, 0.5)
				halves[h][i] = S.part({ shape = (i < 3) and "Cylinder" or nil, size = size, color = cG, mat = "Metal", life = L })
			end
		end
		local photo = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.2 * SC, 1.8 * SC), color = PHOTO, life = L })
		local spots = { U:Lerp(P, 0.34), U:Lerp(P, 0.67), P }
		-- pos = centro del cuore, flip = capriola, open = apertura dell'anta davanti
		local st = { pos = U + d * 3 + UP * 2.5, flip = 0, open = 0 }
		S.loop(function(dt, t)
			if not photo.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(st.flip, 0, 0)
			local back = cf * CFrame.new(0, 0, 0.3)
			local front = cf * CFrame.new(-2.2 * SC, 0, -0.3) * CFrame.Angles(0, st.open, 0) * CFrame.new(2.2 * SC, 0, 0)
			for i = 1, 3 do
				halves[1][i].CFrame = back * LOCAL[i]
				halves[2][i].CFrame = front * LOCAL[i]
			end
			photo.CFrame = cf * CFrame.new(0, 0.1 * SC, 0.02) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.say(u.root, "TUM-TUM!", cR, 0.6)
		local from = st.pos
		for i = 1, 3 do
			local t0 = 0.25 + (i - 1) * 0.6
			local a0 = from
			if i > 1 then
				a0 = spots[i - 1] + UP * 2.6 * SC
			end
			local to = spots[i] + UP * 2.6 * SC
			S.seq({
				{ t0, function()
					S.warn(spots[i], 3.2, 0.55, c)
					S.anim(0.55, function(a)
						st.pos = a0:Lerp(to, a) + UP * (5 * math.sin(a * math.pi))
						st.flip = -a * math.pi * 2
					end)
				end },
				{ t0 + 0.55, function()
					st.flip = 0
					S.show("label", spots[i] + UP * 7, { tx = "TUM!", c = cR, size = 0.7 + i * 0.15 })
					S.shake(spots[i], 0.3 + i * 0.15)
					if u.alive then
						S.hit(u, spots[i], 3.2, ((i == 3) and 5 or 3) * k, { knock = 4, slow = (i == 3) and 1.2 or nil, fx = item.fx, bag = bag })
					end
				end },
			})
		end
		S.seq({
			{ 2.05, function()
				S.warn(P, 4.5, 0.65, c)
				S.anim(0.4, function(a)
					st.open = S.ease.back(a) * math.rad(150)
				end)
				photo.Material = Enum.Material.Neon
				S.say(P + UP * 9, "CIAO TESORO!", cR, 0.9)
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				S.show("glyphs", P + UP * 4, { tx = "♥", c = cG, c2 = cR, mode = "burst", n = 16, dur = 0.8 })
				S.show("ring", P + UP * 3, { c = cG, r = 6 })
				S.hit(u, P, 4.5, 8 * k, { knock = 14, up = 26, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.anim(0.2, function(a)
					st.open = math.rad(150) * (1 - a)
				end)
			end },
			{ 3.2, function()
				for h = 1, 2 do
					for i = 1, 3 do
						S.fade(halves[h][i], 0.3)
					end
				end
				S.fade(photo, 0.3)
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
				go(ps, item)
			end, "medaglione")
		end,
	}
end
