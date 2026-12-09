-- SMALTO (stella L, shoot): gli spruzzi appiccicosi restano. Al primo colpo e poi ogni cinque accanto a
-- te compare una BOCCETTA di smalto gigante: il tappo si svita da solo e vola via col pennellino. Sotto
-- il nemico si accende il cerchio e il pennello gli dipinge per terra tre strisce lucide di colori diversi,
-- "SWISH! SWISH! SWISH!": ogni passata lo rallenta e l'ultima lo incolla. Poi lo strato finale di
-- brillantini gli esplode sotto i piedi: "CHE BRILLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local GLITTER = Color3.fromRGB(255, 240, 160)
	local LEN = 7

	local function paint(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(240, 50, 160)
		local cCap = item.colors[2] or BLACK
		local cols = { c1, c1:Lerp(Color3.fromRGB(120, 60, 255), 0.5), c1:Lerp(Color3.fromRGB(255, 200, 60), 0.5) }
		local c = G.fxColor(item.fx, c1)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u) - side * 3.5)
		local T = 3.4
		local bottle = S.part({ size = Vector3.new(2.6, 2.8, 2.6), color = c1, mat = "Glass", transp = 0.15, life = T,
			cf = CFrame.new(B + UP * 1.4) })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.2, 1.2), color = c1, mat = "Glass", life = T,
			cf = CFrame.new(B + UP * 3.1) * CFrame.Angles(0, 0, math.pi / 2) })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1, 1), color = cCap, life = T })
		local brush = S.part({ size = Vector3.new(0.7, 1, 0.3), color = c1, life = T })
		local P = S.ground(G.pos(e))
		local F = S.face(P, d)
		local st = { pos = B + UP * 4.6, ang = 0, tilt = 0 }
		S.loop(function(dt, t)
			if not cap.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.ang, 0) * CFrame.fromAxisAngle(side, st.tilt)
			cap.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			brush.CFrame = cf * CFrame.new(0, -1.7, 0)
			return t < T - 0.05
		end, T)
		S.anim(0.4, function(a)
			st.ang = a * math.pi * 4
			st.pos = B + UP * (4.6 + 2 * a)
		end)
		S.say(B + UP * 7, "SVITA, SVITA!", c1, 0.7)
		S.warn(P, 4.5, 1.0, c)
		local strokes = {}
		for i = 1, 3 do
			local off = (i - 2) * 1.5
			local a0 = (F * CFrame.new(-LEN / 2, 0.15, off)).Position
			local a1 = (F * CFrame.new(LEN / 2, 0.15, off)).Position
			G.after(0.5 + (i - 1) * 0.35, function()
				if not (cap.Parent and u.alive) then
					return
				end
				local s = S.part({ size = Vector3.new(0.1, 0.25, 1.2), color = cols[i], mat = "Glass", life = T })
				strokes[i] = s
				local p0 = st.pos
				S.anim(0.3, function(a)
					if a < 0.4 then
						st.pos = p0:Lerp(a0 + UP * 2, a / 0.4)
						st.tilt = 0.6
					else
						local b = (a - 0.4) / 0.6
						local tipP = a0:Lerp(a1, b)
						st.pos = tipP + UP * 2
						local ln = math.max(0.1, LEN * b)
						s.Size = Vector3.new(ln, 0.25, 1.2)
						s.CFrame = F * CFrame.new(-LEN / 2 + ln / 2, 0.15, off)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (4 + i), { tx = "SWISH!", c = cols[i], size = 0.8 })
					local _, list = S.hit(u, P, 4.5, 3 * k, { knock = 3, slow = 1.5, fx = item.fx, bag = w })
					if i == 3 then
						for j = 1, #list do
							S.status(list[j].u, "glue", 1.2)
						end
						S.warn(P, 4.5, 0.7, GLITTER)
					end
				end)
			end, "smalto passata")
		end
		S.seq({
			{ 0.9, function()
				S.warn(P, 4.5, 0.7, c)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CHE BRILLO!", c = GLITTER, size = 1.2 })
				S.show("sparkle", P + UP * 2, { c = GLITTER, n = 14 })
				S.show("confetti", P + UP * 3, { c = cols[1], c2 = GLITTER, n = 12 })
				S.hit(u, P, 4.5, 5 * k, { knock = 12, up = 9, fx = item.fx, bag = w })
			end },
			{ 2.7, function()
				for _, p in ipairs({ bottle, neck, cap, brush, strokes[1], strokes[2], strokes[3] }) do
					if p and p.Parent then
						S.fade(p, 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			paint(ps, item, w)
		end,
	}
end
