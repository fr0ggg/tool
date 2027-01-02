-- PANCIA (stella R, melee): la panciata rimbalzante resta. Al primo colpo e poi ogni quattro accanto al
-- nemico atterra un PANCIONE-TAMBURO gigante, tondo e rosa con l'ombelico e i bordi da tamburo, e due
-- bacchette ci suonano sopra: "BOM!" e il pancione fa un saltello verso il nemico, "BOM!" un altro (ogni
-- volta il cerchio avvisa). Al "BO-BO-BOM!" rimbalza altissimo e gli ricade addosso: "BOINGG!". Poi
-- trema tutto come una gelatina dalle risate: "IH IH IH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(255, 190, 170)
	local RIM = Color3.fromRGB(255, 205, 60)
	local STICK = Color3.fromRGB(170, 115, 60)

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			return
		end
		p.Size = Vector3.new(v.Magnitude, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function drum(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local s = math.clamp(item.size or 1, 0.8, 1.5)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 170))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local R = 2.6 * s
		local belly = S.part({ shape = "Ball", size = Vector3.new(2 * R, 2 * R, 2 * R), color = item.colors[1] or SKIN, life = L })
		local navel = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(190, 110, 110), life = L })
		local rim1 = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2 * R * 0.8, 2 * R * 0.8), color = RIM, life = L })
		local rim2 = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2 * R * 0.8, 2 * R * 0.8), color = RIM, life = L })
		local st1 = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.3, 0.3), color = STICK, mat = "Wood", life = L })
		local st2 = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.3, 0.3), color = STICK, mat = "Wood", life = L })
		local st = { pos = P - d * 7, h = 22, sq = 0, b1 = 0, b2 = 0 }
		S.loop(function(dt, t)
			if not belly.Parent then
				return false
			end
			local sq = st.sq
			local c0 = st.pos + UP * (R * (1 - sq) + st.h)
			belly.Size = Vector3.new(2 * R * (1 + sq), 2 * R * (1 - sq), 2 * R * (1 + sq))
			local f = CFrame.lookAt(c0, c0 - d)
			belly.CFrame = f
			navel.CFrame = f * CFrame.new(0, -0.2 * R, -R * (1 + sq) + 0.15)
			local vert = CFrame.Angles(0, 0, math.pi / 2)
			rim1.CFrame = CFrame.new(c0 + UP * R * 0.62 * (1 - sq)) * vert
			rim2.CFrame = CFrame.new(c0 - UP * R * 0.62 * (1 - sq)) * vert
			local top = c0 + UP * R * (1 - sq)
			-- le bacchette battono sulla cima del pancione
			rod(st1, top + side * 1.2 + UP * (0.4 + 2.2 * st.b1), top + side * 3 + UP * (1.6 + 2.6 * st.b1), 0.3)
			rod(st2, top - side * 1.2 + UP * (0.4 + 2.2 * st.b2), top - side * 3 + UP * (1.6 + 2.6 * st.b2), 0.3)
			return true
		end, L)
		local function beat(which, txt)
			local key = which == 1 and "b1" or "b2"
			S.anim(0.1, function(a)
				st[key] = 1 - a
			end, function()
				S.anim(0.2, function(a)
					st[key] = a
				end)
			end)
			S.anim(0.25, function(a)
				st.sq = 0.25 * math.sin(a * math.pi)
			end)
			if txt then
				S.show("label", st.pos + UP * (2 * R + 3), { tx = txt, c = RIM, size = 0.9 })
			end
			S.show("ring", st.pos + UP * 0.5, { c = c, r = 3 })
		end
		local function hop(to, t, hgt)
			local from = st.pos
			S.anim(t, function(a)
				st.pos = from:Lerp(to, a)
				st.h = hgt * 4 * a * (1 - a)
			end, function()
				st.h = 0
			end)
		end
		-- cade dal cielo accanto al nemico
		S.anim(0.35, function(a)
			st.h = 22 * (1 - a * a)
		end, function()
			st.h = 0
			S.fx("thud", { pos = st.pos, r = 3 })
		end)
		st.b1, st.b2 = 1, 1
		-- ogni saltello rimira il nemico quando si accende il cerchio (poi il punto resta fermo)
		local function aim()
			if e.alive and (G.pos(e) - G.pos(u)).Magnitude < 40 then
				P = S.ground(G.pos(e))
			end
			return P
		end
		local L1 = P - d * 3
		S.seq({
			{ 0.4, function()
				L1 = aim()
				S.warn(L1, 3.5, 0.6, c)
				beat(1, "BOM!")
				hop(L1, 0.6, 4)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.hit(u, L1, 3.5, 3 * k, { knock = 8, fx = item.fx, bag = w })
				aim()
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 1.05, function()
				beat(2, "BOM!")
				hop(P, 0.6, 4)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3.5, 3 * k, { knock = 8, fx = item.fx, bag = w })
				local P0 = st.pos
				local P1 = aim()
				S.warn(P1, 5, 1.05, c)
				-- il rimbalzo grande scivola sopra il nuovo punto
				S.anim(1.0, function(a)
					st.pos = P0:Lerp(P1, math.min(1, a * 1.4))
				end)
			end },
			{ 1.7, function()
				beat(1, "BO-")
			end },
			{ 1.8, function()
				beat(2, "BO-")
			end },
			{ 1.9, function()
				beat(1, "BOM!")
				S.say(belly, "WOOOH!", c, 0.6)
				S.anim(0.4, function(a)
					st.h = 14 * S.ease.out(a)
				end)
			end },
			{ 2.35, function()
				S.anim(0.35, function(a)
					st.h = 14 * (1 - a * a)
				end)
			end },
			{ 2.7, function()
				st.h = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BOINGG!", c = c, size = 1.4 })
				S.fx("quake", { pos = P, r = 5 })
				S.shake(P, 0.6)
				S.hit(u, P, 5, 8 * k, { knock = 40, up = 14, stun = 0.5, fx = item.fx, bag = w })
				S.anim(0.7, function(a)
					st.sq = 0.3 * math.sin(a * math.pi * 6) * (1 - a)
				end)
				S.say(P + UP * (2 * R + 2), "IH IH IH!", item.colors[1] or SKIN, 0.7)
			end },
			{ 3.2, function()
				for _, p in ipairs({ belly, navel, rim1, rim2, st1, st2 }) do
					S.fade(p, 0.3)
				end
				S.show("confetti", P + UP * 3, { c = c, n = 14 })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.panT or -10) < 3.5 then
				return
			end
			w.panT = G.now()
			drum(ps, item, w)
		end,
	}
end
