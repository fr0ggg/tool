-- CILIEGIA (stella E, dal cielo): "CILIEGINA!" una ciliegia gigante scende dentro un cerchio rosso e si
-- schiaccia a terra lasciando una pozza di succo. Poi rimbalza ancora due volte verso il nemico, ogni volta
-- piu' piccola (perde un morso a ogni botta) e con un cerchio piu' stretto. Al terzo tocco della polpa resta
-- solo il nocciolo, che parte rotolando come un sasso in linea retta ("ROTOLA!") e travolge chi incontra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 20, 40)
	local JUICE = Color3.fromRGB(140, 10, 30)
	local PIT = Color3.fromRGB(215, 175, 120)

	local function splat(at, r)
		S.part({ shape = "Cylinder", size = Vector3.new(0.1, r * 2, r * 2), cf = CFrame.new(at + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = JUICE, transp = 0.3, mat = "Glass", life = 4 })
	end

	local function drop(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local e = G.nearestEnemy(u.team, S.aim(u, rec.ps.aim, 60), 20) or S.enemy(u, 45)
		local at = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
		local R = math.clamp(6 * (item.size or 1), 5, 10)
		local H = math.clamp(5 * (item.size or 1), 4, 9)
		local cherry = S.model(item, { height = H })
		S.remove(cherry, 4.5)
		local s0 = 1
		pcall(function()
			s0 = cherry:GetScale()
		end)
		S.warn(at, R, 1, c)
		S.say(at + UP * 12, "CILIEGINA!", RED, 1)
		local top = at + UP * 40
		S.anim(1, function(a)
			if cherry.Parent then
				S.place(cherry, CFrame.new(top:Lerp(at + UP * (H * 0.4), a * a)))
			end
		end)
		-- i tre tocchi: grande, medio, piccolo
		local spots = { at }
		local sizes = { 1, 0.7, 0.45 }
		local times = { 1, 1.75, 2.4 }
		local function landing(i)
			if not (u.alive and S.alive(rec) and cherry.Parent) then
				return
			end
			local p = spots[i]
			local r = R * sizes[i]
			S.fx("thud", { pos = p, r = r })
			S.shake(p, 1.2 - i * 0.3)
			splat(p, r * 0.8)
			S.show("label", p + UP * 5, { tx = (i == 1) and "SPLAT!" or "BLOP!", c = RED, size = 1.1 - i * 0.2 })
			S.hit(u, p, r, ((i == 1) and 12 or 5) * k, { knock = 20, up = 10, fx = item.fx, bag = rec })
			if i < 3 then
				-- il prossimo rimbalzo va verso il nemico piu' vicino (cerchio piu' stretto)
				local t2 = G.nearestEnemy(u.team, p, 18)
				local nxt = t2 and S.ground(G.pos(t2)) or S.ground(p + G.flatDir(G.pos(u), p) * 6)
				if (nxt - p).Magnitude < 2 then
					nxt = S.ground(p + G.flatDir(G.pos(u), p) * 3)
				end
				spots[i + 1] = nxt
				S.warn(nxt, R * sizes[i + 1], times[i + 1] - times[i], c)
				local hNext = H * sizes[i + 1]
				pcall(function()
					cherry:ScaleTo(s0 * sizes[i + 1])
				end)
				S.fly(cherry, p + UP * (hNext * 0.4), nxt + UP * (hNext * 0.4), times[i + 1] - times[i], 7 - i * 2)
			end
		end
		for i = 1, 3 do
			S.seq({ { times[i], function()
				landing(i)
			end } })
		end
		-- resta il nocciolo: rotola dritto travolgendo chi incontra
		S.seq({
			{ 2.45, function()
				S.remove(cherry)
				if not (u.alive and S.alive(rec)) then
					return
				end
				local p0 = spots[3]
				local dir = G.flatDir(G.pos(u), p0)
				local pit = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.6, 2.2), cf = CFrame.new(p0 + UP * 1.3), color = PIT, mat = "Slate", life = 3 })
				S.say(pit, "ROTOLA!", PIT, 1)
				local trail = S.part({ size = Vector3.new(2.4, 0.1, 18), cf = S.face(p0 + dir * 9 + UP * 0.06, dir), color = PIT, transp = 0.6, neon = true, life = 0.7 })
				S.fade(trail, 0.6)
				local seen, last = {}, p0
				S.seq({ { 0.55, function()
					S.anim(1.2, function(a)
						if not (pit.Parent and u.alive) then
							return
						end
						local p = p0 + dir * (18 * a)
						pit.CFrame = CFrame.new(p + UP * 1.3) * CFrame.fromAxisAngle(Vector3.new(-dir.Z, 0, dir.X), a * 12)
						S.sweep(u, last + UP, p + UP, 1.6, 6 * k, { knock = 30, stun = 0.4, fx = item.fx, bag = rec }, seen)
						last = p
					end, function()
						S.fade(pit, 0.4)
					end)
				end } })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			S.seq({ { 0.2, function()
				drop(rec)
			end } })
		end,
	}
end
