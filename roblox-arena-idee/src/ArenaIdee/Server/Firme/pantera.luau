-- PANTERA (stella D, potere): oltre alla forma da belva, diventi un'ombra: sparisci e restano solo due
-- occhi gialli che galleggiano e sbattono le palpebre. Due volte gli occhi si stringono sul nemico piu'
-- vicino (cerchio d'avviso 0,6 s), la pantera balza fuori in silenzio, gli atterra sulle spalle ("ZAC!",
-- lo stordisce) e si dissolve di nuovo nel buio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EYE = Color3.fromRGB(255, 220, 40)
	local DARK = Color3.fromRGB(25, 20, 35)

	local function shadow(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, EYE)
		local time = math.clamp((item.p and item.p.time) or 9, 6, 9)
		local narrow = 0
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c, neon = true, life = time + 0.5 })
		end
		local function hide(secs)
			G.buff(u, "invis", 1, secs)
			S.show("smoke", u, { c = DARK, n = 8 })
		end
		hide(1.6)
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > time then
				S.remove(eyes[1])
				S.remove(eyes[2])
				return false
			end
			local blink = (t % 2.2 < 0.12) and 0.08 or 1
			local h = math.max(0.06, 0.45 * blink * (1 - narrow * 0.7))
			local base = u.root.CFrame * CFrame.new(0, 1.6, -0.8)
			for i = 1, 2 do
				eyes[i].Size = Vector3.new(0.45, h, 0.45)
				eyes[i].CFrame = base * CFrame.new((i - 1.5) * 0.6, 0, 0)
			end
			return true
		end, time + 0.2)

		for i = 1, 2 do
			local t0 = 1.6 + (i - 1) * 3.4
			S.seq({
				{ t0, function()
					if not (u.alive and u.root) then
						return
					end
					local e = S.enemy(u, 30)
					if not e then
						return
					end
					local lock = S.ground(G.pos(e))
					narrow = 1
					S.warn(lock, 4, 0.6, c)
					S.say(eyes[1], "...", c, 0.6)
					G.after(0.6, function()
						narrow = 0
						if not (u.alive and u.root) then
							return
						end
						local from = G.pos(u)
						S.fx("blink", { from = from, to = lock + UP * 3, c = DARK })
						G.motion(u, "dash", (lock - from) / 0.3 + UP * 12, 0.3)
						G.after(0.3, function()
							if not u.alive then
								return
							end
							S.fx("pulse", { pos = lock, r = 4, c = DARK })
							S.show("label", lock + UP * 4, { tx = "ZAC!", c = c })
							S.hit(u, lock, 4, 12 * k, { knock = 15, stun = 0.8, fx = item.fx, bag = bag })
							hide(1.5)
						end)
					end)
				end },
			})
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			shadow(ps, item)
		end,
	}
end
