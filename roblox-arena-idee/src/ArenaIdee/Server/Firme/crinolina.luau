-- CRINOLINA (stella L, shield): la cupola della gonna enorme che ti protegge resta. In piu' da sotto la
-- gonna escono rotolando i suoi tre CERCHI ("ROTOLATE, CERCHIETTI!"): corrono per terra come ruote fino al
-- nemico, saltano e gli cadono attorno uno sopra l'altro come al lancio degli anelli: "UNO!", "DUE!",
-- "CENTRO!". Poi i tre cerchi girano a tutta velocita' e si allargano come una gonna in piroetta: "VOILA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 190, 210)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local NS = 8
	local WORDS = { "UNO!", "DUE!", "CENTRO!" }

	local function placeRing(q, side)
		local e1, e2 = q.e1, (q.vUp:Lerp(side, q.tilt)).Unit
		local nrm = e1:Cross(e2)
		local L = 2 * math.pi * q.r / NS + 0.2
		for j = 1, NS do
			local a = q.spin + (j - 0.5) * 2 * math.pi / NS
			local rad = e1 * math.cos(a) + e2 * math.sin(a)
			local tan = e2 * math.cos(a) - e1 * math.sin(a)
			local p = q.C + rad * q.r
			q.segs[j].Size = Vector3.new(0.5, 0.5, L)
			q.segs[j].CFrame = CFrame.lookAt(p, p + tan, nrm)
		end
	end

	local function hoops(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		O = O + d * 2
		local rings = {}
		local parts = {}
		for i = 1, 3 do
			local q = { e1 = d, vUp = UP, tilt = 0, spin = 0, r = (2.9 - 0.2 * i) * sz, C = O - UP * 4, segs = {} }
			for j = 1, NS do
				q.segs[j] = S.part({ size = Vector3.new(0.5, 0.5, 1), color = (i == 2) and c2 or c1, mat = "Metal", life = 3.6 })
				parts[#parts + 1] = q.segs[j]
			end
			rings[i] = q
		end
		S.loop(function()
			if not parts[1].Parent then
				return false
			end
			for i = 1, 3 do
				placeRing(rings[i], side)
			end
			return true
		end, 3.6)
		S.say(u.root, "ROTOLATE, CERCHIETTI!", c1, 1)
		S.warn(P, 3.5 * sz, 1.2, c)
		local dist = (P - O).Magnitude
		for i = 1, 3 do
			local q = rings[i]
			G.after((i - 1) * 0.45, function()
				if not u.alive then
					return
				end
				S.anim(0.75, function(a)
					q.C = O:Lerp(P, a) + UP * q.r
					q.spin = -a * dist / q.r
				end, function()
					local from = q.C
					local to = P + UP * (0.6 + 0.8 * (i - 1))
					S.anim(0.3, function(a)
						q.C = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
						q.tilt = a
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * (7 + i), { tx = WORDS[i], c = (i == 2) and c2 or c1, size = 0.9 + 0.2 * i })
						local opts = { knock = 0, slow = 1, fx = item.fx, bag = bag }
						if i == 3 then
							opts.stun = 1
							S.show("confetti", P + UP * 4, { c = c1, c2 = c2, n = 14 })
						end
						S.hit(u, P, q.r + 0.5, 4 * k, opts)
					end)
				end)
			end, "crinolina cerchio")
		end
		S.seq({
			{ 1.05, function()
				S.warn(P, 3.5 * sz, 1.0, c)
			end },
			{ 2.05, function()
				S.warn(P, 6 * sz, 0.7, c)
				S.say(P + UP * 10, "PIROETTA...", c2, 0.6)
			end },
			{ 2.1, function()
				for i = 1, 3 do
					local q = rings[i]
					local C0, r0 = q.C, q.r
					S.anim(0.65, function(a)
						q.spin = a * a * math.pi * 6 * (i % 2 == 0 and -1 or 1)
						if a > 0.8 then
							local b = (a - 0.8) / 0.2
							q.r = r0 + (6 * sz - r0) * b
							q.C = C0 + UP * b * 1.5
						end
					end)
				end
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "VOILA'!", c = c1, size = 1.4 })
				S.show("ring", P, { c = c1, r = 6 * sz })
				S.hit(u, P, 6 * sz, 6 * k, { knock = 25, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for i = 1, #parts do
					if parts[i].Parent then
						S.fade(parts[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hoops(ps, item)
		end,
	}
end
