-- KENDAMA (stella I, melee): i colpi normali con la pallina sul filo restano. Al primo colpo e poi ogni
-- terzo spunta da terra, accanto al nemico, una KENDAMA GIGANTE che gioca da sola: la pallina salta dalla
-- coppa grande alla piccola e torna, "TOC! TOC!". Poi vola altissima sopra il nemico (cerchio per terra),
-- cade dritta sulla sua testa e ci rimbalza due volte "TOC! TOC!" lasciandolo con le stelline, poi salta
-- sulla punta e ci si infilza: "CLAC! PERFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(205, 165, 110)
	local RED = Color3.fromRGB(220, 40, 50)
	local STRING = Color3.fromRGB(240, 235, 220)

	local function trick(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local wood = item.colors[1] or WOOD
		local red = item.colors[2] or RED
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 80))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local K = P + side * 5
		local L = 3.8
		local handle = S.part({ size = Vector3.new(1.2, 6, 1.2), color = wood, mat = "Wood", life = L })
		local cross = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 1.3, 1.3), color = wood, mat = "Wood", life = L })
		local big = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 2.6), color = wood, mat = "Wood", life = L })
		local small = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.9, 1.9), color = wood, mat = "Wood", life = L })
		local spike = S.part({ size = Vector3.new(0.5, 2.2, 0.5), color = wood, mat = "Wood", life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = red, life = L })
		local str = S.part({ size = Vector3.new(0.12, 0.12, 1), color = STRING, mat = "Fabric", life = L })
		local st = { rise = -6, ball = nil }
		local bigTop, smallTop, spikeTop
		local function draw()
			local base = K + UP * st.rise
			handle.CFrame = CFrame.new(base + UP * 3)
			cross.CFrame = S.face(base + UP * 6.3, side)
			big.CFrame = CFrame.new(base + UP * 6.3 - d * 2.4) * CFrame.Angles(0, 0, math.pi / 2)
			small.CFrame = CFrame.new(base + UP * 6.3 + d * 2.4) * CFrame.Angles(0, 0, math.pi / 2)
			spike.CFrame = CFrame.new(base + UP * 8)
			bigTop = base + UP * 7.6 - d * 2.4
			smallTop = base + UP * 7.4 + d * 2.4
			spikeTop = base + UP * 9.6
			local bp = st.onSpike and spikeTop or (st.ball or bigTop)
			ball.CFrame = CFrame.new(bp)
			local knot = base + UP * 4
			local len = math.max(0.2, (bp - knot).Magnitude)
			str.Size = Vector3.new(0.12, 0.12, len)
			str.CFrame = CFrame.lookAt((bp + knot) / 2, bp)
		end
		draw()
		S.anim(0.3, function(a)
			st.rise = -6 + 6 * S.ease.back(a)
			draw()
		end)
		S.fx("uproot", { pos = K, r = 2 })
		S.say(u.model, "OPLA'!", red, 0.6)
		local function hop(from, to, t, h, word)
			S.anim(t, function(a)
				st.ball = from:Lerp(to, a) + UP * (h * 4 * a * (1 - a))
				draw()
			end, function()
				if word and u.alive then
					S.show("label", to + UP * 2, { tx = word, c = wood, size = 0.8 })
				end
			end)
		end
		local HIGH = P + UP * 18
		S.seq({
			{ 0.35, function() hop(bigTop, smallTop, 0.35, 3, "TOC!") end },
			{ 0.75, function() hop(smallTop, bigTop, 0.35, 3, "TOC!") end },
			{ 1.1, function()
				if u.alive then
					-- la mira si blocca qui, quando compare il cerchio
					local e2 = S.enemy(u, 45)
					if e2 then
						P = S.ground(G.pos(e2))
						HIGH = P + UP * 18
					end
					S.warn(P, 3.5, 1.25, c)
					hop(bigTop, HIGH, 0.5, 4, nil)
				end
			end },
			{ 1.6, function()
				S.anim(0.45, function(a)
					st.ball = HIGH:Lerp(P + UP * 4.5, a * a)
					draw()
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "TOC!", c = red, size = 1.3 })
					S.fx("pop", { c = red, pos = P + UP * 4, r = 2 })
					local _, list = S.hit(u, P, 3.5, 7 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.show("glyphs", list[i].u, { tx = "★", c = c, n = 5, mode = "orbit", dur = 1.4 })
					end
					-- rimbalza una volta sulla testa e ribatte: TOC! TOC!
					S.anim(0.3, function(a)
						st.ball = P + UP * (4.5 + 3 * math.sin(a * math.pi))
						draw()
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 7.5, { tx = "TOC!", c = red, size = 1 })
						S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
						hop(P + UP * 4.5, spikeTop, 0.5, 6, nil)
					end)
				end)
			end },
			{ 2.9, function()
				if u.alive then
					S.show("label", K + UP * 12, { tx = "CLAC! PERFETTO!", c = c, size = 1.1 })
					S.show("confetti", K + UP * 10, { c = red, c2 = c, n = 10 })
				end
				st.onSpike = true
				S.anim(0.6, function(a)
					st.rise = -7 * a * a
					draw()
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.kendT or -10) < 3.5 then
				return
			end
			w.kendT = G.now()
			trick(ps, item)
		end,
	}
end
