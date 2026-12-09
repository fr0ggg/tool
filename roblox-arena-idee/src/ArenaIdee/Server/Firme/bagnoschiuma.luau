-- BAGNOSCHIUMA (stella J, aura): la nuvola di schiuma che rallenta resta. In piu' sul nemico cade una
-- spruzzata di bagnoschiuma ("SPLOT!") e arriva una SPAZZOLA DA SCHIENA gigante col manico lungo: lo
-- strofina avanti e indietro, "STROFINA! STROFINA!", e la schiuma cresce e lo rallenta. Poi la spazzola si
-- alza, prende la rincorsa di lato e... "SPAZZOLATA!": lo spazza via in una nuvola di bolle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(235, 248, 255)
	local BLUE = Color3.fromRGB(120, 200, 255)
	local WOOD = Color3.fromRGB(205, 160, 105)

	local function scrub(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[1] or BLUE)
		local cF = item.colors[2] or FOAM
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local handle = S.part({ size = Vector3.new(0.5, 0.5, 8 * sz), color = WOOD, mat = "Wood", life = L })
		local head = S.part({ size = Vector3.new(1.8 * sz, 0.9, 3.4 * sz), color = c, mat = "Wood", life = L })
		local bristle = S.part({ size = Vector3.new(1.6 * sz, 0.6, 3.2 * sz), color = cF, mat = "Fabric", life = L })
		local foam = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cF, mat = "Glass", transp = 0.25, life = L })
		-- st.x = strofinata (avanti/indietro), st.h = quota della spazzola, st.foam = schiuma accumulata
		local st = { x = 0, h = 8, foam = 0, at = nil }
		local axis = (UP * 0.85 + d * 0.5).Unit
		S.loop(function(dt, t)
			if not head.Parent then
				return false
			end
			local hp = st.at or (P + UP * (2.4 + st.h) + side * st.x)
			local hcf = CFrame.lookAt(hp, hp + side) * CFrame.Angles(0, 0, 0)
			head.CFrame = hcf
			bristle.CFrame = hcf * CFrame.new(0, -0.7, 0)
			local hc = hp + axis * (4 * sz)
			handle.CFrame = CFrame.lookAt(hc, hc + axis)
			local s = 0.5 + st.foam * 4 * sz
			foam.Size = Vector3.new(s, s * 0.7, s)
			foam.CFrame = CFrame.new(P + UP * (s * 0.3))
			return true
		end, L)
		local bottle = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.3, 1.3), color = c, life = 0.9,
			cf = CFrame.new(P + UP * 10) * CFrame.Angles(0, 0, -math.pi / 2) })
		S.say(bottle, "SPLOT!", c, 0.5)
		S.fade(bottle, 0.8)
		S.warn(P, 3.6, 0.7, c)
		S.anim(0.5, function(a)
			st.h = 8 * (1 - S.ease.out(a))
		end)
		-- tre strofinate
		for i = 1, 3 do
			G.after(0.4 + (i - 1) * 0.3, function()
				if not (u.alive and head.Parent) then
					return
				end
				local x0 = st.x
				local x1 = (i % 2 == 1) and 2.2 or -2.2
				S.anim(0.25, function(a)
					st.x = x0 + (x1 - x0) * S.ease.inOut(a)
				end)
			end, "bagnoschiuma strofina")
		end
		for i = 1, 3 do
			G.after(0.7 + (i - 1) * 0.3, function()
				if not u.alive then
					return
				end
				st.foam = i / 3
				S.say(P + UP * (6 + i * 0.4), "STROFINA!", cF, 0.25)
				S.show("props", P + UP * 2, { mode = "ball", c = cF, c2 = c, n = 4, size = 0.5 })
				S.hit(u, P, 3.6, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
			end, "bagnoschiuma colpo")
		end
		local W = P + side * 7 * sz + UP * 3
		S.seq({
			{ 1.45, function()
				if not (u.alive and head.Parent) then
					return
				end
				S.say(P + UP * 9, "E ORA... LA SCHIENA!", c, 0.6)
				S.warn(P, 4.5 * sz, 0.7, c)
				local from = P + UP * 2.4 + side * st.x
				S.anim(0.45, function(a)
					st.at = from:Lerp(W, S.ease.out(a))
				end)
			end },
			{ 2.15, function()
				if not (u.alive and head.Parent) then
					return
				end
				local seen = {}
				local to = P - side * 6 * sz + UP * 2
				S.anim(0.18, function(a)
					local p = W:Lerp(to, a)
					S.sweep(u, st.at, p, 3 * sz, 8 * k, { knock = 22, up = 8, slow = 2, fx = item.fx, bag = bag }, seen)
					st.at = p
				end)
				S.show("label", P + UP * 6, { tx = "SPAZZOLATA!", c = cF, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "ball", c = cF, c2 = c, n = 12, size = 0.8 })
				S.show("smoke", P + UP * 1, { c = cF, n = 8 })
			end },
			{ 2.5, function()
				for _, p in ipairs({ handle, head, bristle, foam }) do
					S.fade(p, 0.3)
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
			scrub(ps, item)
		end,
	}
end
