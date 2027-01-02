-- FERRO DA STIRO (stella G, mischia): le stirate normali restano. Al primo colpo e poi ogni 4 davanti a te
-- si apre un'asse da stiro con le gambe a X e per terra si stende una corsia a righe fino al nemico
-- (l'avviso). Il ferro ci salta sopra, sbuffa "FSSSH!" e scivola lungo la corsia a tutto vapore: chi ci
-- sta sopra viene stirato (scotta e diventa piccolo) e in fondo esce una nuvola di vapore: "STIRATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(235, 235, 245)
	local STEAM = Color3.fromRGB(245, 245, 255)

	local function press(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(120, 190, 255))
		local e = S.enemy(u, 40)
		local goal = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 30))
		local d = G.flatDir(G.pos(u), goal)
		local p0 = S.ground(G.pos(u) + d * 3)
		local L = math.clamp((goal - p0).Magnitude + 4, 12, 30)
		local p1 = p0 + d * L
		local face = S.face(p0, d)
		-- l'asse: tavola + due gambe che si aprono a X
		local boardPos = p0 + d * 1.5 + UP * 2.6
		local board = S.part({ size = Vector3.new(2, 0.3, 5), cf = S.face(boardPos, d), color = CLOTH, mat = "Fabric", life = 2.6 })
		local legA = S.part({ size = Vector3.new(0.25, 3.2, 0.25), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = 2.6 })
		local legB = S.part({ size = Vector3.new(0.25, 3.2, 0.25), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = 2.6 })
		S.anim(0.4, function(a)
			local open = 0.55 * S.ease.back(a)
			local base = S.face(boardPos - UP * 1.3, d)
			legA.CFrame = base * CFrame.Angles(open, 0, 0)
			legB.CFrame = base * CFrame.Angles(-open, 0, 0)
		end)
		-- la corsia a righe (avviso) fino al nemico
		local lane = S.part({ size = Vector3.new(3.2, 0.1, L), cf = face * CFrame.new(0, 0.06, -L / 2), color = c, neon = true, transp = 0.55, life = 1.7 })
		S.warn(p1 - d * 2, 3, 0.75, c)
		local iron = S.model(item, { height = 1.7 * sz })
		S.remove(iron, 2.6)
		S.place(iron, S.face(boardPos + UP * 0.2, d))
		S.say(iron, "FSSSH!", STEAM, 0.8)
		S.show("smoke", boardPos + UP, { c = STEAM, n = 6 })
		S.anim(0.35, function(a)
			if iron.Parent then
				S.place(iron, S.face(boardPos + UP * (0.2 + math.sin(a * math.pi) * 2.5) + d * 1.5 * a, d))
			end
		end)
		G.after(0.75, function()
			if not (u.alive and iron.Parent) then
				return
			end
			local seen, prev, marks = {}, p0 + UP * 0.6, 0
			S.anim(0.5, function(a)
				local p = p0:Lerp(p1, a) + UP * 0.6
				if iron.Parent then
					S.place(iron, S.face(p, d))
				end
				local got = S.sweep(u, prev, p, 2.2, 6 * k, { knock = 20, burn = 1.5, fx = item.fx, bag = w }, seen)
				for i = 1, #got do
					S.status(got[i], "shrink", 2.5, 0.6, u)
					S.show("label", G.pos(got[i]) + UP * 4, { tx = "STIRATO!", c = c, size = 1.1 })
				end
				if a * 6 > marks and marks < 6 then
					marks = marks + 1
					S.part({ size = Vector3.new(1.6, 0.08, 1.6), cf = S.face(p - UP * 0.55, d), color = Color3.fromRGB(70, 50, 40), transp = 0.3, life = 1.6 })
				end
				prev = p
			end, function()
				S.remove(lane)
				if not u.alive then
					return
				end
				S.fx("cloud", { c = STEAM, pos = p1, r = 3, time = 0.8 })
				S.hit(u, p1 - d * 2, 3, 5 * k, { knock = 30, fx = item.fx, bag = w })
				S.fade(iron, 0.4)
				S.fade(board, 0.4)
				S.fade(legA, 0.4)
				S.fade(legB, 0.4)
			end)
		end, "ferro_da_stiro")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 4 == 1 then
				press(ps, item, w)
			end
		end,
	}
end
