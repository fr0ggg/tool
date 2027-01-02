-- GRU (stella E, arma da mischia): i giri normali della palla restano. Al primo colpo e poi ogni quarto fai il
-- lancio del martello: la palla demolitrice gira attorno a te sulla catena, sempre piu' veloce e sempre piu'
-- larga, mentre a terra si allarga un cerchio giallo (l'avviso). Intanto si segna la corsia di uscita:
-- "VAAA!", la catena si stacca e la palla rotola via lungo la corsia spaccando tutto ("CRASH!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 200, 30)
	local IRON = Color3.fromRGB(70, 70, 78)
	local TURNS = 2

	local function hammer(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or YELLOW)
		local dir = S.dir(u, ps.aim)
		local foe = G.nearestEnemy(u.team, G.pos(u) + dir * 12, 16)
		if foe then
			dir = G.flatDir(G.pos(u), G.pos(foe))
		end
		local angDir = math.atan2(dir.Z, dir.X)
		local R = 8 * math.clamp(item.size or 1, 0.8, 1.5)
		item.ready = math.max(item.ready or 0, G.now() + 2.4)
		S.say(u.model, "GIRA... GIRA...", c, 0.9)
		S.warn(S.ground(G.pos(u)), R + 1, 0.6, c)
		local ball = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = IRON, mat = "Metal", life = 3.5 })
		local chain = S.part({ size = Vector3.new(0.25, 0.25, 1), color = item.colors[3] or Color3.fromRGB(160, 160, 165), mat = "Metal", life = 1.4 })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2, 2), color = c, neon = true, transp = 0.6, life = 1.4 })
		local seen = {}
		local last = nil
		S.anim(1.2, function(a)
			if not (u.alive and u.root and ball.Parent) then
				return
			end
			local center = G.pos(u)
			local r = 3 + (R - 3) * a
			local ang = angDir - TURNS * math.pi * 2 * (1 - a * a)
			local bp = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r) + UP * (1.2 + a)
			ball.CFrame = CFrame.new(bp)
			local hand = center + UP * 1
			chain.Size = Vector3.new(0.25, 0.25, math.max(0.2, (bp - hand).Magnitude))
			chain.CFrame = CFrame.lookAt((bp + hand) / 2, bp)
			local g = S.ground(center)
			ring.Size = Vector3.new(0.15, r * 2 + 2, r * 2 + 2)
			ring.CFrame = CFrame.new(g + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			-- la palla colpisce solo dopo l'avviso
			if a > 0.5 and last then
				S.sweep(u, last, bp, 1.4, 4 * k, { knock = 35, fx = item.fx, bag = w }, seen)
			end
			last = bp
		end)
		-- la corsia di uscita, segnata prima del lancio
		local from, to
		S.seq({
			{ 0.6, function()
				if u.alive then
					from = S.ground(G.pos(u) + dir * R)
					-- la corsia punta sul nemico di adesso (se c'e'), poi resta ferma
					local e = G.nearestEnemy(u.team, from, 30)
					local d2 = e and G.flatDir(from, G.pos(e)) or dir
					to = S.ground(from + d2 * 28)
					S.fx("line", { from = from + UP * 0.2, to = to + UP * 0.2, c = c, w = 2.4 })
				end
			end },
			{ 1.2, function()
				S.remove(chain)
				S.remove(ring)
				if not (u.alive and from and ball.Parent) then
					S.remove(ball)
					return
				end
				S.say(u.model, "VAAA!", c, 0.7)
				local seen2 = {}
				local prev = ball.Position
				local start = ball.Position
				S.anim(0.9, function(a)
					if not (u.alive and ball.Parent) then
						return
					end
					local p = start:Lerp(to + UP * 1.2, S.ease.out(a)) + UP * math.abs(math.sin(a * math.pi * 3)) * 1.2 * (1 - a)
					ball.CFrame = CFrame.new(p) * CFrame.Angles(-a * 20, 0, 0)
					local hits = S.sweep(u, prev, p, 1.6, 9 * k, { knock = 60, up = 10, fx = item.fx, bag = w }, seen2)
					for i = 1, #hits do
						S.show("label", G.pos(hits[i]) + UP * 4, { tx = "CRASH!", c = c })
						S.shake(G.pos(hits[i]), 0.8)
					end
					prev = p
				end, function()
					S.fx("thud", { pos = to, r = 3 })
					S.fade(ball, 0.4)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return hammer(ps, item, w)
		end,
	}
end
