-- COLIBRI (stella F, potere): voli come sempre, ma in piu' arriva un colibri' SARTO col becco ad ago
-- e un filo colorato. Sotto il nemico si accende il cerchio ("AGO E FILO!"), poi il colibri' fa avanti
-- e indietro a zig-zag e lo cuce al prato, punto dopo punto ("ZIG! ZAG!"). Alla fine tira il filo:
-- "CUCITO!", il nemico resta incollato a terra per un po' e il colibri' torna da te ronzando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local THREAD = Color3.fromRGB(255, 80, 170)
	local HUM = Color3.fromRGB(80, 220, 200)

	local function sew(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or HUM
		local ct = G.fxColor(item.fx, item.colors[2] or THREAD)
		local bird = S.prop("bird", "hummingbird", { c1, item.colors[2] or THREAD, item.colors[3] or c1 }, 1.6)
		local wings = {
			S.part({ size = Vector3.new(1.4, 0.05, 0.6), color = c1, neon = true, transp = 0.5, life = 4 }),
			S.part({ size = Vector3.new(1.4, 0.05, 0.6), color = c1, neon = true, transp = 0.5, life = 4 }),
		}
		S.remove(bird, 4)
		local bp = G.pos(u) + UP * 4
		local look = S.dir(u, ps.aim)
		local target, P, side
		local stitches = {}
		local lastPt
		S.say(u.model, "ZZZZZ...", c1, 0.6)
		S.loop(function(dt, t)
			if t > 3.6 or not bird.Parent then
				S.remove(bird)
				S.remove(wings[1])
				S.remove(wings[2])
				for i = 1, #stitches do
					S.fade(stitches[i], 0.3)
				end
				return false
			end
			-- prima gira attorno a te, poi sul nemico, poi torna
			local goal
			if not P or t > 2.5 then
				local a = t * 7
				goal = G.pos(u) + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 + UP * 3.5
			elseif t < 0.9 then
				goal = P + UP * 4
			else
				-- zig-zag: giu' e su da una parte all'altra del nemico (4 punti in 0,8 s)
				local n = math.floor((t - 0.9) / 0.2)
				local f = ((t - 0.9) % 0.2) / 0.2
				local sg = (n % 2 == 0) and 1 or -1
				goal = P + side * sg * 1.6 + look * (n - 1.5) * 0.9 + UP * (0.3 + math.abs(f - 0.5) * 5)
			end
			bp = bp:Lerp(goal, math.min(1, dt * 14))
			local fwd = (goal - bp)
			fwd = Vector3.new(fwd.X, 0, fwd.Z).Magnitude > 0.05 and fwd or look
			S.place(bird, S.face(bp, fwd))
			local flap = math.sin(t * 90) * 0.9
			local cf = S.face(bp + UP * 0.4, fwd)
			wings[1].CFrame = cf * CFrame.Angles(0, 0, flap) * CFrame.new(-0.7, 0, 0)
			wings[2].CFrame = cf * CFrame.Angles(0, 0, -flap) * CFrame.new(0.7, 0, 0)
			return true
		end, 4)
		S.seq({
			{ 0.25, function()
				target = S.enemy(u, 45)
				P = target and S.ground(G.pos(target)) or S.front(u, 14, ps.aim)
				look = G.flatDir(G.pos(u), P)
				if look.Magnitude < 0.5 then
					look = S.dir(u, ps.aim)
				end
				side = Vector3.new(-look.Z, 0, look.X)
				S.warn(P, 3.5, 0.65, ct)
				S.say(bird, "AGO E FILO!", ct, 0.7)
			end },
		})
		-- quattro punti di cucitura: ogni punto e' un colpetto e lascia un pezzo di filo a terra
		for i = 1, 4 do
			S.seq({ { 0.9 + (i - 1) * 0.2 + 0.1, function()
				if not (u.alive and P and bird.Parent) then
					return
				end
				local sg = (i % 2 == 1) and 1 or -1
				local pt = P + side * sg * 1.6 + look * (i - 2.5) * 0.9 + UP * 0.15
				if lastPt then
					local mid = (lastPt + pt) / 2
					stitches[#stitches + 1] = S.part({ size = Vector3.new(0.15, 0.15, (pt - lastPt).Magnitude), cf = CFrame.lookAt(mid, pt), color = ct, neon = true, life = 3.5 })
				end
				lastPt = pt
				S.fx("pop", { pos = pt, r = 1, c = ct })
				S.show("label", pt + UP * 3, { tx = (i % 2 == 1) and "ZIG!" or "ZAG!", c = ct, size = 0.6 })
				S.hit(u, P, 3.5, 3 * k, { knock = 2, fx = item.fx, bag = bag })
			end } })
		end
		-- tira il filo: incollato al prato
		S.seq({ { 1.85, function()
			if not (u.alive and P) then
				return
			end
			for i = 1, #stitches do
				if stitches[i].Parent then
					stitches[i].Size = Vector3.new(0.25, 0.25, stitches[i].Size.Z)
				end
			end
			S.show("label", P + UP * 4.5, { tx = "CUCITO!", c = ct, size = 1.1 })
			local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = bag })
			for j = 1, #(list or {}) do
				S.status(list[j].u, "glue", 1.6, 1, u)
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sew(ps, item)
		end,
	}
end
