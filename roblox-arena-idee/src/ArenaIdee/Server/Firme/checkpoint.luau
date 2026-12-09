-- CHECKPOINT (stella F, costruzione): il cartello che ti cura resta come sempre. In piu' attorno al nemico
-- spuntano da terra, uno alla volta, tre archi da gara a scacchi con il "DIN!": "1/3", "2/3", "3/3".
-- Ogni arco si collega al precedente con un raggio verde e a terra si chiude il triangolo (l'avviso).
-- Al terzo: "GIRO COMPLETO!", i raggi diventano fulmini e chi e' dentro il circuito viene sbalzato via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(25, 25, 25)

	local function gate(pos, face, c, life)
		local parts = {}
		local side = Vector3.new(-face.Z, 0, face.X)
		parts[1] = S.part({ size = Vector3.new(0.5, 5, 0.5), color = WHITE, life = life })
		parts[2] = S.part({ size = Vector3.new(0.5, 5, 0.5), color = WHITE, life = life })
		parts[3] = S.part({ size = Vector3.new(4.5, 1, 0.4), color = c, neon = true, life = life })
		parts[4] = S.part({ size = Vector3.new(1.5, 1.02, 0.42), color = BLACK, life = life })
		local function at(rise)
			local base = pos - UP * 5 * (1 - rise)
			local cf = CFrame.lookAt(base, base + face)
			parts[1].CFrame = cf * CFrame.new(-2, 2.5, 0)
			parts[2].CFrame = cf * CFrame.new(2, 2.5, 0)
			parts[3].CFrame = cf * CFrame.new(0, 5.2, 0)
			parts[4].CFrame = cf * CFrame.new(0, 5.2, 0)
		end
		at(0)
		S.anim(0.25, function(a)
			if parts[1].Parent then
				at(S.ease.back(a))
			end
		end)
		return parts, at, side
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(60, 220, 90))
			local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
			local center
			local tops = {}
			local gates = {}
			S.seq({
				{ 0.3, function()
					local e = S.enemy(u, 50)
					if not (e and S.alive(rec)) then
						return
					end
					center = S.ground(G.pos(e))
					local d0 = G.flatDir(G.pos(u), center)
					for i = 1, 3 do
						G.after((i - 1) * 0.35, function()
							if not S.alive(rec) then
								return
							end
							local ang = (i - 1) * math.pi * 2 / 3 + math.pi
							local ca, sa = math.cos(ang), math.sin(ang)
							local off = Vector3.new(d0.X * ca - d0.Z * sa, 0, d0.X * sa + d0.Z * ca) * R
							local pos = center + off
							local parts = gate(pos, -off.Unit, c, 3)
							gates[i] = parts
							tops[i] = pos + UP * 5.2
							S.fx("uproot", { pos = pos, r = 2 })
							S.show("label", pos + UP * 7, { tx = i .. "/3", c = c, size = 0.8 })
							S.say(pos + UP * 4, "DIN!", WHITE, 0.4)
							if i > 1 then
								S.fx("line", { from = tops[i - 1], to = tops[i], c = c, w = 0.25 })
							end
							if i == 3 then
								S.fx("line", { from = tops[3], to = tops[1], c = c, w = 0.25 })
								S.warn(center, R, 0.8, c)
								S.show("ring", center + UP * 0.3, { c = c, r = R })
							end
						end, "checkpoint arco")
					end
				end },
				{ 1.9, function()
					if not (center and S.alive(rec) and u.alive and tops[3]) then
						return
					end
					for i = 1, 3 do
						local j = (i % 3) + 1
						S.fx("bolt", { from = tops[i], to = tops[j], c = c, big = true })
					end
					S.show("label", center + UP * 6, { tx = "GIRO COMPLETO!", c = c, size = 1.2 })
					S.show("firework", center + UP * 8, { c = c, c2 = WHITE })
					S.fx("nova", { pos = center, r = R, c = c })
					S.hit(u, center, R, 9 * k, { knock = 30, up = 10, stun = 0.5, fx = item.fx, bag = rec })
				end },
				{ 2.8, function()
					for i = 1, 3 do
						if gates[i] then
							for j = 1, #gates[i] do
								S.fade(gates[i][j], 0.4)
							end
						end
					end
				end },
			})
		end,
	}
end
