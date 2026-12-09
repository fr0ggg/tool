-- FARMACIA (stella J, buff): una corsa in farmacia e torni come nuovo, come sempre. In piu' l'INSEGNA
-- VERDE a croce si stacca dal negozio, "APERTO!", e vola sopra il nemico: si mette in piano e lampeggia
-- sempre piu' in fretta (il cerchio a terra avvisa). "DI TURNO!": cala giu' come un timbro gigante, poi i
-- quattro bracci della croce sparano lungo il pavimento quattro strisce di luce verde: "SALUTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(40, 210, 90)
	local WHITE = Color3.fromRGB(245, 255, 245)

	local function sign(ps, item)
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
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, cG)
		local L = 4.2
		local bars = {
			S.part({ size = Vector3.new(L, 0.5, 1.4), color = cG, neon = true, life = 3.4 }),
			S.part({ size = Vector3.new(1.4, 0.5, L), color = cG, neon = true, life = 3.4 }),
			S.part({ size = Vector3.new(L + 0.6, 0.3, L + 0.6), color = WHITE, transp = 0.4, life = 3.4 }),
		}
		local function put(cf)
			bars[1].CFrame = cf
			bars[2].CFrame = cf
			bars[3].CFrame = cf * CFrame.new(0, 0.3, 0)
		end
		local A = G.pos(u) + UP * 6
		-- in piedi sopra di te, poi vola sul nemico e si mette in piano
		put(CFrame.new(A) * CFrame.Angles(math.pi / 2, 0, 0))
		S.say(bars[1], "APERTO!", WHITE, 0.7)
		local P = S.ground(G.pos(e))
		local H = P + UP * 8
		S.warn(P, 4, 1.4, c)
		S.anim(0.55, function(a)
			local p = A:Lerp(H, S.ease.out(a))
			put(CFrame.new(p) * CFrame.Angles(math.pi / 2 * (1 - a), a * math.pi, 0))
		end)
		-- lampeggia sempre piu' in fretta
		S.anim(0.85, function(a)
			local on = math.sin(a * a * 60) > 0
			bars[1].Transparency = on and 0 or 0.7
			bars[2].Transparency = on and 0 or 0.7
		end)
		S.seq({
			{ 1.15, function()
				S.anim(0.25, function(a)
					put(CFrame.new(H:Lerp(P + UP * 0.4, a * a)))
				end)
			end },
			{ 1.4, function()
				for i = 1, 2 do
					bars[i].Transparency = 0
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "DI TURNO!", c = c, size = 1.3 })
				S.shake(P, 0.8)
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 3.8, 8 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
				-- le quattro corsie dei bracci (avviso)
				for i = 0, 3 do
					local d = CFrame.Angles(0, i * math.pi / 2, 0):VectorToWorldSpace(Vector3.new(1, 0, 0))
					S.part({ size = Vector3.new(1.2, 0.05, 12), cf = S.face(P + d * 8 + UP * 0.08, d), color = c, neon = true, transp = 0.65, life = 0.7 })
				end
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				local seen = {}
				for i = 0, 3 do
					local d = CFrame.Angles(0, i * math.pi / 2, 0):VectorToWorldSpace(Vector3.new(1, 0, 0))
					local beam = S.part({ size = Vector3.new(1.4, 1, 1), color = c, neon = true, transp = 0.2, life = 0.8 })
					local last = P + d * 2 + UP * 1
					S.anim(0.3, function(a)
						local tip = P + d * (2 + 12 * a) + UP * 1
						if beam.Parent then
							local l = (tip - (P + d * 2 + UP)).Magnitude + 0.1
							beam.Size = Vector3.new(1.4, 1, l)
							beam.CFrame = S.face(P + d * 2 + UP + d * l / 2, d)
						end
						S.sweep(u, last, tip, 1.3, 6 * k, { knock = 25, fx = item.fx, bag = bag }, seen)
						last = tip
					end, function()
						S.fade(beam, 0.3)
					end)
				end
				S.show("label", P + UP * 7, { tx = "SALUTE!", c = WHITE, size = 1.2 })
				S.show("sparkle", P + UP * 2, { c = c, n = 10 })
				for i = 1, 3 do
					S.fade(bars[i], 0.5)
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
			sign(ps, item)
		end,
	}
end
