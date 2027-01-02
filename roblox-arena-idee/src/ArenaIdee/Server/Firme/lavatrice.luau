-- LAVATRICE (stella C): una lavatrice cade davanti a te e spalanca l'oblo'. Prima risucchia chi
-- e' vicino verso lo sportello (anello di avviso), poi lo sportello sbatte: chi e' davanti finisce
-- "dentro" la centrifuga. La lavatrice parte a 1400 giri: il cestello gira, lei trema e cammina
-- da sola sul pavimento (come le lavatrici vere!) trascinandosi dietro chi ha preso. Poi "DIN DON":
-- l'oblo' si spalanca e sputa fuori i nemici storditi e profumati, fra bolle di sapone.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOAP = Color3.fromRGB(150, 220, 255)
	local PERFUME = Color3.fromRGB(255, 160, 220)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp((item.size or 0.5) / 0.5, 0.7, 2)
		local c = G.fxColor(item.fx, SOAP)
		local P = S.ground(G.pos(u) + dir * 7)
		local face = dir
		local wm = S.model(item, { height = 3.4 * sz })
		local H = S.height(wm)
		rec.model = wm
		S.warn(P, 3, 0.5, c)
		S.place(wm, S.face(P + UP * 22, face))
		S.fly(wm, P + UP * 22, P, 0.5, 0, function()
			S.fx("thud", { pos = P, r = 4 })
			S.shake(P, 1)
		end)
		-- oblo' (anta sul lato) e cestello che gira
		local DR = H * 0.55
		local door = S.lid(wm, {
			size = Vector3.new(DR, DR, 0.25),
			pos = Vector3.new(0, H * 0.43, -H * 0.46),
			hinge = Vector3.new(-DR * 0.5, 0, 0),
			axis = "y",
			color = item.colors[2] or Color3.fromRGB(180, 210, 230),
			mat = "Glass",
		})
		local drum = S.part({ size = Vector3.new(0.2, DR * 0.85, DR * 0.85), shape = "Cylinder", color = c, neon = true, transp = 0.35, life = 7 })
		rec.bits = { drum }
		local spin, ang, shakeAmt = 1, 0, 0
		local pos = P
		local held = {}
		S.seq({ { 0.5, function()
		S.loop(function(dt)
			if not (S.alive(rec) and wm.Parent and drum.Parent) then
				return false
			end
			ang = ang + dt * spin
			local jig = CFrame.new(math.sin(ang * 3.1) * shakeAmt, math.abs(math.sin(ang * 2.3)) * shakeAmt, 0) * CFrame.Angles(0, math.sin(ang * 1.7) * shakeAmt * 0.3, 0)
			S.place(wm, S.face(pos, face) * jig)
			drum.CFrame = S.cf(wm) * CFrame.new(0, H * 0.43, -H * 0.4) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(ang, 0, 0)
			-- chi e' "dentro" resta incollato allo sportello
			local doorAt = pos + face * (H * 0.7) + UP
			for t, _ in pairs(held) do
				if t.alive then
					local d = doorAt - G.pos(t)
					G.pull(t, Vector3.new(d.X, 0, d.Z) * math.min(1, dt * 8))
				end
			end
			return true
		end, 7)
		end } })

		S.seq({
			{ 0.6, function()
				if not (S.alive(rec) and wm.Parent) then
					return
				end
				local e = u.alive and S.enemy(u, 40)
				face = e and G.flatDir(P, G.pos(e)) or dir
				door:open(0.35, 110)
				S.say(wm, "LAVAGGIO RAPIDO!", SOAP, 1.2)
				S.warn(P + face * 3, 9, 0.8, c)
				S.show("ring", P + UP, { c = SOAP, r = 9 })
				spin = 6
			end },
			-- risucchio verso l'oblo'
			{ 1.4, function()
				if not (S.alive(rec) and wm.Parent) then
					return
				end
				S.loop(function(dt, t)
					if t > 1.2 or not (S.alive(rec) and u.alive) then
						return false
					end
					local doorAt = pos + face * (H * 0.7)
					local list = G.targets(u.team, doorAt, 10)
					for i = 1, #list do
						local d = doorAt - G.pos(list[i].u)
						d = Vector3.new(d.X, 0, d.Z)
						if d.Magnitude > 1.5 then
							G.pull(list[i].u, d.Unit * 12 * dt)
						end
					end
					return true
				end, 2)
			end },
			{ 1.9, function()
				if S.alive(rec) and wm.Parent then
					S.warn(S.ground(pos + face * (H * 0.7)), 4, 0.7, c)
					S.show("bubble", wm, { tx = "TUTTI DENTRO!", c = SOAP, dur = 1 })
				end
			end },
			-- SBAM: lo sportello si chiude e parte la centrifuga
			{ 2.6, function()
				if not (S.alive(rec) and wm.Parent) then
					return
				end
				local doorAt = pos + face * (H * 0.7)
				local _, got = S.hit(u, doorAt, 4, 4 * k, { fx = item.fx, knock = 0, bag = rec })
				for i = 1, #got do
					held[got[i].u] = true
					S.status(got[i].u, "grab", 1.8, 1, u)
				end
				door:close(0.12)
				spin, shakeAmt = 30, 0.25 * sz
				S.show("meter", wm, { tx = "CENTRIFUGA 1400", c = SOAP, dur = 1.6 })
				S.show("label", P + UP * (H + 3), { tx = "SBAM!", c = SOAP })
			end },
			-- giri: danno a ogni giro e la lavatrice cammina tremando
			{ 2.7, function()
				S.loop(function(dt, t)
					if t > 1.6 or not (S.alive(rec) and wm.Parent) then
						return false
					end
					pos = S.ground(pos + face * 2.5 * dt)
					return true
				end, 2)
			end },
			{ 3.2, function()
				if S.alive(rec) then
					for t, _ in pairs(held) do
						S.hitOne(u, t, 3 * k, { fx = item.fx, knock = 0, bag = rec })
					end
					S.show("props", wm, { c = Color3.new(1, 1, 1), n = 8, mode = "ball", size = 0.5 })
				end
			end },
			{ 3.8, function()
				if S.alive(rec) then
					for t, _ in pairs(held) do
						S.hitOne(u, t, 3 * k, { fx = item.fx, knock = 0, bag = rec })
					end
				end
			end },
			-- DIN DON: fuori, storditi e profumati
			{ 4.4, function()
				if not (S.alive(rec) and wm.Parent) then
					return
				end
				spin, shakeAmt = 2, 0
				door:open(0.15, 120)
				S.say(wm, "DIN DON!", PERFUME, 1)
				local doorAt = pos + face * (H * 0.7)
				for t, _ in pairs(held) do
					if t.alive then
						S.hitOne(u, t, 6 * k, { fx = item.fx, knock = 10, bag = rec })
						G.knock(t, face * 60 + UP * 30)
						S.status(t, "confuse", 2, 1, u)
					end
				end
				held = {}
				S.show("smoke", doorAt, { c = PERFUME, n = 6 })
				S.show("sparkle", doorAt, { c = PERFUME, n = 12 })
				S.show("label", doorAt + UP * 4, { tx = "PROFUMATO!", c = PERFUME })
			end },
			{ 5.3, function()
				if wm.Parent then
					door:close(0.3)
					S.show("props", wm, { c = SOAP, n = 6, mode = "ball", size = 0.6 })
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
