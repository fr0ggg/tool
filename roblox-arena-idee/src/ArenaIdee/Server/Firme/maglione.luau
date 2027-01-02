-- MAGLIONE (stella L, aura): la lana che pizzica e confonde chi ti sta vicino resta. In piu' sul nemico
-- cala dall'alto un MAGLIONE GIGANTE a righe ("TAGLIA UNICA!") che gli si infila addosso: "PIZZICA!".
-- Lui si dimena, le maniche sbattono per aria e non trova il buco per la testa. A forza di strofinare la
-- lana si carica di elettricita' statica (scintille gialle): "ZAP!", la scossa lo sbalza e il maglione vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 150, 80)
	local RED = Color3.fromRGB(200, 50, 50)
	local YELLOW = Color3.fromRGB(255, 235, 80)

	local function sweater(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or GREEN
		local c2 = item.colors[2] or RED
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = CFrame.lookAt(P, P - d)
		local R = F - F.Position
		local st = { y = 14, wob = 0, flail = 0, T = 0 }
		local parts = {}
		local function mk(shape, size, color)
			local p = S.part({ shape = shape, size = size * sz, color = color, mat = "Fabric", life = 3.4 })
			parts[#parts + 1] = p
			return p
		end
		local body = mk(nil, Vector3.new(4.6, 4.4, 2.6), c1)
		local collar = mk("Cylinder", Vector3.new(0.6, 2.6, 2.6), c2)
		local stripes = { mk(nil, Vector3.new(4.7, 0.5, 2.7), c2), mk(nil, Vector3.new(4.7, 0.5, 2.7), c2) }
		local sleeves = { mk(nil, Vector3.new(1.4, 4, 1.4), c1), mk(nil, Vector3.new(1.4, 4, 1.4), c1) }
		local cuffs = { mk(nil, Vector3.new(1.5, 0.6, 1.5), c2), mk(nil, Vector3.new(1.5, 0.6, 1.5), c2) }
		S.loop(function(dt)
			if not body.Parent then
				return false
			end
			st.T = st.T + dt
			local base = CFrame.new(P + UP * (3.4 * sz + st.y)) * R * CFrame.Angles(0, 0, st.wob)
			body.CFrame = base
			collar.CFrame = base * CFrame.new(0, 2.3 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			stripes[1].CFrame = base * CFrame.new(0, 0.6 * sz, 0)
			stripes[2].CFrame = base * CFrame.new(0, -0.9 * sz, 0)
			for i = 1, 2 do
				local s = i * 2 - 3
				local ang = s * (0.25 + st.flail * (0.6 + 0.6 * math.sin(st.T * 14 + i * 2)))
				local sl = base * CFrame.new(s * 2.9 * sz, 1.7 * sz, 0) * CFrame.Angles(0, 0, ang) * CFrame.new(0, -2 * sz, 0)
				sleeves[i].CFrame = sl
				cuffs[i].CFrame = sl * CFrame.new(0, -2 * sz, 0)
			end
			return true
		end, 3.4)
		S.warn(P, 4 * sz, 0.9, c)
		S.say(P + UP * 11, "TAGLIA UNICA!", c2, 0.9)
		S.anim(0.85, function(a)
			st.y = 14 * (1 - a * a)
		end)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PIZZICA!", c = c2, size = 1.2 })
				S.show("glyphs", P + UP * 5, { tx = "!?", c = c1, n = 6 })
				local _, list = S.hit(u, P, 4 * sz, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "confuse", 2.2, 1, u)
					S.say(list[n].u.model or P, "DOV'E' IL BUCO?!", c1, 1.1)
				end
				st.flail = 1
				S.anim(1.1, function(a)
					st.wob = math.sin(a * math.pi * 8) * 0.2
				end)
			end },
			{ 1.15, function()
				S.warn(P, 5 * sz, 0.9, YELLOW)
				S.show("sparkle", P + UP * 4, { c = YELLOW, n = 8 })
				S.show("glyphs", P + UP * 6, { tx = "CRIC", c = YELLOW, n = 3 })
			end },
			{ 1.6, function()
				S.show("sparkle", P + UP * 4, { c = YELLOW, n = 12 })
				S.say(P + UP * 11, "CRIC... CRAC...", YELLOW, 0.5)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "ZAP!", c = YELLOW, size = 1.4 })
				local C = P + UP * 3.5 * sz
				for i = 0, 3 do
					local a = i * math.pi / 2 + 0.4
					S.fx("bolt", { c = YELLOW, from = C, to = P + (d * math.cos(a) + side * math.sin(a)) * 5 * sz })
				end
				S.hit(u, P, 5 * sz, 8 * k, { knock = 12, up = 14, stun = 0.6, fx = item.fx, bag = bag })
				st.flail = 0.3
				S.anim(0.5, function(a)
					st.y = 10 * a
					st.wob = a * 1.2
				end, function()
					for i = 1, #parts do
						if parts[i].Parent then
							S.fade(parts[i], 0.3)
						end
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
			sweater(ps, item)
		end,
	}
end
