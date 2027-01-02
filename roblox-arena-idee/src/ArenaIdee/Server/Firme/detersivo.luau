-- DETERSIVO (stella J, shoot): le bolle che fanno scivolare restano. Al primo colpo e poi ogni quinto, sotto
-- il nemico si allarga una MACCHIA D'UNTO marrone che gli incolla i piedi ("BLEAH, UNTO!"). Sopra di lui si
-- capovolge un flacone di detersivo gigante e si spreme piano: "UNA GOCCIA...". La goccia verde cade al
-- centro, "PLIC!", e l'unto scappa via da tutte le parti in un'onda di bolle: "SGRASSATO!", e lui vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREASE = Color3.fromRGB(150, 100, 40)
	local SOAP = Color3.fromRGB(140, 230, 110)
	local WHITE = Color3.fromRGB(245, 250, 255)

	local function degrease(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local R = 6 * sz
		local cS = G.fxColor(item.fx, item.colors[1] or SOAP)
		local P = S.ground(G.pos(e))
		-- la macchia d'unto: sei chiazze che poi scappano
		local blobs = {}
		for i = 1, 6 do
			blobs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = GREASE, transp = 0.2, life = 3.2 })
		end
		local st = { s = 0, out = 0 }
		S.loop(function(dt, t)
			if not blobs[1].Parent then
				return false
			end
			for i = 1, 6 do
				local a = i * math.pi / 3 + 0.4
				local dist = 1.2 + st.out * (R + 1)
				local dd = (1 + st.s * 2.6) * (1 - st.out * 0.6)
				blobs[i].Size = Vector3.new(0.1, dd, dd)
				blobs[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * dist * math.min(1, st.s + st.out) + UP * (0.06 + i * 0.01)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return t < 3.2
		end, 3.2)
		S.anim(0.6, function(a)
			st.s = S.ease.out(a)
		end)
		S.warn(P, 3.5, 0.6, GREASE)
		-- il flacone capovolto con la goccia che si gonfia
		local T = P + UP * 10
		local bottle = S.prop("bottle", "bottle", { cS, item.colors[2] or WHITE }, 3.5 * sz)
		S.remove(bottle, 2.6)
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = cS, transp = 0.15, mat = "Glass", life = 2.4 })
		local bs = { sq = 0, drop = 0.3 }
		S.loop(function(dt, t)
			if not bottle.Parent then
				return false
			end
			S.place(bottle, CFrame.new(T + UP * (1.8 * sz)) * CFrame.Angles(math.pi, 0, 0))
			if drop.Parent and not bs.fall then
				drop.Size = Vector3.new(bs.drop, bs.drop * 1.2, bs.drop)
				drop.CFrame = CFrame.new(T - UP * bs.drop * 0.5)
			end
			return t < 2.6
		end, 2.6)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 5, "BLEAH, UNTO!", GREASE, 0.7)
				local _, list = S.hit(u, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.4, 1, u)
				end
			end },
			{ 0.7, function()
				S.say(T + UP * 5, "UNA GOCCIA...", cS, 0.9)
				S.anim(0.8, function(a)
					bs.drop = 0.3 + a * 1.5
				end)
				S.warn(P, R, 1.5, cS)
			end },
			{ 1.6, function()
				bs.fall = true
				if drop.Parent then
					S.fly(drop, T, P + UP * 0.5, 0.3, 0)
				end
			end },
			{ 1.9, function()
				S.remove(drop)
				S.show("label", P + UP * 4, { tx = "PLIC!", c = cS, size = 0.9 })
				S.fx("pop", { c = cS, pos = P + UP * 0.5, r = 2 })
				if u.alive then
					S.hit(u, P, 2.5, 4 * k, { knock = 0, fx = item.fx, bag = w })
				end
			end },
			{ 2.2, function()
				S.anim(0.4, function(a)
					st.out = S.ease.out(a)
				end)
				S.show("label", P + UP * 7, { tx = "SGRASSATO!", c = cS, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "ball", c = WHITE, c2 = cS, n = 14, size = 0.7 })
				S.show("ring", P + UP * 0.4, { c = cS, r = R, dur = 0.5 })
				S.show("sparkle", P + UP * 3, { c = WHITE, n = 10 })
				if u.alive then
					S.hit(u, P, R, 7 * k, { knock = 42, up = 10, fx = item.fx, bag = w })
				end
			end },
			{ 2.7, function()
				for i = 1, 6 do
					S.fade(blobs[i], 0.4)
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
			degrease(ps, item, w)
		end,
	}
end
