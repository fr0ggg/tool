-- COPIA INCOLLA (stella O, shoot): i colpi copiati che arrivano sempre doppi restano. Al primo tiro e poi
-- ogni sei attorno ai tuoi piedi si disegna un riquadro tratteggiato: "COPIATO!" e il pezzo di pavimento
-- sotto di te si stacca in una copia azzurrina. Poi "INCOLLA!": la copia piomba sul nemico (il riquadro
-- tratteggiato a terra avvisa), poi un'altra, impilata sopra, e infine "INCOLLA SPECIALE!", una copia
-- grande il doppio. La pila trema, "TROPPE COPIE!", e si sbriciola in quadratini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DASH = Color3.fromRGB(40, 120, 255)

	-- riquadro tratteggiato a terra (2 o 1 trattini per lato), sparisce da solo
	local function dashes(P, size, col, life, one)
		local h = size / 2
		for i = 1, 4 do
			local a = (i - 1) * math.pi / 2
			local side = Vector3.new(math.cos(a), 0, math.sin(a))
			local along = Vector3.new(-side.Z, 0, side.X)
			for j = -1, 1, 2 do
				local p = P + side * h + along * ((one and 0 or j) * h / 2) + UP * 0.1
				if not (one and j > 0) then
					S.part({ size = Vector3.new(0.3, 0.15, h * 0.7), color = col, neon = true, cf = CFrame.lookAt(p, p + along), life = life })
				end
			end
		end
	end

	local function paste(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.cpT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[2] or Color3.fromRGB(150, 210, 255)
		local c = G.fxColor(item.fx, DASH)
		local A = S.ground(G.pos(u))
		dashes(A, 5, DASH, 0.8)
		S.say(A + UP * 6, "COPIATO!", cC, 0.6)
		local ghost = S.part({ size = Vector3.new(5, 1, 5), color = cC, mat = "Glass", transp = 0.4, cf = CFrame.new(A + UP * 0.5), life = 0.8 })
		S.fly(ghost, A + UP * 0.5, S.ground(G.pos(e)) + UP * 12, 0.5, 6)
		S.fade(ghost, 0.8)
		-- tre incolla: quando, avviso, lato, danno, testo
		local pastes = { { 1.0, 0.6, 5, 3, "INCOLLA!" }, { 1.55, 0.55, 5, 3, "INCOLLA!" }, { 2.2, 0.6, 8, 6, "INCOLLA SPECIALE!" } }
		local slabs = {}
		for i = 1, #pastes do
			local pp = pastes[i]
			local Q
			S.seq({
				{ pp[1] - pp[2], function()
					if not u.alive then
						return
					end
					Q = S.ground(e.alive and G.pos(e) or (Q or A))
					dashes(Q, pp[3], c, pp[2] + 0.1, true)
					S.warn(Q, pp[3] * 0.6, pp[2], c)
					local slab = S.part({ size = Vector3.new(pp[3], 1, pp[3]), color = cC, mat = "Glass", transp = 0.25, cf = CFrame.new(Q + UP * 14), life = 3 })
					slabs[#slabs + 1] = slab
					S.fly(slab, Q + UP * 14, Q + UP * (0.5 + (i - 1) * 1.05), pp[2], 0)
				end },
				{ pp[1], function()
					if not (u.alive and Q) then
						return
					end
					S.show("label", Q + UP * (5 + i), { tx = pp[5], c = cC, size = 0.8 + 0.2 * i })
					S.fx("thud", { pos = Q, r = pp[3] * 0.6 })
					S.hit(u, Q, pp[3] * 0.6, pp[4] * k, { knock = (i == 3) and 20 or 5, up = (i == 3) and 8 or 0, stun = (i < 3) and 0.3 or nil, fx = item.fx, bag = bag })
				end },
			})
		end
		S.seq({
			{ 2.45, function()
				if slabs[1] and slabs[1].Parent then
					S.say(slabs[1], "TROPPE COPIE!", cC, 0.5)
				end
			end },
			{ 2.75, function()
				for i = 1, #slabs do
					if slabs[i].Parent then
						S.show("props", slabs[i].Position, { mode = "cube", c = cC, n = 5, size = 0.5 })
						S.fade(slabs[i], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() < (w.cpT or 0) then
				return
			end
			paste(ps, item, w)
		end,
	}
end
