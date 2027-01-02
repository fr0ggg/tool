-- SELLA DA CAMMELLO (stella T, mount): il cammello che corre e sputa acqua sui nemici resta. Ogni tanto si
-- ferma e dalla sella spuntano un albero e una vela triangolare: "NAVE DEL DESERTO!". La vela si gonfia e dalla
-- sabbia partono tre DUNE che corrono come onde lunghe fino al nemico (il cerchio e' l'avviso) e lo fanno
-- ballare su e giu': "SU... GIU'... SU!". Poi il cammello chiama "GETTARE L'ANCORA!": un'ancora vola ad arco e
-- si pianta accanto a lui (secondo cerchio), "TUNK!", e la sabbia lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 190, 120)
	local RED = Color3.fromRGB(190, 40, 40)
	local CLOTH = Color3.fromRGB(250, 245, 230)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local IRON = Color3.fromRGB(70, 75, 85)

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			p.CFrame = CFrame.new(a)
			return
		end
		p.Size = Vector3.new(w, w, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b, Vector3.new(1, 0, 0))
	end

	local function sail(me, t, rec)
		local model = me.model
		if not (model and model.Parent and me.root and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or SAND
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		S.hold(me, 3.2)
		local O = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local h = S.height(model)
		local L = 3.3
		local mast = S.part({ size = Vector3.new(0.3, 1, 0.3), color = WOOD, mat = "Wood", life = L })
		local cloth = S.part({ shape = "Wedge", size = Vector3.new(0.15, 1, 1), color = CLOTH, mat = "Fabric", life = L })
		local stripe = S.part({ shape = "Wedge", size = Vector3.new(0.17, 0.5, 0.5), color = cR, mat = "Fabric", life = L })
		local dunes = {}
		for i = 1, 3 do
			dunes[i] = S.part({ shape = "Ball", size = Vector3.new(6, 2.6, 3), color = cS, mat = "Sand", transp = 1, life = L })
		end
		local anchor = {
			S.part({ size = Vector3.new(0.4, 2.6, 0.4), color = IRON, mat = "Metal", transp = 1, life = L }),
			S.part({ size = Vector3.new(2, 0.35, 0.35), color = IRON, mat = "Metal", transp = 1, life = L }),
			S.part({ size = Vector3.new(2.6, 0.4, 0.4), color = IRON, mat = "Metal", transp = 1, life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = IRON, mat = "Metal", transp = 1, life = L }),
		}
		local line = S.part({ size = Vector3.new(0.15, 0.15, 1), color = CLOTH, mat = "Fabric", transp = 1, life = L })
		-- m = altezza dell'albero (0..1), puff = vela gonfia, dn = avanzata delle dune, ac = CFrame dell'ancora
		local st = { m = 0, puff = 0, dn = { -1, -1, -1 }, ac = nil, on = true }
		S.loop(function(dt, tt)
			if not (st.on and mast.Parent and model.Parent and me.root) then
				return false
			end
			local base = me.root.Position + UP * (h * 0.35)
			local H = 0.2 + 5 * st.m
			local mf = CFrame.lookAt(base, base + d)
			mast.Size = Vector3.new(0.3, H, 0.3)
			mast.CFrame = mf * CFrame.new(0, H / 2, 0)
			local sw = 0.2 + 3.4 * st.m
			local bulge = 1 + 0.25 * st.puff * (1 + math.sin(tt * 7) * 0.3)
			cloth.Size = Vector3.new(0.15 * bulge, H * 0.85, sw * bulge)
			cloth.CFrame = mf * CFrame.new(0, H * 0.5, sw * bulge / 2 + 0.2) * CFrame.Angles(0, 0, math.sin(tt * 3) * 0.1 * st.puff)
			stripe.Size = Vector3.new(0.17 * bulge, H * 0.4, sw * bulge * 0.45)
			stripe.CFrame = mf * CFrame.new(0, H * 0.25, sw * bulge * 0.22 + 0.25)
			for i = 1, 3 do
				local a = st.dn[i]
				if a >= 0 and a <= 1.2 then
					dunes[i].Transparency = 0
					local q = (O + d * 3):Lerp(P + d * 3, a / 1.0)
					dunes[i].CFrame = CFrame.lookAt(q, q + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, -0.2 + math.sin(a * math.pi) * 0.4, 0)
				else
					dunes[i].Transparency = 1
				end
			end
			if st.ac then
				anchor[1].CFrame = st.ac
				anchor[2].CFrame = st.ac * CFrame.new(0, 1.1, 0)
				anchor[3].CFrame = st.ac * CFrame.new(0, -1.2, 0)
				anchor[4].CFrame = st.ac * CFrame.new(0, 1.7, 0) * CFrame.Angles(0, math.pi / 2, 0)
				for i = 1, 4 do
					anchor[i].Transparency = 0
				end
				line.Transparency = 0
				rod(line, base + UP * 1, st.ac.Position + UP * 1.7, 0.15)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.anim(0.35, function(a)
			st.m = S.ease.back(a)
		end)
		S.say(model, "NAVE DEL DESERTO!", cR, 0.8)
		S.seq({
			{ 0.35, function()
				S.anim(0.3, function(a)
					st.puff = a
				end)
				S.show("smoke", G.pos(me) + d * 2, { c = cS, n = 4 })
				S.warn(P, 3.5, 1.0, c)
			end },
			{ 0.9, function()
				S.warn(P, 3.5, 1.25, c)
			end },
		})
		local words = { "SU...", "GIU'...", "SU!" }
		for i = 1, 3 do
			local t0 = 0.45 + (i - 1) * 0.28
			G.after(t0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(1.0, function(a)
					st.dn[i] = a * 1.2
				end, function()
					st.dn[i] = -1
				end)
			end, "sella duna")
			G.after(t0 + 0.83, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * (4 + i), { tx = words[i], c = cS, size = 0.7 + i * 0.1 })
				S.hit(me, P, 3.5, 2 * k, { knock = 4, up = (i == 2) and 4 or 13, fx = item.fx, bag = rec })
			end, "sella onda")
		end
		local P2
		S.seq({
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				P2 = t.alive and S.ground(G.pos(t)) or P
				S.say(model, "GETTARE L'ANCORA!", cR, 0.7)
				S.warn(P2, 4, 0.75, c)
				local A0 = me.root.Position + UP * h
				local A1 = P2 + side * 1.5 + UP * 1.5
				S.anim(0.6, function(a)
					local q = A0:Lerp(A1, a) + UP * (8 * 4 * a * (1 - a))
					st.ac = CFrame.lookAt(q, q + d) * CFrame.Angles(0, 0, (1 - a) * 6)
				end)
			end },
			{ 2.6, function()
				if not (S.alive(rec) and me.alive and P2) then
					return
				end
				S.show("label", P2 + UP * 6, { tx = "TUNK!", c = IRON, size = 1.3 })
				S.fx("quake", { pos = P2, r = 4 })
				S.show("props", P2 + UP, { mode = "ball", c = cS, n = 8, size = 0.4 })
				S.hit(me, P2, 4, 9 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
			end },
			{ 3.0, function()
				st.on = false
				for _, p in ipairs({ mast, cloth, stripe, line, anchor[1], anchor[2], anchor[3], anchor[4], dunes[1], dunes[2], dunes[3] }) do
					S.fade(p, 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 3.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return sail(me, t, rec)
				end,
			}
		end,
	}
end
