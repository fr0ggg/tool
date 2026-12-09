-- ANTIGRAVITA' (stella R, force): la spinta che toglie il peso resta. Al primo colpo e poi ogni tre, sotto
-- il nemico si allarga un cerchio viola (l'avviso): "PESO: ZERO!", e lui se ne vola su leggero. Ma la sua
-- OMBRA resta per terra, apre due occhietti e non ci sta: "EHI! ASPETTAMI!". Si allunga verso l'alto come
-- un elastico nero, lo acchiappa per i piedi e tira, tira ("TIRA... TIRA..."), finche' "STRAPPO!" lo
-- riporta giu' di botto: "TONF!". L'ombra si rimette a posto tutta soddisfatta: "COSI' VA MEGLIO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(160, 80, 255)
	local SHADOW = Color3.fromRGB(25, 20, 35)
	local EYE = Color3.fromRGB(250, 250, 255)

	local function shadow(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.agT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PURPLE
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = d:Cross(UP)
		local L = 3.6
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local blot = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 4, 4), cf = CFrame.new(P + UP * 0.1) * flat, color = SHADOW, transp = 0.15, life = L })
		local band = S.part({ size = Vector3.new(1.4, 0.1, 1.4), color = SHADOW, transp = 0.1, life = L })
		local hand = S.part({ shape = "Ball", size = Vector3.new(2, 1.4, 2), color = SHADOW, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.3, 0.6), color = EYE, life = L })
		end
		-- reach = quanto si allunga l'ombra (0..1), tgt = chi e' volato su
		local st = { reach = 0, tgt = nil, eye = 0 }
		S.loop(function(dt, t)
			if not blot.Parent then
				return false
			end
			for i = 1, 2 do
				local ep = P + UP * (0.18 + st.eye) + side * (i == 1 and -0.6 or 0.6) - d * 0.8
				eyes[i].CFrame = CFrame.new(ep)
			end
			local top = P + UP * 8
			if st.tgt and st.tgt.alive then
				local tp = G.pos(st.tgt)
				top = Vector3.new(P.X, math.max(P.Y + 1, tp.Y - 2.5), P.Z)
			end
			local h = math.max(0.1, (top.Y - P.Y) * st.reach)
			band.Size = Vector3.new(1.4 - 0.5 * st.reach, h, 1.4 - 0.5 * st.reach)
			band.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, t * 3, 0)
			hand.CFrame = CFrame.new(P + UP * h)
			band.Transparency = st.reach > 0.02 and 0.1 or 1
			hand.Transparency = st.reach > 0.02 and 0 or 1
			return u.alive
		end, L)
		S.warn(P, 4, 0.75, c)
		S.say(P + UP * 7, "PESO: ZERO!", cP, 0.7)
		S.seq({
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.show("ring", P + UP * 0.3, { c = cP, r = 4 })
				local _, list = S.hit(u, P, 4, 3 * k, { knock = 0, up = 30, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "lift", 1.5)
					st.tgt = st.tgt or list[i].u
				end
			end },
			{ 1.0, function()
				st.eye = 0.12
				S.say(blot, "EHI! ASPETTAMI!", Color3.fromRGB(200, 190, 230), 0.7)
				S.anim(0.5, function(a)
					st.reach = S.ease.back(a)
				end)
			end },
			{ 1.5, function()
				S.show("label", P + UP * 5, { tx = "TIRA... TIRA...", c = cP, size = 0.9 })
				S.warn(P, 4.2, 0.8, c)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STRAPPO! TONF!", c = cP, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 0.5)
				local tg = st.tgt
				local fp = tg and tg.alive and G.pos(tg)
				if fp and Vector3.new(fp.X - P.X, 0, fp.Z - P.Z).Magnitude < 6 then
					S.hitOne(u, tg, 9 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
					G.knock(tg, Vector3.new(0, -70, 0))
				else
					S.hit(u, P, 4.2, 9 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
				end
				S.anim(0.18, function(a)
					st.reach = 1 - a
				end)
			end },
			{ 2.75, function()
				S.say(blot, "COSI' VA MEGLIO", Color3.fromRGB(200, 190, 230), 0.6)
			end },
			{ 3.2, function()
				S.fade(blot, 0.3)
				for i = 1, 2 do
					S.fade(eyes[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.agT or 0) then
				return
			end
			shadow(ps, item, w)
		end,
	}
end
