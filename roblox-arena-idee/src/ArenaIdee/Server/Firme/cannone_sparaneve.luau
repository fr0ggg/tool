-- CANNONE SPARANEVE (stella P, shoot): la raffica di neve finta che rallenta resta. Al primo colpo e poi
-- ogni quinto il cannone fa lo SCULTORE: tre spruzzate di neve ricoprono il nemico a strati, dai piedi
-- alle spalle, "FSSS! FSSS! FSSS!", finche' resta li' come una statua di neve, con tanto di targhetta
-- "STATUA N.1". Poi "INAUGURAZIONE!": una palla di neve gigante parte ad arco (il cerchio avvisa) e la
-- statua si sbriciola in mille fiocchi, "OPERA FINITA!", con lui dentro lanciato via e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local SIDE = CFrame.Angles(0, 0, math.pi / 2)

	local function statue(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.statT = G.now() + 3.9
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[2] or Color3.fromRGB(255, 210, 60)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.5
		local layers = {}
		local H = { 1.8, 1.8, 1.4 }
		local D = { 4.4, 3.8, 3.2 }
		S.say(G.pos(u) + UP * 5, "SCULTORE DI NEVE!", cY, 0.7)
		S.warn(P, 3, 1.4, c)
		for i = 1, 3 do
			G.after(0.55 + (i - 1) * 0.35, function()
				if not u.alive then
					return
				end
				local from = G.pos(u) + UP * 2 + d * 1.5
				S.fx("line", { c = SNOW, from = from, to = P + UP * (i * 1.6), w = 0.6 })
				local y = 0
				for j = 1, i - 1 do
					y = y + H[j]
				end
				local p = S.part({ shape = "Cylinder", size = Vector3.new(0.1, D[i], D[i]), color = SNOW, mat = "Snow", life = L,
					cf = CFrame.new(P + UP * y) * SIDE })
				layers[i] = p
				S.anim(0.25, function(a)
					if p.Parent then
						p.Size = Vector3.new(H[i] * a, D[i], D[i])
						p.CFrame = CFrame.new(P + UP * (y + H[i] * a / 2)) * SIDE
					end
				end)
				S.show("label", P + UP * (2 + i * 1.6), { tx = "FSSS!", c = SNOW, size = 0.6 + i * 0.1 })
				S.hit(u, P, 3, 2 * k, { knock = 0, slow = 1, stun = (i == 3) and 1.4 or 0.5, fx = item.fx, bag = bag })
			end, "sparaneve strato")
		end
		S.seq({
			{ 1.45, function()
				-- la targhetta su un paletto davanti alla statua
				local F = S.face(S.ground(P - d * 3.2), -d)
				local stick = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = WOOD, mat = "Wood", life = 2.3, cf = F * CFrame.new(0, 0.8, 0) })
				local plate = S.part({ size = Vector3.new(2.2, 1, 0.2), color = cY, mat = "Metal", life = 2.3, cf = F * CFrame.new(0, 1.9, 0) })
				S.say(plate, "STATUA N.1", WOOD, 1.2)
				S.remove(stick, 2.2)
				S.remove(plate, 2.2)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.say(G.pos(u) + UP * 5, "INAUGURAZIONE!", cY, 0.7)
				S.warn(P, 4.5, 0.8, c)
				local ball = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = SNOW, mat = "Snow", life = 1.2 })
				S.fly(ball, G.pos(u) + UP * 2.5 + d * 1.5, P + UP * 2.5, 0.8, 8, function()
					S.remove(ball)
				end)
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "OPERA FINITA!", c = c, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = SNOW, n = 12, size = 0.5 })
				S.show("smoke", P + UP, { c = SNOW, n = 8 })
				S.fx("poof", { c = SNOW, pos = P + UP * 2, r = 5 })
				S.hit(u, P, 4.5, 8 * k, { knock = 26, up = 10, slow = 2, fx = item.fx, bag = bag })
				for i = 1, 3 do
					if layers[i] and layers[i].Parent then
						S.fade(layers[i], 0.2)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.statT or 0) then
				return
			end
			G.after(0.1, function()
				statue(ps, item, w)
			end, "cannone_sparaneve")
		end,
	}
end
