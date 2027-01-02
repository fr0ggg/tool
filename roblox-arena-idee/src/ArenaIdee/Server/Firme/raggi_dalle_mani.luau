-- RAGGI DALLE MANI (stella Q, beam): il raggione largo che respinge resta. Al primo colpo e poi ogni terzo
-- le tue mani diventano due pennelli di luce e fanno il gioco della CASETTA SENZA STACCARE LA PENNA, per
-- terra attorno al nemico (il cerchio e' l'avviso): base, diagonale, tetto... otto tratti di fila, e le due
-- diagonali gli passano proprio sopra, "ZIP!". Finito il disegno, "LA CASETTA!": tutte le righe si
-- accendono insieme e la casetta di luce salta in aria in coriandoli, sbalzandolo via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 200)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local GOLD = Color3.fromRGB(255, 220, 70)
	-- vertici in coordinate (lato, avanti): quadrato centrato sul nemico, tetto in fondo
	local V = { BL = { -1, -1 }, BR = { 1, -1 }, TL = { -1, 1 }, TR = { 1, 1 }, R = { 0, 2 } }
	local ORDER = { "BL", "BR", "TL", "TR", "BL", "TL", "R", "TR", "BR" }

	local function house(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.doodleBusy = G.now() + 2.8
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or CYAN
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local SC = 3
		local function at(name)
			local v = V[name]
			return P + side * (v[1] * SC) + d * (v[2] * SC) + UP * 0.2
		end
		local segs = {}
		local pen = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GOLD, neon = true, life = 2.6 })
		pen.CFrame = CFrame.new(at("BL"))
		local function lay(p, a, b)
			local m = (a + b) / 2
			p.Size = Vector3.new(0.45, 0.2, math.max(0.2, (b - a).Magnitude + 0.3))
			p.CFrame = CFrame.lookAt(m, b + Vector3.new(0.001, 0, 0.001))
		end
		S.say(u.model, "SENZA STACCARE LA PENNA!", c2, 0.9)
		S.warn(P, 3.6, 1.3, c)
		local hand = function(i)
			return (u.root.CFrame * CFrame.new((i % 2 == 0) and -1.2 or 1.2, 0.6, -1.2)).Position
		end
		for i = 1, #ORDER - 1 do
			G.after(0.5 + (i - 1) * 0.14, function()
				if not (u.alive and pen.Parent) then
					return
				end
				local a, b = at(ORDER[i]), at(ORDER[i + 1])
				local sg = S.part({ size = Vector3.new(0.45, 0.2, 0.3), color = (i % 2 == 0) and c1 or c2, neon = true, life = 2.6 - 0.14 * i })
				segs[i] = sg
				local seen = {}
				local diag = (math.abs(V[ORDER[i]][1] - V[ORDER[i + 1]][1]) == 2) and (math.abs(V[ORDER[i]][2] - V[ORDER[i + 1]][2]) == 2)
				local prev = a
				S.anim(0.12, function(t)
					local p = a:Lerp(b, t)
					lay(sg, a, p)
					pen.CFrame = CFrame.new(p + UP * 0.4)
					if diag then
						S.sweep(u, prev, p, 1.2, 4 * k, { knock = 3, fx = item.fx, bag = w }, seen)
					end
					prev = p
				end)
				S.fx("line", { c = (i % 2 == 0) and c1 or c2, from = hand(i), to = a, w = 0.25 })
				if diag then
					S.show("label", P + UP * 4, { tx = "ZIP!", c = c1, size = 0.8 })
				end
			end, "raggi casetta")
		end
		S.seq({
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "LA CASETTA!", c = GOLD, size = 1.2 })
				S.warn(P, 4.2, 0.6, c)
				S.remove(pen)
				for i = 1, #segs do
					if segs[i] and segs[i].Parent then
						segs[i].Color = GOLD
					end
				end
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("confetti", P + UP * 2, { c = c1, c2 = c2, n = 18 })
				S.show("flash", P + UP * 2, { c = GOLD, r = 5 })
				S.hit(u, P, 4.2, 7 * k, { knock = 22, up = 10, stun = 0.3, fx = item.fx, bag = w })
				for i = 1, #segs do
					local sg = segs[i]
					if sg and sg.Parent then
						S.fly(sg, sg.Position, sg.Position + UP * 6, 0.3, 0)
						S.fade(sg, 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.doodleBusy or 0) then
				return
			end
			house(ps, item, w)
		end,
	}
end
