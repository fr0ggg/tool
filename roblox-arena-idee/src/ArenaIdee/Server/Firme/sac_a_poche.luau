-- SAC A POCHE (stella S, shoot): i riccioli di panna troppo carini per combattere restano. Al primo tiro e poi
-- ogni quattro arriva una tasca da pasticcere gigante che scrive per terra, attorno al nemico, un messaggio
-- di panna rosa: "T V B", con lui proprio in mezzo alla V (le lettere sono l'avviso). La panna e' appiccicosa
-- e lo tiene fermo un attimo. Poi "TI VOGLIO BENE!": le tre lettere si gonfiano come bolle a cuore e
-- scoppiano tutte insieme, "POP! POP! POP!", sbalzandolo in aria tutto innamorato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local PINK = Color3.fromRGB(255, 160, 200)
	local STEEL = Color3.fromRGB(190, 195, 205)
	-- tratti delle lettere: { lettera, x1, y1, x2, y2 } (x a destra, y lontano da te)
	local STROKES = {
		{ -1, -1.3, 2, 1.3, 2 }, { -1, 0, 2, 0, -2 },
		{ 0, -1.3, 2, 0, -2 }, { 0, 0, -2, 1.3, 2 },
		{ 1, -1, 2, -1, -2 }, { 1, -1, 2, 1, 1 }, { 1, 1, 1, -1, 0 }, { 1, -1, 0, 1.2, -1 }, { 1, 1.2, -1, -1, -2 },
	}
	local GAP = 4.6
	local DT = 0.11

	local function write(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.tascaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or WHITE
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(S.ground(G.pos(u)), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local right = d:Cross(UP)
		local L = 2.9
		local function at(s, x, y)
			return P + right * (s * GAP + x) + d * y + UP * 0.25
		end
		local body = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = cB, mat = "Fabric", life = L })
		local nozzle = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.6, 0.6), color = STEEL, mat = "Metal", life = L })
		local st = { pen = at(-1, -1.3, 2) }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local p = st.pen + UP * 2.6 + UP * math.sin(t * 12) * 0.1
			body.CFrame = CFrame.new(p + UP * 1.2) * CFrame.Angles(0, t * 2, 0)
			nozzle.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(body, "SQUIIIZ...", cP, 0.6)
		S.warn(P, 3.2, 0.7, c)
		local segs = {}
		for i = 1, #STROKES do
			local sk = STROKES[i]
			G.after(0.1 + (i - 1) * DT, function()
				if not body.Parent then
					return
				end
				local a, b = at(sk[1], sk[2], sk[3]), at(sk[1], sk[4], sk[5])
				local seg = S.part({ size = Vector3.new(0.7, 0.45, 0.1), color = (i % 2 == 0) and cB or cP, mat = "SmoothPlastic", life = L - 0.1 })
				segs[#segs + 1] = seg
				S.anim(DT, function(x)
					local q = a:Lerp(b, x)
					st.pen = q
					if seg.Parent then
						seg.Size = Vector3.new(0.7, 0.45, math.max(0.1, (q - a).Magnitude + 0.5))
						seg.CFrame = CFrame.lookAt((a + q) / 2, q + (b - a).Unit * 0.01)
					end
				end)
			end, "sac a poche tratto")
		end
		S.seq({
			{ 0.8, function()
				if not (u.alive and w.item == item) then
					return
				end
				local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1, 1, u)
				end
				S.show("label", P + UP * 4, { tx = "APPICCICA!", c = cB, size = 0.7 })
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TI VOGLIO BENE!", c = cP, size = 1.2 })
				S.warn(P, 3.6, 0.65, c)
				st.pen = P + right * GAP * 2 + d * 3
				for j = 1, #segs do
					local s = segs[j]
					local s0 = s.Size
					S.anim(0.6, function(x)
						if s.Parent then
							s.Size = Vector3.new(s0.X + 1.2 * x, s0.Y + 1.4 * x, s0.Z)
						end
					end)
				end
			end },
			{ 1.9, function()
				if not (u.alive and w.item == item) then
					return
				end
				for s = -1, 1 do
					local q = at(s, 0, 0)
					S.show("glyphs", q + UP * 2, { tx = "♥", c = cP, n = 6, mode = "burst", r = 2.5 })
					S.fx("pop", { c = cP, pos = q + UP, r = 2.5 })
				end
				S.show("label", P + UP * 5, { tx = "POP! POP! POP!", c = cB, size = 1.1 })
				local _, list = S.hit(u, P, 3.6, 7 * k, { knock = 10, up = 22, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "charm", 1.2, 1, u)
				end
				for j = 1, #segs do
					S.remove(segs[j])
				end
				S.fade(body, 0.4)
				S.fade(nozzle, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tascaT or 0) then
				return
			end
			write(ps, item, w)
		end,
	}
end
