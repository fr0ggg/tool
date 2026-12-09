-- NO (stella E, scudo): lo specchio che rimanda i colpi resta. In piu' alzi il palmo e davanti a te si
-- pianta un cartellone rosso "NO!" su un palo. Il cartello scuote la testa ("NO, NO, NO!") e se qualcuno
-- ti colpisce in quel momento si gira verso di lui. Poi a terra si accende la striscia rossa e il
-- cartellone si abbatte in avanti come una sbarra: chi c'e' sotto si prende il timbro "RESPINTO!" e
-- vola via. Alla fine il cartello si piega e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 30, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local POLE = Color3.fromRGB(150, 150, 160)

	local function refuse(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		local L = 13 * math.clamp(item.size or 1, 0.8, 1.4)
		local t0 = u.lastHit or 0
		local e = S.enemy(u, 40)
		local dir = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u)
		local base = S.ground(G.pos(u) + dir * 3)
		-- palo, cartello rosso e la sbarra bianca della scritta
		local pole = S.part({ size = Vector3.new(0.4, L, 0.4), color = POLE, mat = "Metal", life = 3.4 })
		local sign = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.4, 4.4), color = c, life = 3.4 })
		local bar = S.part({ size = Vector3.new(3, 0.8, 0.5), color = WHITE, life = 3.4 })
		local tilt, turn = 0, 0
		local function put()
			local cf = S.face(base, dir) * CFrame.Angles(0, turn, 0) * CFrame.Angles(-tilt, 0, 0)
			pole.CFrame = cf * CFrame.new(0, L / 2, 0)
			sign.CFrame = cf * CFrame.new(0, L - 1.5, 0) * CFrame.Angles(0, math.pi / 2, 0)
			bar.CFrame = cf * CFrame.new(0, L - 1.5, -0.3)
		end
		S.say(u.model, "NO!", c, 0.8)
		S.fx("thud", { pos = base, r = 2 })
		-- spunta da terra (0,3 s) e scuote la testa; se ti colpiscono si gira verso chi l'ha fatto
		local sinkY = L
		S.anim(0.3, function(a)
			sinkY = L * (1 - S.ease.back(a))
			if pole.Parent then
				put()
				pole.CFrame = pole.CFrame - UP * sinkY
				sign.CFrame = sign.CFrame - UP * sinkY
				bar.CFrame = bar.CFrame - UP * sinkY
			end
		end)
		S.seq({
			{ 0.3, function()
				S.say(sign, "NO, NO, NO!", WHITE, 0.8)
				S.anim(0.6, function(a)
					turn = math.sin(a * math.pi * 6) * 0.35
					if pole.Parent then
						put()
					end
				end)
			end },
			{ 0.9, function()
				if not (u.alive and pole.Parent) then
					return
				end
				turn = 0
				local who = u.lastAttacker
				if (u.lastHit or 0) > t0 and who and who.alive and who ~= u then
					dir = G.flatDir(base, G.pos(who))
					S.show("label", who, { tx = "TU!", c = c })
				end
				put()
				S.warn(base + dir * (L - 1.5), 3, 0.7, c)
				local strip = S.part({ size = Vector3.new(3.5, 0.15, L), cf = S.face(base + dir * (L / 2) + UP * 0.1, dir), color = c, neon = true, transp = 0.55, life = 0.75 })
				S.fade(strip, 0.7)
			end },
			{ 1.6, function()
				if not (u.alive and pole.Parent) then
					return
				end
				S.anim(0.15, function(a)
					tilt = a * math.pi / 2
					if pole.Parent then
						put()
					end
				end, function()
					if not u.alive then
						return
					end
					S.shake(base + dir * L * 0.7, 1.2)
					S.fx("blast", { pos = base + dir * (L - 1.5), r = 3, c = c })
					local n = S.line(u, base + UP, base + dir * L + UP, 3.2, 10 * k, { knock = 70, up = 25, fx = item.fx, bag = bag })
					S.show("label", base + dir * L * 0.7 + UP * 4, { tx = n > 0 and "RESPINTO!" or "NO!", c = c, size = 1.2 })
				end)
			end },
			-- il cartello si piega e sparisce
			{ 2.5, function()
				S.anim(0.6, function(a)
					if pole.Parent then
						local s = 1 - a
						sign.Size = Vector3.new(0.4, 4.4 * s + 0.1, 4.4 * s + 0.1)
						bar.Size = Vector3.new(3 * s + 0.1, 0.8, 0.5)
					end
				end)
				S.fade(pole, 0.7)
				S.fade(sign, 0.7)
				S.fade(bar, 0.7)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			refuse(ps, item)
		end,
	}
end
