-- CELLULARE (stella B): il telefono fluttua davanti a te, si gira verso i nemici e fa il conto alla
-- rovescia per la foto: "SORRIDI!"... CLICK! Il flash acceca chi e' davanti (stordito). Poi lo schermo
-- si crepa, la batteria si surriscalda (diventa rosso e trema, "BIP BIP!"), lo lanci sul nemico ed
-- esplode in uno sbuffo di fumo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SCREEN = Color3.fromRGB(120, 200, 255)
	local FLASH = Color3.fromRGB(255, 255, 240)
	local HOT = Color3.fromRGB(255, 60, 30)
	local BLACK = Color3.fromRGB(15, 15, 20)
	local SMOKE = Color3.fromRGB(110, 110, 120)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 2 * sz
		local phone = S.model(item, { height = H })
		rec.model = phone
		rec.bits = {}
		local glass = S.part({ size = Vector3.new(H * 0.45, H * 0.8, 0.06), color = SCREEN, neon = true, life = 7 })
		rec.bits[#rec.bits + 1] = glass
		local cracks = {}
		local st = { pos = G.pos(u) + dir * 3 + UP * 1.5, face = dir, heat = 0, follow = true, crack = false, spin = 0 }
		S.loop(function(dt, t)
			if not (S.alive(rec) and phone.Parent) then
				S.remove(glass)
				for _, p in ipairs(cracks) do
					S.remove(p)
				end
				return false
			end
			if st.follow and u.alive then
				st.pos = st.pos:Lerp(G.pos(u) + st.face * 3 + UP * 1.5, math.min(1, dt * 5))
				local e = S.enemy(u, 40)
				if e then
					st.face = G.flatDir(G.pos(u), G.pos(e))
				end
			end
			local j = st.heat * 0.25
			local p = st.pos + Vector3.new((math.random() - 0.5) * j, math.sin(t * 3) * 0.15, (math.random() - 0.5) * j)
			local cf = S.face(p, st.face) * CFrame.Angles(st.spin, 0, 0)
			S.place(phone, cf * CFrame.new(0, -H * 0.5, 0))
			local scr = cf * CFrame.new(0, 0, -H * 0.06)
			glass.CFrame = scr
			glass.Color = SCREEN:Lerp(HOT, st.heat)
			for i = 1, #cracks do
				cracks[i].CFrame = scr * CFrame.new(0, (i - 2) * H * 0.18, -0.05) * CFrame.Angles(0, 0, (i - 2) * 0.7 + 0.3)
			end
			return true
		end, 7)
		S.say(phone, "SORRIDI!", SCREEN, 1)

		S.seq({
			-- 1) conto alla rovescia e avviso davanti
			{ 0.3, function()
				if not (S.alive(rec) and phone.Parent) then
					return
				end
				st.follow = false
				S.show("count", phone, { n = 3, tx = "CLICK!", c = FLASH })
				S.warn(S.ground(st.pos + st.face * 9), 7, 1.1, FLASH)
				rec.flashDir = st.face
			end },
			-- 2) FLASH!
			{ 1.4, function()
				if not (S.alive(rec) and phone.Parent) then
					return
				end
				local from = st.pos
				local d = rec.flashDir or st.face
				S.flash(from, FLASH, 12)
				S.show("flash", from, { c = FLASH, r = 20 })
				S.fx("cone", { from = from, dir = d, range = 17, c = FLASH })
				local n = S.cone(u, from, d, 17, 60, 5 * k, { fx = item.fx, knock = 5, stun = 1.2, bag = rec })
				for _, h in ipairs(G.targets(u.team, from, 17)) do
					local t = h.u
					if G.flatDir(from, G.pos(t)):Dot(d) > 0.5 then
						S.show("tint", t, { c = FLASH, dur = 1.2 })
						if t.model then
							S.say(t.model, "NON VEDO NIENTE!", FLASH, 1)
						end
					end
				end
				S.show("holo", phone, { tx = n > 0 and "FOTO RIUSCITA!" or "MOSSA...", c = SCREEN, dur = 1 })
				st.follow = true
			end },
			-- 3) lo schermo si crepa e la batteria scotta
			{ 2.3, function()
				if not (S.alive(rec) and phone.Parent) then
					return
				end
				for i = 1, 3 do
					cracks[i] = S.part({ size = Vector3.new(0.06, H * 0.5, 0.04), color = BLACK, life = 5 })
					rec.bits[#rec.bits + 1] = cracks[i]
				end
				S.show("label", st.pos + UP * 2, { tx = "CRACK!", c = BLACK })
				S.say(phone, "BATTERIA... BIP BIP!", HOT, 1.2)
				S.anim(1.6, function(a)
					st.heat = a
				end)
			end },
			-- 4) lo lanci sul nemico: avviso dove atterra, poi esplode
			{ 2.9, function()
				if not (S.alive(rec) and phone.Parent and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local land = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + st.face * 14)
				st.follow = false
				S.warn(land, 6, 1.1, HOT)
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(land + UP * 0.6, a) + UP * (5 * 4 * a * (1 - a))
					st.spin = a * math.pi * 4
				end, function()
					st.spin = math.pi / 2
					S.fx("thud", { pos = land, r = 1.5 })
					S.show("count", land + UP, { n = 2, tx = "PUFF!", c = HOT })
				end)
				S.seq({
					{ 1.1, function()
						if not (S.alive(rec) and phone.Parent) then
							return
						end
						S.boom(u, land + UP, 6, 12 * k, { fx = item.fx, knock = 40, c = HOT, bag = rec })
						S.show("smoke", land, { c = SMOKE, n = 8 })
						S.show("label", land + UP * 5, { tx = "PUFF!", c = SMOKE })
						S.shake(land, 1.2)
						phone:Destroy()
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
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
				S.remove(rec.model)
			end
		end,
	}
end
