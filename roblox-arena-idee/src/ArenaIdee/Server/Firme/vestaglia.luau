-- VESTAGLIA (stella L, buff): la pausa in vestaglia che ti rimette in sesto resta. In piu' le tue due
-- PANTOFOLE GIGANTI col pompon se ne vanno da sole ("CIABATTE, ANDATE!"): saltellano una dopo l'altra fino
-- al nemico, "CIAF... CIAF...", poi saltano in alto insieme e gli piombano addosso: "PANTOFOLATA!". Per
-- finire si mettono di taglio ai suoi fianchi e lo applaudono forte da tutte e due le parti: "CIAF CIAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WINE = Color3.fromRGB(130, 30, 50)
	local GOLD = Color3.fromRGB(235, 190, 70)
	local CREAM = Color3.fromRGB(245, 235, 215)

	local function slippers(ps, item)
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
		local c1 = item.colors[1] or WINE
		local c2 = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		O = O + d * 2
		local parts = {}
		local sl = {}
		for i = 1, 2 do
			local s = i * 2 - 3
			local function mk(shape, size, color)
				local p = S.part({ shape = shape, size = size * sz, color = color, mat = "Fabric", life = 3.4 })
				parts[#parts + 1] = p
				return p
			end
			sl[i] = {
				s = s, at = O, lift = 0, off = 1.4, roll = 0,
				sole = mk(nil, Vector3.new(2, 0.6, 4.4), CREAM),
				top = mk("Ball", Vector3.new(2.2, 1.5, 2.8), c1),
				pom = mk("Ball", Vector3.new(1.2, 1.2, 1.2), c2),
			}
		end
		S.loop(function()
			if not sl[1].sole.Parent then
				return false
			end
			for i = 1, 2 do
				local q = sl[i]
				local p = q.at + side * q.s * q.off * sz + UP * (0.3 + q.lift)
				local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(0, 0, -q.s * q.roll)
				q.sole.CFrame = cf
				q.top.CFrame = cf * CFrame.new(0, 0.6 * sz, -0.8 * sz)
				q.pom.CFrame = cf * CFrame.new(0, 1.2 * sz, -1.7 * sz)
			end
			return true
		end, 3.4)
		S.say(u.root, "CIABATTE, ANDATE!", c2, 1)
		S.warn(P, 3.5 * sz, 1.75, c)
		local function hop(q, frac)
			local from = q.at
			local to = O:Lerp(P, frac)
			S.anim(0.3, function(a)
				q.at = from:Lerp(to, a)
				q.lift = 2.5 * 4 * a * (1 - a)
			end, function()
				S.show("label", to + UP * 3, { tx = "CIAF", c = c1, size = 0.6 })
			end)
		end
		S.seq({
			{ 0.0, function() hop(sl[1], 0.5) end },
			{ 0.32, function() hop(sl[2], 0.5) end },
			{ 0.64, function() hop(sl[1], 1) end },
			{ 0.96, function() hop(sl[2], 1) end },
			{ 1.3, function()
				for i = 1, 2 do
					local q = sl[i]
					S.anim(0.3, function(a)
						q.lift = 6 * S.ease.out(a)
						q.off = 1.4 - 1 * a
					end)
				end
			end },
			{ 1.6, function()
				for i = 1, 2 do
					local q = sl[i]
					S.anim(0.12, function(a)
						q.lift = 6 * (1 - a)
					end)
				end
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PANTOFOLATA!", c = c2, size = 1.2 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 3.5 * sz, 7 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
				S.warn(P, 4.5 * sz, 0.8, c)
				for i = 1, 2 do
					local q = sl[i]
					S.anim(0.4, function(a)
						q.off = 0.4 + 3.6 * S.ease.out(a)
						q.lift = 2.5 * a
						q.roll = math.pi / 2 * a
					end)
				end
			end },
			{ 2.43, function()
				for i = 1, 2 do
					local q = sl[i]
					S.anim(0.12, function(a)
						q.off = 4 - 3.2 * a
					end)
				end
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "CIAF CIAF!", c = c1, size = 1.3 })
				S.show("sparkle", P + UP * 3, { c = c2, n = 10 })
				S.hit(u, P, 4.5 * sz, 5 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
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
			slippers(ps, item)
		end,
	}
end
