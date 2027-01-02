-- FIGURINE (stella L, shoot): le figurine adesive volano in faccia come sempre. Al primo tiro e poi ogni
-- quattro accanto al nemico si apre un ALBUM gigante: "CE L'HO, CE L'HO... MANCA!". Per terra attorno a lui
-- si accende la cornice vuota della figurina mancante: dall'album se ne stacca una enorme, fa una capriola
-- e gli si incolla sopra, "SCIAF! ATTACCATA!" (resta appiccicato). Poi un angolo si solleva: "STRAPPO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local RED = Color3.fromRGB(220, 50, 50)
	local BLUE = Color3.fromRGB(60, 110, 220)
	local L = 3.4

	local function sticker(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- l'album in piedi accanto al nemico: dorso e due copertine che si aprono
		local A = S.ground(P + side * 6) + UP * 3
		local spine = S.part({ size = Vector3.new(0.5, 4.4, 0.5), color = BLUE, cf = CFrame.new(A), life = L })
		local covers = {}
		for i = 1, 2 do
			covers[i] = S.part({ size = Vector3.new(0.25, 4.2, 3.2), color = BLUE, life = L })
		end
		local frame = {}
		local FW, FL = 5.5, 4
		local bars = { { Vector3.new(FW, 0.15, 0.3), d * FL * 0.5 }, { Vector3.new(FW, 0.15, 0.3), -d * FL * 0.5 },
			{ Vector3.new(0.3, 0.15, FL), side * FW * 0.5 }, { Vector3.new(0.3, 0.15, FL), -side * FW * 0.5 } }
		local rot0 = CFrame.fromMatrix(Vector3.new(), side, UP)
		for i = 1, 4 do
			frame[i] = S.part({ size = bars[i][1], color = cW, neon = true, transp = 0.2, life = L, cf = CFrame.new(P + bars[i][2] + UP * 0.1) * rot0 })
		end
		local card = S.part({ size = Vector3.new(5, 0.2, 3.6), color = cW, life = L })
		local face = S.part({ size = Vector3.new(4, 0.1, 2.6), color = cR, life = L })
		local st = { open = 0 }
		local function put(cf)
			card.CFrame = cf
			face.CFrame = cf * CFrame.new(0, 0.12, 0)
		end
		put(CFrame.new(A + side * 0.4) * CFrame.fromMatrix(Vector3.new(), UP, side))
		S.loop(function(dt, t)
			if not spine.Parent then
				return false
			end
			local ang = st.open * math.rad(75)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local hinge = CFrame.lookAt(A, A - side) * CFrame.Angles(0, s * ang, 0)
				covers[i].CFrame = hinge * CFrame.new(0, 0, -1.6)
			end
			return t < L
		end, L)
		S.anim(0.4, function(a)
			st.open = S.ease.back(a)
		end)
		S.say(A + UP * 3, "CE L'HO, CE L'HO... MANCA!", cR, 1)
		S.show("label", P + UP * 5, { tx = "MANCA!", c = cW, size = 0.9 })
		S.warn(P, 3.5, 1.25, c)
		local hinge = CFrame.fromMatrix(P - d * (FL * 0.45) + UP * 0.15, side, UP)
		S.seq({
			{ 0.55, function()
				local from = card.Position
				local to = P + UP * 0.15
				S.anim(0.7, function(a)
					local p = from:Lerp(to, a) + UP * (7 * 4 * a * (1 - a))
					put(CFrame.new(p) * rot0 * CFrame.Angles((1 - a) * math.pi * 3, 0, 0))
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIAF! ATTACCATA!", c = cR, size = 1.2 })
				S.show("sparkle", P + UP * 1, { c = cW, n = 10 })
				S.fx("thud", { pos = P, r = 3.5 })
				local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2)
				end
				for i = 1, 4 do
					S.fade(frame[i], 0.3)
				end
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 1.6, function()
				S.say(A + UP * 3, "OPS, E' UN DOPPIONE!", cR, 0.8)
			end },
			{ 1.75, function()
				S.anim(0.3, function(a)
					put(hinge * CFrame.Angles(math.rad(130) * S.ease.out(a), 0, 0) * CFrame.new(0, 0, -FL * 0.45))
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STRAPPO!", c = cW, size = 1.2 })
				S.hit(u, P, 3.5, 4 * k, { knock = 12, up = 20, fx = item.fx, bag = w })
				st.open = 1
				S.anim(0.3, function(a)
					st.open = 1 - a
				end)
			end },
			{ 2.5, function()
				S.fade(card, 0.4)
				S.fade(face, 0.4)
				S.fade(spine, 0.4)
				S.fade(covers[1], 0.4)
				S.fade(covers[2], 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.figT or -10) < 3 then
				return
			end
			w.figT = G.now()
			sticker(ps, item, w)
		end,
	}
end
