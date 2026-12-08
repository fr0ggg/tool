-- NUVOLA (stella B): una nuvoletta soffice si gonfia sotto i tuoi piedi e ti porta in volo.
-- Quando passa sopra i nemici si arrabbia: diventa grigia, aggrotta la faccia e fa piovere grandine
-- e piccoli fulmini (sempre col cerchio d'avviso a terra). Poi torna bianca e ti fa planare giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 252, 255)
	local STORM = Color3.fromRGB(95, 100, 115)
	local HAIL = Color3.fromRGB(210, 240, 255)
	local ZAP = Color3.fromRGB(255, 240, 120)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local CH = 3 * sz
		local cloud = S.model(item, { height = CH })
		rec.model = cloud
		-- colori originali, per diventare grigia e poi tornare bianca
		local cols = {}
		for _, d in ipairs(cloud:GetDescendants()) do
			if d:IsA("BasePart") then
				cols[#cols + 1] = { d, d.Color }
			end
		end
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5) * sz, color = BLACK, life = 8 })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5) * sz, color = BLACK, life = 8 })
		local mouth = S.part({ size = Vector3.new(1.0, 0.18, 0.1) * sz, color = BLACK, life = 8 })
		rec.bits = { eyeL, eyeR, mouth }
		local st = { grey = 0, angry = false }

		local home = G.pos(u)
		local P0 = home + UP * 3
		local P1 = home + UP * 10
		-- il bersaglio si sceglie in cima alla salita (a 0,8 s)
		local tgt, C1, a0
		local function aim()
			local e = S.enemy(u, 45)
			tgt = e and S.ground(G.pos(e)) or S.ground(home + dir * 18)
			local back = G.flatDir(tgt, home)
			C1 = tgt + back * 3 + UP * 10
			a0 = math.atan2(back.Z, back.X)
		end
		aim()
		local FLY = 4.6
		local function path(t)
			if t <= 0.8 then
				return P0:Lerp(P1, S.ease.out(t / 0.8))
			elseif t <= 1.7 then
				return P1:Lerp(C1, S.ease.inOut((t - 0.8) / 0.9))
			end
			local a = a0 + math.min(t - 1.7, 2.9) / 2.9 * math.pi * 2
			return tgt + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 + UP * 10
		end
		S.seq({ { 0.8, aim } })

		-- la nuvola si gonfia sotto di te e parte
		S.place(cloud, CFrame.new(G.ground(home)))
		S.grow(cloud, 0.2, 1, 0.4)
		S.say(cloud, "PUFF! SALI!", WHITE, 1)
		S.fx("poof", { pos = home, r = 4, c = WHITE })
		G.motion(u, "impulse", UP * 35)
		local nextPush = 0
		local face = dir
		S.loop(function(dt, t)
			if not (S.alive(rec) and cloud.Parent) then
				for _, p in ipairs(rec.bits) do
					S.remove(p)
				end
				return false
			end
			local p = path(math.min(t, FLY))
			local nxt = path(math.min(t + 0.1, FLY))
			local f = Vector3.new(nxt.X - p.X, 0, nxt.Z - p.Z)
			if f.Magnitude > 0.05 then
				face = f.Unit
			end
			local bob = math.sin(t * 3) * 0.3
			local cf = S.face(p - UP * CH * 0.6 + UP * bob, face)
			S.place(cloud, cf)
			local m = cf * CFrame.new(0, CH * 0.5, -CH * 0.55)
			eyeL.CFrame = m * CFrame.new(-0.5 * sz, 0.25 * sz, 0)
			eyeR.CFrame = m * CFrame.new(0.5 * sz, 0.25 * sz, 0)
			local tilt = st.angry and 0.35 or -0.35
			mouth.CFrame = m * CFrame.new(0, -0.25 * sz, 0) * CFrame.Angles(0, 0, math.sin(t * 4) * 0.05)
			mouth.Size = Vector3.new(1.0 * sz, 0.18 * sz, 0.1)
			eyeL.CFrame = eyeL.CFrame * CFrame.Angles(0, 0, tilt)
			eyeR.CFrame = eyeR.CFrame * CFrame.Angles(0, 0, -tilt)
			-- grigia quando si arrabbia
			local want = st.angry and 1 or 0
			st.grey = st.grey + (want - st.grey) * math.min(1, dt * 4)
			for i = 1, #cols do
				local pc = cols[i]
				if pc[1].Parent then
					pc[1].Color = pc[2]:Lerp(STORM, st.grey)
				end
			end
			-- tu viaggi sopra la nuvola
			if u.alive and t < FLY and t >= nextPush then
				nextPush = t + 0.1
				local want2 = path(math.min(FLY, t + 0.12)) + UP * 1.5
				local v = (want2 - G.pos(u)) / 0.12
				if v.Magnitude > 110 then
					v = v.Unit * 110
				end
				G.motion(u, "dash", v, 0.15)
			end
			return true
		end, 8)

		-- temporale: ogni 0,8 s, se sotto ci sono nemici, grandine o fulmine (avviso 0,6 s)
		local n = 0
		for i = 0, 3 do
			S.seq({
				{ 1.7 + i * 0.75, function()
					if not (S.alive(rec) and cloud.Parent) then
						return
					end
					local above = S.cf(cloud).Position
					local g = S.ground(above)
					local under = G.targets(u.team, g, 8)
					if #under == 0 then
						st.angry = false
						return
					end
					if not st.angry then
						st.angry = true
						S.say(cloud, "GRRR... TEMPORALE!", STORM, 1.1)
					end
					n = n + 1
					if n % 2 == 1 then
						-- grandine
						S.warn(g, 4.5, 0.6, HAIL)
						for j = 1, 5 do
							local off = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 6
							local ball = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = HAIL, mat = "Ice", life = 1.5 })
							S.place(ball, CFrame.new(above + off))
							S.seq({
								{ 0.3, function()
									S.fly(ball, above + off, g + off + UP * 0.3, 0.3, 0, function()
										S.remove(ball, 0.2)
									end)
								end },
							})
						end
						S.seq({
							{ 0.6, function()
								if S.alive(rec) then
									S.fx("poof", { pos = g, r = 4, c = HAIL })
									S.hit(u, g + UP, 4.5, 5 * k, { fx = item.fx, slow = 1.5, knock = 5, bag = rec })
								end
							end },
						})
					else
						-- fulmine sul nemico piu' vicino
						local t = under[1].u
						local tp = S.ground(G.pos(t))
						S.warn(tp, 3, 0.6, ZAP)
						S.seq({
							{ 0.6, function()
								if S.alive(rec) and cloud.Parent then
									S.fx("bolt", { from = S.cf(cloud).Position, to = tp, c = ZAP })
									S.hit(u, tp + UP, 3, 8 * k, { fx = item.fx, stun = 0.5, knock = 10, bag = rec })
									S.show("label", tp + UP * 4, { tx = "ZAP!", c = ZAP })
								end
							end },
						})
					end
				end },
			})
		end

		-- fine: torna bianca, sorride e ti fa planare
		S.seq({
			{ FLY + 0.1, function()
				if not cloud.Parent then
					return
				end
				st.angry = false
				S.say(cloud, "CHE BELLA GITA!", WHITE, 1.2)
				if u.alive then
					G.motion(u, "glide", 2.5)
				end
				S.show("rainbow", cloud, { c = WHITE, dur = 1.2 })
			end },
			{ FLY + 1.2, function()
				if cloud.Parent then
					S.show("smoke", cloud, { c = WHITE, n = 5 })
					S.fade(cloud, 0.6)
				end
				for _, p in ipairs(rec.bits) do
					S.fade(p, 0.5)
				end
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
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
