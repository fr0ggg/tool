-- UOVO (stella B): l'uovo rotola verso il nemico, si ferma, trema e si crepa ("CRIC... CRAC!").
-- Ne esce un pulcino gigante e arrabbiato che salta addosso al nemico e lo becca tre volte (ogni
-- beccata col suo avviso). I pezzi di guscio restano a terra: chi li pesta scivola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(250, 245, 230)
	local CHICK = Color3.fromRGB(255, 220, 60)
	local BEAK = Color3.fromRGB(255, 140, 30)
	local DARK = Color3.fromRGB(40, 30, 25)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local EH = 2.2 * sz
		local egg = S.model(item, { height = EH })
		rec.model = egg
		rec.bits = {}
		local pos = S.ground(G.pos(u) + dir * 3)
		S.place(egg, S.face(pos, dir))
		S.grow(egg, 0.3, 1, 0.3)
		S.say(egg, "ROTOLO!", SHELL, 0.8)

		-- 1) rotola verso il nemico e si ferma poco prima
		local stop
		S.seq({
			{ 0.3, function()
				if not (S.alive(rec) and egg.Parent) then
					return
				end
				local e = S.enemy(u, 40)
				local goal = e and S.ground(G.pos(e)) or S.ground(pos + dir * 14)
				local d = G.flatDir(pos, goal)
				local dist = math.max(2, (Vector3.new(goal.X, 0, goal.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude - 5)
				stop = S.ground(pos + d * dist)
				S.anim(0.9, function(a)
					if egg.Parent then
						local p = pos:Lerp(stop, S.ease.out(a))
						S.place(egg, S.face(p, d) * CFrame.Angles(-a * math.pi * 4, 0, math.sin(a * 30) * 0.1))
					end
				end)
			end },
			-- 2) crepe
			{ 1.3, function()
				if not (S.alive(rec) and egg.Parent and stop) then
					return
				end
				S.place(egg, CFrame.new(stop))
				S.say(egg, "CRIC...", DARK, 0.6)
				local base = S.cf(egg)
				for i = 1, 3 do
					local crack = S.part({ size = Vector3.new(0.12, EH * 0.35, 0.12), color = DARK, life = 1.2 })
					crack.CFrame = base * CFrame.new(0, EH * 0.55, 0) * CFrame.Angles(0, i * 2.1, 0) * CFrame.new(0, 0, -EH * 0.42) * CFrame.Angles(0, 0, (i % 2 == 0) and 0.6 or -0.6)
					rec.bits[#rec.bits + 1] = crack
				end
				S.anim(0.6, function(a)
					if egg.Parent then
						S.place(egg, base * CFrame.Angles(0, 0, math.sin(a * 50) * 0.12 * a))
					end
				end)
			end },
			{ 1.7, function()
				if egg.Parent then
					S.say(egg, "CRAC!", DARK, 0.6)
				end
			end },
			-- 3) il guscio esplode, esce il pulcino
			{ 2.0, function()
				if not (S.alive(rec) and stop) then
					return
				end
				if egg.Parent then
					egg:Destroy()
				end
				S.fx("pop", { pos = stop + UP * EH * 0.5, r = 3, c = SHELL })
				-- pezzi di guscio: diventano trappole 0,6 s dopo essere atterrati
				local shells = {}
				for i = 1, 4 do
					local ang = i / 4 * math.pi * 2 + 0.4
					local land = S.ground(stop + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (3.5 + i % 2 * 2.5))
					local sh = S.part({ shape = "Wedge", size = Vector3.new(1.2, 0.5, 1.4) * sz, color = SHELL, life = 7 })
					rec.bits[#rec.bits + 1] = sh
					local rec2 = { part = sh, pos = land, live = false }
					shells[i] = rec2
					S.fly(sh, stop + UP * EH * 0.5, land + UP * 0.25, 0.5, 3, function()
						if sh.Parent then
							sh.CFrame = CFrame.new(land + UP * 0.25) * CFrame.Angles(0, ang, 0)
							S.warn(land, 1.6, 0.6, SHELL)
							G.after(0.6, function()
								rec2.live = true
							end, "guscio")
						end
					end, 2)
				end
				local slipped = {}
				S.loop(function()
					if not S.alive(rec) then
						return false
					end
					local any = false
					for i = 1, #shells do
						local sh = shells[i]
						if sh.part.Parent then
							any = true
							if sh.live then
								local hit = G.targets(u.team, sh.pos, 1.8)[1]
								if hit and not slipped[hit.u] then
									local t = hit.u
									slipped[t] = true
									sh.live = false
									S.hitOne(u, t, 4 * k, { fx = item.fx, knock = 25, stun = 0.8, bag = rec })
									S.show("label", sh.pos + UP * 3, { tx = "CRUNCH!", c = SHELL })
									S.spin(sh.part, 2, 0.4)
									S.fade(sh.part, 0.5)
								end
							end
						end
					end
					return any
				end, 7)

				-- il pulcino arrabbiato
				local chick = S.prop("bird", "chicken", { CHICK, BEAK, CHICK }, 4.5 * sz)
				rec.chick = chick
				local H = S.height(chick)
				S.place(chick, S.face(stop, dir))
				S.grow(chick, 0.2, 1, 0.5)
				local browL = S.part({ size = Vector3.new(0.7, 0.15, 0.15) * sz, color = DARK, life = 7 })
				local browR = S.part({ size = Vector3.new(0.7, 0.15, 0.15) * sz, color = DARK, life = 7 })
				rec.bits[#rec.bits + 1] = browL
				rec.bits[#rec.bits + 1] = browR
				local cst = { pitch = 0 }
				S.loop(function()
					if not (S.alive(rec) and chick.Parent) then
						S.remove(browL)
						S.remove(browR)
						return false
					end
					local cf = S.cf(chick)
					local head = cf * CFrame.new(0, H * 0.85, -H * 0.2)
					browL.CFrame = head * CFrame.new(-0.4 * sz, 0, -0.5 * sz) * CFrame.Angles(0, 0, -0.4)
					browR.CFrame = head * CFrame.new(0.4 * sz, 0, -0.5 * sz) * CFrame.Angles(0, 0, 0.4)
					return true
				end, 7)
				S.seq({
					{ 0.4, function()
						if chick.Parent then
							S.say(chick, "PIO!!! ARRABBIATO!", CHICK, 1.1)
						end
					end },
				})
				-- tre beccate
				for n = 1, 3 do
					S.seq({
						{ 0.6 + (n - 1) * 0.9, function()
							if not (S.alive(rec) and chick.Parent) then
								return
							end
							local e = S.enemy(u, 30)
							if not e then
								return
							end
							local ep = S.ground(G.pos(e))
							local cp = S.cf(chick).Position
							local d = G.flatDir(cp, ep)
							local to = S.ground(ep - d * 3)
							S.warn(ep, 2.6, 0.6, BEAK)
							-- saltello verso il nemico
							S.anim(0.35, function(a)
								if chick.Parent then
									local p = cp:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
									S.place(chick, S.face(p, d))
								end
							end)
							S.seq({
								{ 0.45, function()
									if chick.Parent then
										S.pose(chick, "Head", CFrame.Angles(math.rad(-40), 0, 0), 0.1)
										local base = S.cf(chick)
										S.anim(0.15, function(a)
											if chick.Parent then
												S.place(chick, base * CFrame.Angles(-0.5 * math.sin(a * math.pi), 0, 0))
											end
										end)
									end
								end },
								{ 0.6, function()
									if not (S.alive(rec) and chick.Parent) then
										return
									end
									S.hit(u, ep + UP, 2.6, 7 * k, { fx = item.fx, knock = 20, bag = rec })
									S.fx("hit", { pos = ep + UP * 2, c = BEAK })
									S.show("label", ep + UP * 4, { tx = "BECCATA!", c = BEAK })
									S.pose(chick, "Head", CFrame.new(), 0.15)
								end },
							})
						end },
					})
				end
				-- 4) il pulcino si sbuffa in piume
				S.seq({
					{ 3.6, function()
						if chick.Parent then
							S.say(chick, "PIO PIO!", CHICK, 0.8)
							S.show("props", chick, { c = CHICK, c2 = SHELL, mode = "ball", n = 8 })
							S.show("confetti", chick, { c = CHICK, c2 = BEAK })
							S.fade(chick, 0.6)
						end
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.chick and rec.chick.Parent then
				S.fade(rec.chick, 0.3)
			end
			if rec.model and rec.model.Parent then
				S.remove(rec.model)
			end
		end,
	}
end
