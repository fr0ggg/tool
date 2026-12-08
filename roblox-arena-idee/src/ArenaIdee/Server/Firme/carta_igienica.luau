-- CARTA IGIENICA (stella B): lanci il rotolo che si srotola in volo lasciando una scia di carta;
-- dove arriva avvolge il nemico come una mummia (fasce bianche, resta incollato). Poi tiri il capo
-- della carta ("TIRA!"): il nemico gira su se' stesso come una trottola e le fasce volano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 245)
	local CORE = Color3.fromRGB(190, 150, 100)
	local SOFT = Color3.fromRGB(200, 225, 255)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local paper = item.colors[1] or PAPER
		local R = math.clamp(3.5 * math.sqrt(sz), 3, 6)
		rec.bits = {}
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 2, 2) * sz, color = paper, life = 7 })
		local core = S.part({ shape = "Cylinder", size = Vector3.new(1.35, 0.7, 0.7) * sz, color = CORE, life = 7 })
		rec.bits[#rec.bits + 1] = roll
		rec.bits[#rec.bits + 1] = core
		local function putRoll(p, spin)
			local cf = CFrame.new(p) * CFrame.Angles(spin, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			roll.CFrame = cf
			core.CFrame = cf
		end
		local hand = G.pos(u) + dir * 2 + UP * 2
		putRoll(hand, 0)
		S.say(u.model, "ROTOLO IN VOLO!", SOFT, 0.9)

		local victim, land
		local bands = {}
		local bst = { spin = 0, speed = 0, h = 1 }
		S.seq({
			-- 1) volo con la scia di carta
			{ 0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				land = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 14)
				S.warn(land, R, 0.6, SOFT)
				local from = roll.Position
				local last = from
				local nextSeg = 0
				S.anim(0.6, function(a)
					if not roll.Parent then
						return
					end
					if e and e.alive and (S.ground(G.pos(e)) - land).Magnitude < 8 then
						land = S.ground(G.pos(e))
					end
					local p = from:Lerp(land + UP * 1.5, a) + UP * (4 * 4 * a * (1 - a))
					putRoll(p, a * 25)
					if a >= nextSeg then
						nextSeg = a + 0.17
						local mid = (last + p) / 2
						local len = (p - last).Magnitude
						if len > 0.3 then
							local strip = S.part({ size = Vector3.new(1, 0.08, len + 0.2), cf = CFrame.lookAt(mid, p), color = paper, life = 2.5 })
							rec.bits[#rec.bits + 1] = strip
						end
						last = p
					end
				end, function()
					-- 2) avvolge come una mummia
					if not S.alive(rec) then
						return
					end
					S.fx("poof", { pos = land + UP, r = R, c = paper })
					local _, list = S.hit(u, land + UP, R, 5 * k, { fx = item.fx, knock = 0, bag = rec })
					for i = 1, #list do
						local t = list[i].u
						S.status(t, "glue", 1.8, 1, u)
						if t.model then
							S.say(t.model, "SONO UNA MUMMIA!", paper, 1.2)
						end
					end
					victim = list[1] and list[1].u
					if victim then
						for j = 1, 3 do
							bands[j] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3) * sz, color = paper, transp = 0.1, life = 4 })
							rec.bits[#rec.bits + 1] = bands[j]
						end
						local vt = victim
						S.loop(function(dt)
							if not (S.alive(rec) and vt.alive and bands[1].Parent) then
								for j = 1, #bands do
									S.remove(bands[j])
								end
								return false
							end
							bst.spin = bst.spin + bst.speed * dt
							local p = G.pos(vt) - UP * ((vt.height or 5) * 0.45)
							for j = 1, 3 do
								if bands[j].Parent then
									bands[j].CFrame = CFrame.new(p + UP * ((vt.height or 5) * (0.2 + j * 0.22) * bst.h)) * CFrame.Angles(0, bst.spin + j, 0) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(0.15 * j, 0, 0)
								end
							end
							return true
						end, 4)
					end
					putRoll(land + UP * 0.6, 0)
				end)
			end },
			-- 3) "TIRA!": la striscia dal tuo braccio al nemico
			{ 1.7, function()
				if not (S.alive(rec) and u.alive and land) then
					return
				end
				local tp = (victim and victim.alive) and S.ground(G.pos(victim)) or land
				local a0 = G.pos(u) + UP
				local b0 = tp + UP * 2
				S.part({ size = Vector3.new(0.9, 0.08, (b0 - a0).Magnitude), cf = CFrame.lookAt((a0 + b0) / 2, b0), color = paper, life = 0.9 })
				S.say(u.model, "TIRA!", SOFT, 0.8)
				S.warn(tp, 3, 0.6, SOFT)
				rec.pullAt = tp
			end },
			-- 4) trottola: gira, le fasce volano via
			{ 2.3, function()
				if not (S.alive(rec) and rec.pullAt) then
					return
				end
				local tp = rec.pullAt
				bst.speed = 30
				local _, list = S.hit(u, tp + UP, 3.2, 10 * k, { fx = item.fx, knock = 20, stun = 1, bag = rec })
				for i = 1, #list do
					local t = list[i].u
					S.status(t, "confuse", 2, 1, u)
					S.show("glyphs", t, { tx = "@", c = SOFT, mode = "spin", dur = 1.5 })
				end
				S.show("label", tp + UP * 5, { tx = "TROTTOLA!", c = SOFT })
				S.anim(0.8, function(a)
					bst.h = 1 + a * 0.8
				end, function()
					for j = 1, #bands do
						if bands[j].Parent then
							S.fade(bands[j], 0.3)
						end
					end
					S.show("props", tp + UP * 2, { c = paper, c2 = SOFT, mode = "cube", n = 8 })
					S.show("label", tp + UP * 3, { tx = "STRAP!", c = paper })
				end)
			end },
			-- 5) il rotolo torna da te
			{ 3.4, function()
				if not (roll.Parent and land) then
					return
				end
				local from = roll.Position
				S.anim(0.6, function(a)
					if roll.Parent then
						local to = u.alive and (G.pos(u) + UP) or from
						putRoll(from:Lerp(to, a), -a * 20)
					end
				end, function()
					S.say(roll, "ROTOLO FINITO!", paper, 0.8)
					S.fade(roll, 0.4)
					S.fade(core, 0.4)
				end)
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
		end,
	}
end
