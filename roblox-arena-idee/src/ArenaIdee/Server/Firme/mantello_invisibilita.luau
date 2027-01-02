-- MANTELLO DELL'INVISIBILITA' (stella E, potere): sparisci come sempre, ma dietro di te restano tre
-- lembi di stoffa trasparenti come vetro che svolazzano. Ogni colpo che ricevi ne strappa uno
-- ("STRAPP!") e al terzo ricompari. Se invece colpisci tu per primo: appena un nemico ti passa vicino
-- i lembi gli volano attorno come un vortice di vetro (cerchio d'avviso sotto di lui), poi "SORPRESA!"
-- un colpo doppio e ti riveli, con il mantello che ti ricade sulle spalle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 225, 240)

	local function reveal(u)
		for i = 1, #u.buffs do
			if u.buffs[i].stat == "invis" then
				u.buffs[i].t = G.now()
			end
		end
	end

	local function cloak(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[3] or GLASS
		local time = math.min(7, (item.p and item.p.time) or 7)
		local flaps = {}
		for i = 1, 3 do
			flaps[i] = S.part({ size = Vector3.new(0.9, 3, 0.1), color = c, mat = "Glass", transp = 0.55, life = time + 1 })
		end
		local torn = 0
		local lastHit = u.hitAt or 0
		local mode = "wait"
		S.say(u.model, "SSST...", c, 0.8)
		S.loop(function(dt, t)
			if t > time or not u.alive or mode == "done" then
				for i = 1, 3 do
					if flaps[i].Parent and mode ~= "done" then
						S.fade(flaps[i], 0.4)
					end
				end
				return false
			end
			-- i lembi svolazzano dietro le spalle
			if mode == "wait" then
				for i = 1, 3 do
					local f = flaps[i]
					if f.Parent then
						f.CFrame = u.root.CFrame * CFrame.new((i - 2) * 0.8, 0.3, 0.9) * CFrame.Angles(0.3 + math.sin(t * 6 + i) * 0.25, 0, 0)
					end
				end
			end
			-- un colpo ricevuto strappa un lembo
			if (u.hitAt or 0) > lastHit then
				lastHit = u.hitAt
				torn = torn + 1
				local f = flaps[torn]
				if f and f.Parent then
					S.say(f, "STRAPP!", c, 0.6)
					S.fly(f, f.Position, f.Position + Vector3.new(math.random(-4, 4), 5, math.random(-4, 4)), 0.6, 2, function()
						S.remove(f)
					end)
				end
				if torn >= 3 then
					reveal(u)
					S.say(u.model, "OPS, MI VEDONO!", Color3.new(1, 1, 1), 1)
					return false
				end
			end
			-- colpo a sorpresa: il primo nemico vicino
			if mode == "wait" and t > 0.3 then
				local e = S.enemy(u, 18)
				if e then
					mode = "ambush"
					local P = S.ground(G.pos(e))
					S.warn(P, 3.5, 0.7, c)
					for i = 1, 3 do
						local f = flaps[i]
						if f.Parent then
							S.anim(0.7, function(a)
								if f.Parent then
									local ang = i * 2.1 + a * 12
									local at = P + Vector3.new(math.cos(ang) * 2.5, 2 + a * 1.5, math.sin(ang) * 2.5)
									f.CFrame = CFrame.new(f.Position:Lerp(at, math.min(1, a * 3))) * CFrame.Angles(0, ang, 0.3)
								end
							end)
						end
					end
					G.after(0.7, function()
						if not u.alive then
							return
						end
						mode = "done"
						reveal(u)
						S.show("label", P + UP * 5, { tx = "SORPRESA!", c = c, size = 1.1 })
						S.show("sparkle", P + UP * 2, { c = c, n = 14 })
						S.hit(u, P, 3.5, 2 * 6 * k, { knock = 40, up = 10, fx = item.fx, bag = bag })
						S.say(u.model, "ECCOMI!", Color3.new(1, 1, 1), 0.8)
						for i = 1, 3 do
							local f = flaps[i]
							if f.Parent then
								S.fly(f, f.Position, G.pos(u) + UP * 1.5, 0.4, 2, function()
									S.remove(f)
								end)
							end
						end
					end, "sorpresa")
				end
			end
			return true
		end, time + 0.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cloak(ps, item)
		end,
	}
end
