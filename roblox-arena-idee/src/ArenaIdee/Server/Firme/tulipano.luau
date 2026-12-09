-- TULIPANO (stella G, shield): il petalo-scudo resta, e davanti a te spunta un tulipano gigante ancora
-- chiuso a bocciolo. Per un attimo il bocciolo si "mangia" i proiettili nemici che gli arrivano vicino
-- ("GNAM!"). Poi trema, a terra si accende il ventaglio rosso e "SBOCCIA!": i petali si spalancano di
-- colpo e sparano avanti una ventata di polline che respinge i nemici, piu' forte per ogni colpo mangiato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 60)
	local STEM = Color3.fromRGB(60, 150, 60)
	local POLLEN = Color3.fromRGB(255, 220, 80)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local pc = item.colors[1] or RED
		local c = G.fxColor(item.fx, POLLEN)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local dir = S.dir(u, ps.aim)
		local base = S.ground(G.pos(u) + dir * 4)
		local H = 4 * sz
		local top = base + UP * H
		S.part({ shape = "Cylinder", size = Vector3.new(H, 0.5, 0.5), color = item.colors[2] or STEM, life = 3.2,
			cf = CFrame.new(base + UP * (H / 2)) * CFrame.Angles(0, 0, math.rad(90)) })
		local petals = {}
		for i = 1, 4 do
			petals[i] = S.part({ size = Vector3.new(1.6, 2.8, 0.3) * sz, color = pc, mat = "Fabric", life = 3.2 })
		end
		local st = { open = 0, shake = 0, eaten = 0 }
		local function put()
			for i = 1, 4 do
				local p = petals[i]
				if p.Parent then
					local yaw = (i - 1) * math.pi / 2 + st.shake
					local tilt = math.rad(8 + 75 * st.open)
					p.CFrame = CFrame.new(top) * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 0, -0.5 * sz)
						* CFrame.Angles(-tilt, 0, 0) * CFrame.new(0, 1.3 * sz, 0)
				end
			end
		end
		put()
		S.say(top + UP * 2, "GNAM GNAM?", pc, 0.8)
		-- il bocciolo mangia i proiettili vicini
		S.loop(function(dt, t)
			if not (u.alive and petals[1].Parent) or t > 1.5 then
				return false
			end
			local list = S.projectiles(u, top, 8 * sz)
			for i = 1, #list do
				S.absorb(list[i])
				st.eaten = st.eaten + 1
				S.show("label", top + UP * 2, { tx = "GNAM!", c = pc, size = 0.7 })
			end
			return true
		end, 1.6)
		local from, d
		S.seq({
			-- trema e si accende il ventaglio (avviso fermo)
			{ 0.7, function()
				if not u.alive then
					return
				end
				from = S.ground(top)
				local e = S.enemy(u, 40)
				d = e and G.flatDir(from, G.pos(e)) or dir
				S.fx("cone", { c = c, dir = d, from = from + UP * 0.2, range = 20 })
				S.warn(from + d * 11, 9, 0.8, pc)
				S.anim(0.8, function(a)
					st.shake = math.sin(a * 40) * 0.12
					put()
				end)
			end },
			-- SBOCCIA!
			{ 1.5, function()
				if not (u.alive and from) then
					return
				end
				S.anim(0.2, function(a)
					st.open = S.ease.back(a)
					st.shake = 0
					put()
				end)
				local bonus = math.min(st.eaten, 4)
				S.show("label", top + UP * 3, { tx = "SBOCCIA!", c = pc, size = 1.2 + bonus * 0.1 })
				S.show("confetti", top + UP, { c = c, c2 = pc, n = 20 })
				S.fx("cone", { c = c, dir = d, from = top, range = 20 })
				S.cone(u, from, d, 20, 50, (8 + bonus * 3) * k, { knock = 45, up = 10, fx = item.fx, bag = bag })
			end },
			-- i petali cadono
			{ 2.5, function()
				for i = 1, 4 do
					local p = petals[i]
					if p.Parent then
						S.fly(p, p.Position, S.ground(p.Position + Vector3.new(math.random() * 4 - 2, 0, math.random() * 4 - 2)) + UP * 0.2, 0.5, 1, function()
							S.fade(p, 0.3)
						end)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
