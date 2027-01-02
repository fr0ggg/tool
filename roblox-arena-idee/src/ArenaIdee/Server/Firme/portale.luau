-- PORTALE (stella B): sotto il nemico si apre un portale viola che gira (prima si vede il cerchio), e
-- un secondo portale compare in cielo proprio sopra; se il nemico scappa, il portale gli scivola dietro piano. Chi ci finisce dentro cade, riesce dal portale in
-- cielo, ricade nel primo... il giro si ripete tre volte ("AAAH!", "ANCORA?!", "BASTA!"). Poi il portale
-- a terra si chiude di colpo e la vittima atterra stordita, con le stelline. Il portale in cielo sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 70, 255)
	local CYAN = Color3.fromRGB(80, 230, 255)
	local VOID = Color3.fromRGB(15, 5, 30)
	local SKY = 22
	local CRIES = { "AAAH!", "ANCORA?!", "BASTA!" }

	-- un portale piatto: anello luminoso + fondo scuro
	local function makePortal(pos, c1, c2)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.2, 0.2), color = c1, neon = true, transp = 0.1 })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 0.1, 0.1), color = VOID })
		local swirl = S.part({ size = Vector3.new(0.2, 0.4, 0.2), color = c2, neon = true })
		return { ring = ring, hole = hole, swirl = swirl, pos = pos, r = 0 }
	end
	local function setPortal(p, r, t)
		p.r = r
		local flat = CFrame.new(p.pos) * CFrame.Angles(0, t * 3, math.pi / 2)
		if p.ring.Parent then
			p.ring.Size = Vector3.new(0.3, r * 2 + 0.2, r * 2 + 0.2)
			p.ring.CFrame = flat
		end
		if p.hole.Parent then
			p.hole.Size = Vector3.new(0.35, math.max(0.1, r * 1.7), math.max(0.1, r * 1.7))
			p.hole.CFrame = flat
		end
		if p.swirl.Parent then
			p.swirl.Size = Vector3.new(0.2, 0.4, math.max(0.2, r * 1.6))
			p.swirl.CFrame = CFrame.new(p.pos + UP * 0.1) * CFrame.Angles(0, -t * 6, 0)
		end
	end
	local function killPortal(p)
		S.remove(p.ring)
		S.remove(p.hole)
		S.remove(p.swirl)
	end

	-- sposta un bersaglio nel portale in cielo (i giocatori li sposta il server, le creature saltano)
	local function toSky(o, top)
		if not o.alive or o.isBuild or o.anchoredKnock then
			return
		end
		if o.isNpc then
			G.knock(o, UP * 70)
		elseif o.root then
			local look = o.root.CFrame.LookVector
			o.root.CFrame = CFrame.lookAt(top, top + Vector3.new(look.X, 0, look.Z + 0.001))
			pcall(function()
				o.root.AssemblyLinearVelocity = Vector3.new(0, -10, 0)
			end)
		end
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c1 = item.colors[1] or VIOLET
		local c2 = item.colors[3] or CYAN
		local R = 4.5 * sz
		-- sotto il nemico se e' vicino, altrimenti davanti a te (poi lo insegue)
		local e = S.enemy(u, 25)
		local g = S.ground(e and G.pos(e) or spot) + UP * 0.15
		local low = makePortal(g, c1, c2)
		local high = makePortal(g + UP * SKY, c2, c1)
		rec.portals = { low, high }

		-- 1) i portali si aprono (il cerchio a terra avvisa)
		S.warn(g, R, 0.8, c1)
		S.say(g + UP * 2, "VUOOOM!", c1, 0.9)
		S.show("spot", g + UP * SKY, { c = c2, dur = 0.8 })
		local t0 = G.now()
		local open = 0
		local closing = false
		S.loop(function()
			if not S.alive(rec) then
				return false
			end
			local t = G.now() - t0
			local target = closing and 0 or R
			open = open + (target - open) * 0.15
			setPortal(low, open, t)
			setPortal(high, open * 0.9, -t)
			if closing and open < 0.15 then
				return false
			end
			return true
		end, 10)

		-- 2) chi entra fa tre giri
		local caught = {}
		local count = 0
		local function cycle(o)
			count = count + 1
			S.hitOne(u, o, 3 * k, { bag = rec, knock = 0 })
			for i = 1, 3 do
				S.seq({
					{ (i - 1) * 0.8, function()
						if not (S.alive(rec) and o.alive) then
							return
						end
						S.fx("blink", { c = c1, from = g, to = high.pos })
						toSky(o, high.pos - UP * 1.5 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5))
						S.say(high.pos - UP * 2, CRIES[i], Color3.new(1, 1, 1), 0.7)
						if i > 1 then
							S.hitOne(u, o, 3 * k, { bag = rec, knock = 0 })
						end
					end },
				})
			end
			-- 3) il portale a terra si chiude: atterra stordito
			S.seq({
				{ 2.6, function()
					if not (S.alive(rec) and o.alive) then
						return
					end
					S.hitOne(u, o, 8 * k, { bag = rec, fx = item.fx, knock = 20, stun = 1.2 })
					S.say(G.pos(o) + UP * 3, "* * *", Color3.fromRGB(255, 240, 90), 1.2)
					S.fx("thud", { pos = S.ground(G.pos(o)), r = 3 })
				end },
			})
		end
		S.seq({
			{ 0.8, function()
				if not S.alive(rec) then
					return
				end
				S.loop(function(dt, t)
					if not S.alive(rec) or closing or t > 3.2 then
						return false
					end
					-- finche' non prende nessuno, il portale scivola piano verso il nemico piu' vicino
					if count == 0 then
						local near = G.targets(u.team, g, 30)[1]
						if near then
							local d = G.flatDir(g, G.pos(near.u))
							g = g + d * math.min(9 * dt, near.d + 0.5)
							low.pos = g
							high.pos = g + UP * SKY
						end
					end
					local list = G.targets(u.team, g, R)
					for i = 1, #list do
						local o = list[i].u
						if not caught[o] and count < 4 and not o.isBuild then
							caught[o] = true
							cycle(o)
						end
					end
					return true
				end, 4)
			end },
			{ 4.6, function()
				if S.alive(rec) then
					closing = true
					S.show("label", g, { tx = "SLAM!", c = c1 })
					S.fx("poof", { pos = g, r = R, c = c1 })
				end
			end },
			{ 6.5, function()
				killPortal(low)
				killPortal(high)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
			run(rec, spot or S.front(u, 9), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.portals then
				for i = 1, #rec.portals do
					killPortal(rec.portals[i])
				end
			end
		end,
	}
end
