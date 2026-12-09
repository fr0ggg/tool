-- PALLA DI NEVE (stella B, arma da lancio): le pallate normali restano. Ogni quinto lancio la corsia si
-- imbianca per terra, poi la palla parte rotolando e cresce a ogni giro: chi travolge resta incastrato
-- dentro e viene trascinato ("BRRR!"). Alla fine si ferma e diventa un pupazzo di neve (testa, naso a
-- carota, braccia di legno) con i nemici bloccati dentro; dopo il cerchio d'avviso il pupazzo scoppia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local ICE = Color3.fromRGB(170, 225, 255)
	local CARROT = Color3.fromRGB(255, 140, 40)
	local STICK = Color3.fromRGB(110, 75, 45)
	local COAL = Color3.fromRGB(30, 30, 35)

	local function roll(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, ICE)
		local dir = S.dir(u, ps.aim)
		local L = math.clamp(26 * (item.speedMul or 1), 18, 34)
		local maxD = 6 * sz
		local g0 = S.ground(G.pos(u))
		item.ready = math.max(item.ready or 0, G.now() + 3.4)

		-- 1) la corsia si imbianca
		S.say(u.model, "ROTOLAAA!", SNOW, 0.7)
		S.fx("line", { from = g0 + dir * 2 + UP * 0.15, to = g0 + dir * (2 + L) + UP * 0.15, c = SNOW, w = 2 })
		S.warn(g0 + dir * 5, 2, 0.6, c)

		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				local start = S.ground(u.root.Position + dir * 2)
				local stop = S.ground(start + dir * L)
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local body = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SNOW, mat = "Snow", life = 6 })
				local caught = {}
				local list = {}
				local D = 1
				local turn = 0
				local opts = { bag = w, fx = item.fx, knock = 0, slow = 1.5 }
				-- 2) rotola e cresce, ingloba chi incontra
				S.anim(1.8, function(a, dt)
					if not body.Parent then
						return
					end
					D = 1 + (maxD - 1) * a
					local p = start:Lerp(stop, S.ease.out(a))
					p = Vector3.new(p.X, S.ground(p).Y + D / 2, p.Z)
					turn = turn + dt * 9
					body.Size = Vector3.new(D, D, D)
					body.CFrame = CFrame.new(p) * CFrame.fromAxisAngle(side, -turn)
					local near = G.targets(u.team, p, D / 2 + 0.5)
					for i = 1, #near do
						local o = near[i].u
						if not caught[o] then
							caught[o] = true
							list[#list + 1] = o
							S.hitOne(u, o, 5 * k, opts)
							S.say(G.pos(o) + UP * 2, "BRRR!", ICE, 0.8)
							S.fx("poof", { pos = G.pos(o), r = 2, c = SNOW })
						end
					end
					-- i catturati vengono trascinati
					for i = 1, #list do
						local o = list[i]
						if o.alive then
							local d = p - G.pos(o)
							G.pull(o, Vector3.new(d.X, 0, d.Z) * math.min(1, dt * 8))
						end
					end
				end, function()
					if not (body.Parent and u.alive) then
						S.remove(body)
						return
					end
					-- 3) diventa un pupazzo di neve
					local bp = body.Position
					local top = bp + UP * (D * 0.5 + D * 0.3)
					local head = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = SNOW, mat = "Snow", cf = CFrame.new(top), life = 4 })
					local look = -dir
					local fwd = S.face(top, look)
					local nose = S.part({ size = Vector3.new(0.4, 0.4, 1.4) * sz, color = CARROT, cf = fwd * CFrame.new(0, 0, -D * 0.3 - 0.6), life = 4 })
					local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45) * sz, color = COAL, cf = fwd * CFrame.new(-D * 0.12, D * 0.12, -D * 0.27), life = 4 })
					local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45) * sz, color = COAL, cf = fwd * CFrame.new(D * 0.12, D * 0.12, -D * 0.27), life = 4 })
					local armL = S.part({ size = Vector3.new(D * 0.9, 0.25, 0.25), color = STICK, cf = S.face(bp + UP * D * 0.2, look) * CFrame.new(-D * 0.85, D * 0.2, 0) * CFrame.Angles(0, 0, 0.5), life = 4 })
					local armR = S.part({ size = Vector3.new(D * 0.9, 0.25, 0.25), color = STICK, cf = S.face(bp + UP * D * 0.2, look) * CFrame.new(D * 0.85, D * 0.2, 0) * CFrame.Angles(0, 0, -0.5), life = 4 })
					local extra = { head, nose, eyeL, eyeR, armL, armR }
					S.anim(0.35, function(a)
						if head.Parent then
							local s = D * 0.6 * S.ease.back(a)
							head.Size = Vector3.new(s, s, s)
						end
					end)
					S.say(top + UP, "BRRR, PUPAZZO PRONTO!", SNOW, 1)
					S.fx("poof", { pos = bp, r = D * 0.7, c = SNOW })
					for i = 1, #list do
						if list[i].alive then
							S.status(list[i], "freeze", 1.6, 1, u)
						end
					end
					-- 4) avviso e scoppio
					S.warn(S.ground(bp), D * 0.5 + 3, 0.9, c)
					S.seq({
						{ 1.0, function()
							S.show("props", bp, { c = SNOW, n = 10, mode = "ball" })
							S.show("label", bp, { tx = "POUF!", c = ICE })
							S.fx("nova", { pos = bp, r = D + 3, c = SNOW })
							if u.alive then
								S.hit(u, S.ground(bp), D * 0.5 + 3, 8 * k, { bag = w, fx = item.fx, knock = 45 })
							end
							S.fade(body, 0.3)
							for i = 1, #extra do
								if extra[i].Parent then
									S.fade(extra[i], 0.3)
								end
							end
						end },
					})
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 5 ~= 3 then
				return false
			end
			return roll(ps, item, w)
		end,
	}
end
