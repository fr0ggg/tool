-- JET (stella C): un caccia arriva da dietro di te a bassa quota; sul prato si accende la sua rotta.
-- A meta' strada rompe il muro del suono: un disco bianco si allarga attorno all'aereo e "BANG!"
-- stordisce chi sta sotto la rotta. Poi apre la pancia e sgancia tre missili a ricerca con la scia
-- di fumo: curvano verso i nemici (ognuno sul suo cerchio, segnato prima) e scoppiano. Il jet cabra e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SMOKE = Color3.fromRGB(220, 220, 225)
	local RED = Color3.fromRGB(255, 80, 50)

	local function missile(u, rec, from, goal, delay, k, c)
		G.after(delay, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			local m = S.prop("missile", "missile", { Color3.fromRGB(230, 230, 235), RED }, 1.6)
			S.remove(m, 2)
			local start = from
			local t0 = 0
			S.loop(function(dt, t)
				if not (m.Parent and S.alive(rec)) then
					S.remove(m)
					return false
				end
				-- curva: prima cade, poi punta il cerchio segnato
				local a = math.min(1, t / 0.9)
				local mid = start + Vector3.new(0, -2, 0) + (goal - start) * 0.3 + UP * 4
				local p = start:Lerp(mid, a):Lerp(mid:Lerp(goal + UP * 0.5, a), a)
				S.place(m, CFrame.lookAt(p, p + (goal - p + UP * 0.01)) * CFrame.Angles(-math.pi / 2, 0, 0))
				if t >= t0 then
					t0 = t + 0.08
					S.part({ size = Vector3.new(0.7, 0.7, 0.7), shape = "Ball", pos = p, color = SMOKE, transp = 0.4, life = 0.6 })
				end
				if a >= 1 then
					S.remove(m)
					S.boom(u, goal, 4, 7 * k, { knock = 40, c = c, bag = rec })
					return false
				end
				return true
			end, 2)
		end, "missile")
	end

	local function flyby(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		-- il nemico piu' vicino al punto mirato (se no, davanti)
		local aimAt = S.aim(u, rec.ps.aim, 60)
		local e = G.nearestEnemy(u.team, aimAt, 15)
		local mid = e and S.ground(G.pos(e)) or S.ground(aimAt)
		local flat = G.flatDir(G.pos(u), mid)
		if flat.Magnitude < 0.1 then
			flat = dir
		end
		local alt = 9
		local a0 = mid - flat * 45 + UP * alt
		local a1 = mid + flat * 45 + UP * (alt + 20)
		-- la rotta a terra (avviso del BANG)
		for i = -2, 2 do
			S.warn(S.ground(mid + flat * (i * 6)), 4, 1.2, SMOKE)
		end
		local jet = S.model(item, { height = 4 })
		S.place(jet, CFrame.lookAt(a0, a0 + flat))
		S.say(G.pos(u) + UP * 4, "ARRIVA!", SMOKE, 0.8)
		local boomed = false
		S.anim(2.4, function(a)
			if not jet.Parent then
				return
			end
			local p = a0:Lerp(mid + UP * alt, math.min(1, a * 2))
			if a > 0.5 then
				p = (mid + UP * alt):Lerp(a1, (a - 0.5) * 2)
			end
			S.place(jet, CFrame.lookAt(p, p + flat + UP * (a > 0.5 and 0.4 or 0)))
			-- il muro del suono a meta' rotta (1,2 s: l'avviso e' finito)
			if not boomed and a >= 0.5 then
				boomed = true
				local disc = S.part({ size = Vector3.new(0.3, 4, 4), shape = "Cylinder", color = SMOKE, transp = 0.3, life = 0.6 })
				S.anim(0.5, function(b)
					if disc.Parent then
						local s = 4 + b * 22
						disc.Size = Vector3.new(0.3, s, s)
						disc.CFrame = CFrame.lookAt(p, p + flat) * CFrame.Angles(0, math.pi / 2, 0)
						disc.Transparency = 0.3 + 0.7 * b
					end
				end)
				S.show("label", p + UP * 3, { tx = "BANG!", c = SMOKE })
				S.show("shake", mid, { r = 30, size = 1.2 })
				if u.alive then
					S.line(u, S.ground(mid - flat * 12), S.ground(mid + flat * 12), 4, 4 * k, { knock = 10, stun = 0.8, bag = rec })
				end
				-- tre missili a ricerca, ognuno col suo cerchio
				local foes = G.targets(u.team, mid, 30)
				for i = 1, 3 do
					local o = foes[i] and foes[i].u or (foes[1] and foes[1].u)
					local fb = S.ground(mid + Vector3.new(-flat.Z, 0, flat.X) * ((i - 2) * 6) + flat * 6)
					local at = o and S.ground(G.pos(o)) or fb
					S.warn(at, 4, 0.9 + i * 0.15, c)
					missile(u, rec, p - UP * 1.5, at, i * 0.15, k, c)
				end
			end
		end, function()
			if jet.Parent then
				S.fade(jet, 0.3)
			end
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			flyby(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end
