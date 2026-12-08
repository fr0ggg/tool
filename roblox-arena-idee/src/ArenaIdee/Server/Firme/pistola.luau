-- PISTOLA (stella A): ogni 4 colpi (e al primo) il colpo d'autore. Fai girare la pistola sul dito
-- mentre un mirino dorato segna il bersaglio, poi parte un proiettile lento (cinematica che lo segue)
-- che rimbalza fino a 3 nemici con un "PING!" ciascuno; alla fine il caricatore vola via e si ricarica.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 60)

	-- la pistola in mano gira sul dito (ruota la saldatura della mano)
	local function twirl(ps, time)
		local held = ps.held
		local root = held and held.PrimaryPart
		local weld = root and root:FindFirstChild("HoldWeld")
		if not weld then
			return
		end
		local base = weld.C0
		S.anim(time, function(a)
			if weld.Parent then
				weld.C0 = base * CFrame.Angles(S.ease.inOut(a) * math.pi * 6, 0, 0)
			end
		end, function()
			if weld.Parent then
				weld.C0 = base
			end
		end)
	end

	local function nextTarget(u, pos, hit)
		local list = G.targets(u.team, pos, 28)
		for i = 1, #list do
			if not hit[list[i].u] then
				return list[i].u
			end
		end
		return nil
	end

	-- proiettile che rimbalza: ogni tratto ha il suo avviso (>= 0,5 s) dove arrivera'
	local function ricochet(u, w, item, from, to)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local bullet = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 5 })
		local hit = {}
		local hits = 0
		local function leg(a, b, time)
			S.fx("line", { from = a, to = b, c = c, w = 0.15 })
			S.anim(time, function(t)
				if bullet.Parent then
					bullet.CFrame = CFrame.new(a:Lerp(b, t))
				end
			end, function()
				if not (bullet.Parent and u.alive) then
					S.remove(bullet)
					return
				end
				local g = S.ground(b)
				local n, list = S.hit(u, g, 3, 8 * k, { knock = 20, fx = item.fx, skip = hit, bag = w })
				for i = 1, #list do
					hit[list[i].u] = true
				end
				S.fx("beamhit", { pos = b, c = c })
				S.say(b + UP * 2, n > 0 and "PING!" or "TING!", c, 0.7)
				if n > 0 then
					hits = hits + 1
				end
				local nt = hits < 3 and nextTarget(u, b, hit) or nil
				if not nt then
					-- ultimo rimbalzo a terra e via
					S.fx("muzzle", { pos = g, c = c })
					S.fly(bullet, b, g + UP * 0.3 + G.flatDir(a, b) * 6, 0.4, 3, function()
						S.fade(bullet, 0.3)
					end)
					return
				end
				local np = G.pos(nt)
				S.warn(S.ground(np), 3, 0.5, c)
				leg(b, np, 0.5)
			end)
		end
		leg(from, to, 0.4)
	end

	local function trickShot(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 80)
		local first = G.nearestEnemy(u.team, aim, 10)
		local to = first and G.pos(first) or aim
		local c = G.fxColor(item.fx, GOLD)
		-- 1) giro sul dito + mirino (avviso 0,6 s)
		twirl(ps, 0.6)
		S.say(u.model, "OCCHIO...", c, 0.7)
		S.warn(S.ground(to), 3, 0.6, c)
		local muzzle = G.muzzle and G.muzzle(u) or (u.root.Position + UP * 1.5)
		S.fx("line", { from = muzzle, to = to, c = c, w = 0.08 })
		local d = to - muzzle
		local side = Vector3.new(-d.Z, 0, d.X)
		if side.Magnitude > 0.01 then
			side = side.Unit
		else
			side = Vector3.new(1, 0, 0)
		end
		S.cine(u, {
			title = "PING PING PING!",
			c = c,
			shots = {
				{ from = muzzle + side * 3 + UP * 0.5 - d.Unit * 2, at = muzzle, t = 0.7, fov = 45 },
				{ from = muzzle - d.Unit * 4 + UP * 1.5, to = to - d.Unit * 6 + UP * 1.5, at = to, t = 1.1, fov = 60 },
			},
		})
		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				local m = G.muzzle and G.muzzle(u) or (u.root.Position + UP * 1.5)
				S.fx("muzzle", { pos = m, c = c })
				S.say(u.model, "BANG!", c, 0.6)
				ricochet(u, w, item, m, to)
			end },
			-- 2) il caricatore vola via, clic e ricarica
			{ 1.0, function()
				if not (u.alive and u.root) then
					return
				end
				local p = u.root.Position + UP * 0.5
				local mag = S.part({ size = Vector3.new(0.35, 0.8, 0.5), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = 2.5 })
				local back = -S.dir(u, ps.aim)
				S.fly(mag, p, S.ground(p + back * 5 + Vector3.new(-back.Z, 0, back.X) * 2) + UP * 0.2, 0.6, 4, function()
					S.fade(mag, 0.8)
				end, 3)
				S.say(u.model, "CLIC-CLAC!", Color3.new(1, 1, 1), 0.8)
			end },
		})
		item.ready = G.now() + 1.6
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return trickShot(ps, item, w)
		end,
	}
end
