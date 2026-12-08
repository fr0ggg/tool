-- MOUNT: ci sali sopra e lo guidi (il client manda la direzione con il remote "Steer").
-- Travolge i nemici; puo' volare, sparare da solo (gun), lasciare una scia (trail), saltare (hop).
-- Usarlo di nuovo (o saltare) fa scendere.
return function(G)
	local K = {}

	local TRAIL_FX = { fire = "fire", glue = "sticky", ice = "ice", poison = "poison", slip = "stun", coin = "gold" }

	G.Remotes.Steer.OnServerEvent:Connect(function(player, move, look, jump)
		local ps = G.players[player]
		local ride = ps and ps.ride
		if not ride then
			return
		end
		if typeof(move) == "Vector3" and move.Magnitude <= 1.5 then
			ride.move = move
		end
		if typeof(look) == "Vector3" and look.Magnitude <= 1.5 then
			ride.look = look
		end
		if jump == true then
			if ride.item.p.hop and ride.onGround then
				ride.vy = 55
				ride.onGround = false
			elseif not ride.item.p.hop then
				ride.stop()
			end
		end
	end)

	function K.use(u, item, aim, ps)
		if ps.ride then
			ps.ride.stop()
			return
		end
		local p = item.p
		local char = u.model
		local hrp = u.root
		local hum = u.hum
		local model = G.Models.make(item)
		local h = model:GetAttribute("Height") or 5
		local seat = G.Models.mark(model, "Seat") or CFrame.new(0, h * 0.6, 0)
		local look = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
		if look.Magnitude < 0.1 then
			look = Vector3.new(0, 0, -1)
		end
		local ride = {
			item = item,
			model = model,
			pos = G.ground(G.pos(u)),
			facing = look.Unit,
			speed = 0,
			alt = 0,
			vy = 0,
			onGround = true,
			move = Vector3.new(),
			look = look,
			endTime = G.now() + (p.life or 20),
			hitCd = {},
			gunCd = 0,
			trailCd = 0,
			radius = math.clamp(h * 0.45, 2, 12) + 1,
		}
		model.Parent = G.Folders.Objects
		G.Models.place(model, CFrame.lookAt(ride.pos, ride.pos + ride.facing))
		local root = model.PrimaryPart
		local weld = Instance.new("Weld")
		weld.Name = "RideWeld"
		weld.Part0 = root
		weld.Part1 = hrp
		weld.C0 = seat * CFrame.new(0, 2.3, 0)
		weld.Parent = root
		if hum then
			hum.Sit = true
		end
		char:SetAttribute("Riding", true)
		ps.ride = ride
		G.sendState(u.player)
		G.fx("spawn", { pos = ride.pos, r = ride.radius, c = item.colors[1] })

		local stopped = false
		function ride.stop()
			if stopped then
				return
			end
			stopped = true
			ps.ride = nil
			if weld.Parent then
				weld:Destroy()
			end
			if char.Parent then
				char:SetAttribute("Riding", false)
				if hum then
					hum.Sit = false
				end
				if hrp.Parent then
					local side = ride.pos + Vector3.new(0, 3, 0) + CFrame.lookAt(Vector3.new(), ride.facing).RightVector * (ride.radius + 1)
					hrp.CFrame = CFrame.lookAt(side, side + ride.facing)
				end
			end
			G.fx("poof", { pos = ride.pos + Vector3.new(0, h * 0.5, 0), r = ride.radius, c = item.colors[1] })
			model:Destroy()
			G.sendState(u.player)
		end

		G.step(function(dt)
			if stopped then
				return false
			end
			if not u.alive or not char.Parent or G.now() > ride.endTime or not model.Parent then
				ride.stop()
				return false
			end
			-- velocita'
			local want = Vector3.new(ride.move.X, 0, ride.move.Z)
			local maxSpeed = (p.speed or 55) * u.mods.speed
			if G.stuck(u) then
				want = Vector3.new()
			end
			if want.Magnitude > 0.1 then
				ride.facing = ride.facing:Lerp(want.Unit, math.clamp(dt * 6, 0, 1)).Unit
				ride.speed = math.min(maxSpeed, ride.speed + maxSpeed * 1.8 * dt)
			else
				ride.speed = math.max(0, ride.speed - maxSpeed * 2.5 * dt)
			end
			local np = ride.pos + ride.facing * ride.speed * dt
			local g = G.ground(np)
			if p.fly then
				if want.Magnitude > 0.1 then
					ride.alt = math.clamp(ride.alt + (ride.look.Y or 0) * ride.speed * 0.8 * dt, 0, 90)
				end
				np = Vector3.new(np.X, g.Y + ride.alt, np.Z)
			else
				if not ride.onGround or ride.vy > 0 then
					ride.vy = ride.vy - 110 * dt
					local y = ride.pos.Y + ride.vy * dt
					if y <= g.Y then
						y = g.Y
						if not ride.onGround then
							ride.onGround = true
							ride.vy = 0
							if p.hop then
								G.fx("quake", { pos = g, r = ride.radius + 6 })
								local list = G.targets(u.team, g, ride.radius + 6)
								for i = 1, #list do
									G.damage(u, list[i].u, item.d, { fx = item.fx, knock = 50, pos = G.pos(list[i].u) })
								end
							end
						end
					end
					np = Vector3.new(np.X, y, np.Z)
				else
					np = g
				end
			end
			ride.pos = np
			G.Models.place(model, CFrame.lookAt(np, np + ride.facing))
			model:SetAttribute("Moving", math.floor(ride.speed))

			-- travolgere
			local now = G.now()
			if ride.speed > 8 then
				local list = G.targets(u.team, np, ride.radius)
				for i = 1, #list do
					local t = list[i].u
					if (ride.hitCd[t] or 0) < now then
						ride.hitCd[t] = now + 0.8
						local f = math.clamp(ride.speed / math.max(1, maxSpeed), 0.4, 1)
						G.damage(u, t, item.d * f, { fx = item.fx, dir = ride.facing, knock = 30 + ride.speed * 0.6, pos = G.pos(t) })
					end
				end
			end
			-- arma di bordo
			if p.gun and p.gun ~= "none" and now >= ride.gunCd then
				local target = G.nearestEnemy(u.team, np, 70)
				if target then
					ride.gunCd = now + 0.45
					local from = np + Vector3.new(0, h * 0.7, 0) + ride.facing * ride.radius
					local visual, orient = G.projVisual(p.gun, item.colors[1], 1.2)
					G.launch({
						owner = u,
						pos = from,
						vel = (G.pos(target) - from).Unit * 140,
						radius = 0.8,
						life = 1.5,
						visual = visual,
						orient = orient,
						dmg = item.d * 0.4,
						fx = item.fx,
						onLand = p.gun == "rocket" and function(pr, pos)
							G.explode(u, pos, 8, item.d * 0.5, { fx = item.fx })
						end or nil,
					})
				end
			end
			-- scia
			if p.trail and p.trail ~= "none" and ride.speed > 8 and now >= ride.trailCd and not p.fly then
				ride.trailCd = now + 0.3
				local fxName = TRAIL_FX[p.trail] or "fire"
				local fx = { [fxName] = true }
				local disc = G.zonePart(3, G.fxColor(fx, item.colors[1]), "disc", 0.3)
				disc.Material = Enum.Material.Neon
				G.zone({
					owner = u,
					pos = np + Vector3.new(0, 0.2, 0),
					r = 3,
					time = 3.5,
					every = 0.5,
					dmg = item.d * 0.15,
					fx = fx,
					visual = disc,
					offset = Vector3.new(0, 0, 0),
				})
				disc.CFrame = CFrame.new(np) * CFrame.Angles(0, 0, math.rad(90))
			end
		end, "veicolo")
	end

	return K
end
