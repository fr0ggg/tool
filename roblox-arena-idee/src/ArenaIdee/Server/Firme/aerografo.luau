-- AEROGRAFO (stella I, beam): la nuvola di vernice che acceca resta. Al primo spruzzo e poi ogni terzo
-- davanti al nemico cala una MASCHERINA di cartone con una stella ritagliata: "PSST! PSST! PSST!", ci
-- spruzzi attraverso e quando il cartone si alza per terra resta una grande stella rosa fresca di vernice
-- che appiccica chi ci sta sopra ("FRESCO!"). Poi la vernice si secca e scoppia: "SPLAT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(190, 150, 100)
	local PINK = Color3.fromRGB(255, 80, 190)

	-- una stella a cinque punte fatta di cinque barrette (centro, asse "su" e asse "lato" del piano)
	local function star(ctr, ax, side, R, c, life)
		local pts, bars = {}, {}
		for i = 0, 4 do
			local a = math.pi / 2 + i * math.pi * 2 / 5
			pts[i] = ctr + ax * (math.sin(a) * R) + side * (math.cos(a) * R)
		end
		for i = 0, 4 do
			local a, b = pts[i], pts[(i + 2) % 5]
			local L = (b - a).Magnitude
			bars[#bars + 1] = S.part({ size = Vector3.new(0.35, 0.35, L), cf = CFrame.lookAt((a + b) / 2, b), color = c, neon = true, life = life })
		end
		return bars
	end

	local function stencil(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or PINK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P - d * 3 + UP * 3.5
		-- il cartone cala dall'alto con la stella disegnata sopra
		local board = S.part({ size = Vector3.new(7, 6, 0.2), cf = S.face(B + UP * 8, d), color = CARD, mat = "Cardboard", life = 2.2 })
		local cut = star(B - d * 0.15, UP, side, 2.2, Color3.fromRGB(60, 40, 30), 2.2)
		local base = {}
		for i = 1, #cut do
			base[i] = cut[i].CFrame
			cut[i].CFrame = base[i] + UP * 8
		end
		S.anim(0.3, function(a)
			local off = UP * (8 * (1 - S.ease.out(a)))
			if board.Parent then
				board.CFrame = S.face(B + off, d)
			end
			for i = 1, #cut do
				if cut[i].Parent then
					cut[i].CFrame = base[i] + off
				end
			end
		end)
		S.warn(P, 4.5, 1.2, c)
		S.say(u.model, "MASCHERINA!", c, 0.7)
		for n = 1, 3 do
			G.after(0.3 + (n - 1) * 0.3, function()
				if u.alive and board.Parent then
					S.say(B + UP * 4 + side * ((n - 2) * 2), "PSST!", c, 0.35)
					S.show("smoke", B - d * 1.2, { c = c, n = 3 })
				end
			end, "aerografo")
		end
		local paint
		S.seq({
			-- il cartone si alza: la stella e' per terra
			{ 1.2, function()
				S.anim(0.3, function(a)
					if board.Parent then
						board.CFrame = S.face(B + UP * (6 * a), d)
					end
				end, function()
					S.fade(board, 0.2)
				end)
				for i = 1, #cut do
					S.fade(cut[i], 0.2)
				end
				if not u.alive then
					return
				end
				paint = star(P + UP * 0.15, d, side, 4, c, 1.3)
				S.show("label", P + UP * 5, { tx = "FRESCO!", c = c, size = 1 })
				S.hit(u, P, 4.5, 6 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = w })
				S.warn(P, 4.5, 0.7, c)
			end },
			-- la vernice si secca e scoppia
			{ 1.9, function()
				if paint then
					for i = 1, #paint do
						S.remove(paint[i])
					end
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLAT!", c = c, size = 1.3 })
				S.show("props", P + UP, { c = c, n = 10, mode = "ball", size = 0.5 })
				S.fx("pop", { c = c, pos = P + UP, r = 4 })
				S.hit(u, P, 4.5, 4 * k, { knock = 14, up = 12, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.stencilBusy or 0) then
				return
			end
			w.stencilBusy = G.now() + 2.2
			stencil(ps, item, w)
		end,
	}
end
