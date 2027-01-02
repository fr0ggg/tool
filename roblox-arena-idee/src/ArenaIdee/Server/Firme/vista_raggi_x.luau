-- VISTA A RAGGI X (stella D, arma): i raggi normali restano. Al 2o colpo e poi ogni 4 gli occhi
-- diventano due fari verdi ("TI VEDO!"): sopra il nemico mirato compare il suo scheletro, come se lo
-- vedessi dentro, e sotto di lui un cerchio verde (0,7 s, l'avviso). Poi due raggi verdi passano
-- attraverso tutto: chi e' nel cerchio resta "SCHELETRATO!" (lo scheletro gli balla addosso) e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 255, 120)
	local BONE = Color3.fromRGB(240, 240, 225)

	-- scheletro stilizzato (6 parti) che segue getPos() per "time" secondi; wob = quanto balla
	local function skeleton(getPos, time, wob)
		local function bone(size, shape)
			return S.part({ size = size, shape = shape, color = BONE, neon = true, transp = 0.15, life = time + 0.1 })
		end
		local list = {
			{ bone(Vector3.new(1.1, 1.1, 1.1), "Ball"), Vector3.new(0, 1.7, 0) },
			{ bone(Vector3.new(0.25, 2.4, 0.25)), Vector3.new(0, 0.2, 0) },
			{ bone(Vector3.new(1.5, 0.15, 0.25)), Vector3.new(0, 0.8, 0) },
			{ bone(Vector3.new(1.3, 0.15, 0.25)), Vector3.new(0, 0.35, 0) },
			{ bone(Vector3.new(1.1, 0.15, 0.25)), Vector3.new(0, -0.1, 0) },
			{ bone(Vector3.new(1.1, 0.35, 0.35)), Vector3.new(0, -0.9, 0) },
		}
		S.loop(function(dt, t)
			local p = getPos()
			if not p or t > time then
				for i = 1, #list do
					S.remove(list[i][1])
				end
				return false
			end
			for i = 1, #list do
				local sway = math.sin(t * 28 + i) * wob
				list[i][1].CFrame = CFrame.new(p + list[i][2] + Vector3.new(sway, 0, 0)) * CFrame.Angles(0, 0, sway * 0.6)
			end
			return true
		end, time + 0.5)
	end

	local function xray(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local r = 3.5 * math.max(1, math.sqrt(item.size or 1))
		local t = S.enemy(u, 70)
		local at = S.ground(t and G.pos(t) or S.aim(u, ps.aim, 60))
		-- gli occhi diventano fari verdi
		local head = u.model and u.model:FindFirstChild("Head")
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.35), shape = "Ball", color = c, neon = true, life = 1.5 })
		end
		S.loop(function(dt, tt)
			if tt > 1.3 or not (u.alive and u.root and eyes[1].Parent) then
				return false
			end
			local cf = (head and head.Parent and head.CFrame) or (u.root.CFrame * CFrame.new(0, 1.5, 0))
			eyes[1].CFrame = cf * CFrame.new(-0.25, 0.15, -0.55)
			eyes[2].CFrame = cf * CFrame.new(0.25, 0.15, -0.55)
			return true
		end, 1.6)
		S.say(u.model, "TI VEDO!", c, 0.8)
		S.warn(at, r, 0.7, c)
		S.show("spot", at, { c = c, dur = 0.7 })
		if t then
			skeleton(function()
				if t.alive then
					return G.pos(t)
				end
			end, 0.7, 0.05)
		end
		S.seq({
			{ 0.7, function()
				if not (u.alive and u.root) then
					return
				end
				for i = 1, 2 do
					local from = eyes[i].Parent and eyes[i].Position or (G.pos(u) + UP * 1.5)
					S.fx("line", { from = from, to = at + UP * (1.8 + i * 0.4), c = c, w = 0.15, big = true })
				end
				S.fx("beamhit", { pos = at + UP * 2, c = c })
				local n, list = S.hit(u, at, r, 8 * k, { knock = 15, fx = item.fx, bag = w })
				for i = 1, #list do
					local o = list[i].u
					S.status(o, "confuse", 1.5, 1, u)
					S.show("label", G.pos(o) + UP * 4, { tx = "SCHELETRATO!", c = BONE })
					skeleton(function()
						if o.alive then
							return G.pos(o)
						end
					end, 1.2, 0.35)
				end
				if n == 0 then
					S.say(at + UP * 3, "BZZZT!", c, 0.6)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 2 then
				return false
			end
			return xray(ps, item, w)
		end,
	}
end
