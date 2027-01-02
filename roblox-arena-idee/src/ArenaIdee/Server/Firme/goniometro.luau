-- GONIOMETRO (stella I, melee): i colpi a 180 gradi esatti restano. Al primo colpo e poi ogni quattro, per
-- terra attorno a te si stende un goniometro gigante trasparente con le tacche. "MISURIAMO!": dopo
-- l'avviso l'ago luminoso spazza tutto il mezzo cerchio da 0 a 180 gradi (0°... 90°... 180°!) colpendo chi
-- trova. Poi torna di scatto a 90 gradi, puntato dritto sul nemico: "ANGOLO RETTO!" e parte un raggio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(140, 215, 255)
	local INK = Color3.fromRGB(30, 60, 120)
	local ARC = 9

	local function measure(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		local C = S.ground(G.pos(u))
		local e = S.enemy(u, 40)
		local d = e and G.flatDir(C, G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = math.clamp(16 * (item.size or 1), 14, 20)
		local function at(theta)
			return side * math.cos(theta) + d * math.sin(theta)
		end
		-- il goniometro: disco, bordo dritto, arco di tacche
		S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2, R * 2), color = c, transp = 0.75, life = 2.7,
			cf = CFrame.new(C + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		S.part({ size = Vector3.new(R * 2, 0.15, 0.4), color = INK, neon = true, life = 2.7, cf = S.face(C + UP * 0.12, d) })
		for i = 0, ARC - 1 do
			local th = (i + 0.5) / ARC * math.pi
			local p = C + at(th) * R + UP * 0.12
			S.part({ size = Vector3.new(0.35, 0.15, R * math.pi / ARC + 0.2), color = INK, neon = true, life = 2.7,
				cf = CFrame.lookAt(p, p + at(th + math.pi / 2)) })
		end
		local needle = S.part({ size = Vector3.new(0.5, 0.3, R), color = c, neon = true, life = 2.7 })
		local st = { th = 0 }
		local function place()
			if needle.Parent then
				needle.CFrame = CFrame.lookAt(C + at(st.th) * (R / 2) + UP * 0.6, C + at(st.th) * R + UP * 0.6)
			end
		end
		place()
		S.say(u.model, "MISURIAMO!", c, 0.7)
		S.warn(C, R, 0.8, c)
		S.seq({
			-- l'ago spazza da 0 a 180
			{ 0.8, function()
				if not u.alive then
					return
				end
				local seen, shown = {}, 0
				S.anim(0.6, function(a)
					st.th = math.pi * a
					place()
					if u.alive then
						S.sweep(u, C + UP * 1.5, C + at(st.th) * R + UP * 1.5, 1.6, 6 * k, { knock = 20, fx = item.fx, bag = w }, seen)
					end
					local mark = math.floor(a * 2 + 0.001)
					if mark >= shown then
						shown = mark + 1
						S.show("label", C + at(st.th) * R + UP * 3, { tx = tostring(mark * 90) .. "°", c = INK, size = 0.8 })
					end
				end)
			end },
			-- torna a 90: avviso del raggio
			{ 1.5, function()
				if not u.alive then
					return
				end
				local from = st.th
				S.anim(0.2, function(a)
					st.th = from + (math.pi / 2 - from) * S.ease.back(a)
					place()
				end)
				S.say(C + d * (R * 0.6) + UP * 4, "ANGOLO RETTO!", c, 0.8)
				S.warn(C + d * (R * 0.7), 3, 0.65, c)
				S.part({ size = Vector3.new(4.4, 0.12, R + 2), color = c, neon = true, transp = 0.6, life = 0.65, cf = S.face(C + d * ((R + 2) / 2) + UP * 0.15, d) })
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.fx("line", { big = true, c = c, from = C + UP * 1.5, to = C + d * (R + 2) + UP * 1.5, w = 1.2 })
				S.show("label", C + d * R + UP * 4, { tx = "90° ESATTI!", c = c, size = 1.1 })
				S.line(u, C + UP * 1.5, C + d * (R + 2) + UP * 1.5, 2.2, 6 * k, { knock = 45, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			measure(ps, item, w)
		end,
	}
end
