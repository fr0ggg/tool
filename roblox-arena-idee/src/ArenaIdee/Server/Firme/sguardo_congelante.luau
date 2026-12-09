-- SGUARDO CONGELANTE (stella Q, beam): lo sguardo gelido che rallenta resta. Al primo sguardo e poi ogni
-- terzo, attorno al nemico si monta da sola una CORNICE DI GHIACCIO, i quattro lati che arrivano scivolando:
-- "SORRIDI...". "CLIC!": dentro la cornice si forma una lastra di brina e lui resta congelato come in una
-- foto ricordo. Poi la lastra scricchiola, "CRIC... CRAC...", e va in mille schegge: "FOTO VENUTA MOSSA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local FROST = Color3.fromRGB(110, 190, 255)
	local WHITE = Color3.fromRGB(250, 252, 255)

	local function snap(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.snapBusy = G.now() + 2.6
		local k = S.mul(item)
		local cI = item.colors[1] or ICE
		local c = G.fxColor(item.fx, FROST)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = P + UP * 3.5 - d * 1.5
		local W, H = 7, 7
		-- i quattro lati: dove finiscono e da dove arrivano
		local spec = {
			{ Vector3.new(W, 0.7, 0.7), UP * (H / 2), UP * 9 },
			{ Vector3.new(W, 0.7, 0.7), -UP * (H / 2), -side * 10 },
			{ Vector3.new(0.7, H, 0.7), -side * (W / 2), -side * 10 + UP * 4 },
			{ Vector3.new(0.7, H, 0.7), side * (W / 2), side * 10 + UP * 4 },
		}
		local bars = {}
		for i = 1, 4 do
			bars[i] = S.part({ size = spec[i][1], color = cI, mat = "Ice", transp = 0.15, life = 2.6, cf = S.face(C + spec[i][2] + spec[i][3], d) })
		end
		local pane = S.part({ size = Vector3.new(W - 0.6, H - 0.6, 0.25), color = WHITE, mat = "Ice", transp = 1, life = 2.6, cf = S.face(C, d) })
		S.anim(0.5, function(a)
			local b = S.ease.back(a)
			for i = 1, 4 do
				if bars[i].Parent then
					bars[i].CFrame = S.face(C + spec[i][2] + spec[i][3] * (1 - b), d)
				end
			end
		end)
		-- lo sguardo: due fili di brina dagli occhi alla cornice
		local eye = G.pos(u) + UP * 1.6
		for i = 0, 2 do
			G.after(i * 0.25, function()
				if u.alive then
					S.fx("line", { c = cI, from = eye + side * 0.3, to = C + side * 0.6, w = 0.2 })
					S.fx("line", { c = cI, from = eye - side * 0.3, to = C - side * 0.6, w = 0.2 })
				end
			end, "sguardo fili")
		end
		S.say(u.model, "SORRIDI...", cI, 0.7)
		S.warn(P, 4, 0.8, c)
		S.show("glyphs", C + UP * 4, { tx = "*", c = cI, n = 5 })
		S.seq({
			{ 0.8, function()
				if not (u.alive and pane.Parent) then
					return
				end
				pane.Transparency = 0.35
				S.show("flash", P, { c = WHITE, r = 14 })
				S.show("label", C + UP * 5, { tx = "CLIC!", c = WHITE, size = 1.3 })
				S.fx("pulse", { c = cI, pos = P + UP, r = 4 })
				S.hit(u, P, 4, 5 * k, { knock = 0, freeze = 1, fx = item.fx, bag = w })
			end },
			{ 1.3, function()
				if not (u.alive and pane.Parent) then
					return
				end
				S.warn(P, 4.5, 0.6, c)
				S.say(C + UP * 4.5, "CRIC... CRAC...", cI, 0.5)
				S.anim(0.55, function(a)
					if pane.Parent then
						pane.CFrame = S.face(C + side * (math.sin(a * 60) * 0.12 * a), d)
					end
				end)
			end },
			{ 1.9, function()
				S.remove(pane)
				for i = 1, 4 do
					local b = bars[i]
					if b.Parent then
						local p0 = b.Position
						S.fly(b, p0, S.ground(p0 + spec[i][3] * 0.5 - d * 2), 0.45, 3, function() S.fade(b, 0.2) end)
					end
				end
				if not u.alive then
					return
				end
				S.show("props", C, { mode = "wedge", c = cI, n = 10, size = 0.5 })
				S.show("label", C + UP * 6, { tx = "FOTO VENUTA MOSSA!", c = cI, size = 1 })
				S.fx("blast", { c = cI, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, 7 * k, { knock = 24, up = 8, slow = 1.5, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.snapBusy or 0) then
				return
			end
			snap(ps, item, w)
		end,
	}
end
