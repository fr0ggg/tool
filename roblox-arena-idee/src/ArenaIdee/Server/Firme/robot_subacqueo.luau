-- ROBOT SUBACQUEO (stella N, shoot): i mini siluri che cercano il nemico restano. Al primo colpo e poi
-- ogni quinto, accanto al nemico affiora dal prato il robottino palombaro col casco tondo: "BLUB! AVVISTATO!".
-- Ai piedi del nemico lascia un PALLONE DI SOLLEVAMENTO giallo legato con la corda (il cerchio e'
-- l'avviso) e lo gonfia con la pompa, "POMPA! POMPA!", finche' "SU!": il pallone schizza in alto e si
-- porta su il nemico. Poi "SNIP!", la corda si taglia: lui ricade giu' in un tonfo d'acqua, "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 200, 30)
	local GLASS = Color3.fromRGB(60, 160, 220)
	local ROPE = Color3.fromRGB(200, 180, 130)
	local WATER = Color3.fromRGB(120, 200, 255)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local cY = item.colors[1] or YELLOW
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P - d * 6 + side * 3)
		local L = 3.3
		local helmet = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cY, mat = "Metal", life = L })
		local port = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = GLASS, neon = true, life = L })
		local bag = S.part({ shape = "Ball", size = Vector3.new(1.5, 0.5, 1.5), color = cY, mat = "Fabric", life = L })
		local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, life = L })
		local hose = S.part({ size = Vector3.new(0.25, 0.25, 1), color = Color3.fromRGB(40, 40, 40), life = L })
		local st = { sink = 2.5, inflate = 0, bagY = 0.4, rope = true, pump = 0 }
		S.loop(function(dt, t)
			if not helmet.Parent then
				return false
			end
			local hp = Q + UP * (1.1 - st.sink + math.abs(math.sin(t * 9)) * 0.4 * st.pump)
			local f = CFrame.lookAt(hp, hp + G.flatDir(Q, P))
			helmet.CFrame = f
			port.CFrame = f * CFrame.new(0, 0.1, -1) * CFrame.Angles(0, math.pi / 2, 0)
			local s = 1.5 + 3.5 * st.inflate
			local bp = P + UP * (st.bagY + s * 0.45)
			if bag.Parent then
				bag.Size = Vector3.new(s, math.max(0.5, s * 1.1), s)
				bag.CFrame = CFrame.new(bp + Vector3.new(math.sin(t * 3) * 0.2 * st.inflate, 0, 0))
			end
			local foot = P + UP * 0.3
			local bot = bp - UP * (s * 0.5)
			if st.rope and rope.Parent then
				rope.Size = Vector3.new(0.15, 0.15, math.max(0.2, (bot - foot).Magnitude))
				rope.CFrame = CFrame.lookAt((bot + foot) / 2, bot + Vector3.new(0.001, 0, 0))
			elseif rope.Parent then
				rope.Transparency = 1
			end
			local a, b = hp, bot
			hose.Size = Vector3.new(0.25, 0.25, math.max(0.2, (b - a).Magnitude))
			hose.CFrame = CFrame.lookAt((a + b) / 2, b)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.sink = 2.5 * (1 - S.ease.out(a))
		end)
		S.fx("geyser", { c = c, pos = Q, r = 1.5 })
		S.say(helmet, "BLUB! AVVISTATO!", cY, 0.7)
		S.warn(P, 4, 1.25, c)
		S.seq({
			{ 0.35, function()
				st.pump = 1
				S.say(helmet, "POMPA! POMPA!", cY, 0.8)
				S.anim(0.85, function(a)
					st.inflate = a
				end)
			end },
			{ 0.8, function()
				S.show("glyphs", P + UP * 3, { tx = "o", c = WATER, n = 6, mode = "rise" })
			end },
			{ 1.25, function()
				st.pump = 0
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SU!", c = cY, size = 1.2 })
				S.anim(0.3, function(a)
					st.bagY = 0.4 + 7 * S.ease.out(a)
				end)
				S.hit(u, P, 4, 5 * k, { knock = 3, up = 32, fx = item.fx, bag = w })
			end },
			{ 1.75, function()
				st.rope = false
				S.show("label", P + UP * 10, { tx = "SNIP!", c = ROPE, size = 0.9 })
				S.anim(0.8, function(a)
					st.bagY = 7.4 + 14 * a
				end)
				S.fade(bag, 0.8)
				S.warn(P, 4.5, 0.65, c)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = WATER, size = 1.3 })
				S.show("ring", P + UP * 0.5, { c = WATER, r = 5 })
				S.fx("geyser", { c = c, pos = P, r = 3 })
				S.hit(u, P, 4.5, 6 * k, { knock = 14, fx = item.fx, bag = w })
			end },
			{ 2.75, function()
				S.say(helmet, "BLUB BLUB...", cY, 0.5)
				S.anim(0.4, function(a)
					st.sink = 2.5 * a
				end)
				S.fade(helmet, 0.45)
				S.fade(port, 0.45)
				S.fade(hose, 0.45)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.bagT or -10) < 3.5 then
				return
			end
			w.bagT = G.now()
			play(ps, item, w)
		end,
	}
end
