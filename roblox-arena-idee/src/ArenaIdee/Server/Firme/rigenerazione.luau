-- RIGENERAZIONE (stella F, potere): la cura veloce di sempre resta. In piu' sopra la tua testa si accende
-- una grande croce verde che si spezza in quattro crocette e ti gira attorno. Poi le crocette si
-- tuffano una dopo l'altra sul nemico (cerchio verde d'avviso) come timbri: "PRESTITO!". Ogni timbro
-- gli porta via un po' di vita e una goccia verde torna da te a curarti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(150, 255, 150)

	local function makeCross(size, color)
		local a = S.part({ size = Vector3.new(size, size * 0.3, size * 0.3), color = color, neon = true, life = 3 })
		local b = S.part({ size = Vector3.new(size * 0.3, size, size * 0.3), color = color, neon = true, life = 3 })
		return { a, b }
	end
	local function putCross(cr, cf)
		if cr[1].Parent then
			cr[1].CFrame = cf
			cr[2].CFrame = cf
		end
	end

	local function regen(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local cG = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(40, 200, 70))
		local big = makeCross(3, item.colors[1] or LIGHT)
		local small = {}
		local state = { split = 0, gone = {} }
		S.say(u.model, "RIPARAZIONE!", cG, 0.8)
		S.show("sparkle", u, { c = cG, n = 10 })
		S.loop(function(dt, t)
			if not (u.alive and u.root) then
				return false
			end
			local top = u.root.Position + UP * 5
			if big[1].Parent then
				putCross(big, CFrame.new(top) * CFrame.Angles(0, t * 4, 0))
			end
			for i = 1, #small do
				if not state.gone[i] then
					local ang = i * math.pi / 2 + t * 3
					local p = u.root.Position + UP * (1.5 + math.sin(t * 5 + i) * 0.5) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4 * state.split
					putCross(small[i], CFrame.new(p) * CFrame.Angles(0, -ang, 0))
				end
			end
			return t < 3
		end, 3)
		S.seq({
			{ 0.4, function()
				for i = 1, 2 do
					S.remove(big[i])
				end
				S.flash(u.root.Position + UP * 5, cG, 4)
				for i = 1, 4 do
					small[i] = makeCross(1.4, cG)
				end
				S.anim(0.3, function(a)
					state.split = S.ease.back(a)
				end)
			end },
			{ 0.8, function()
				local e = S.enemy(u, 45)
				if not (e and u.alive) then
					return
				end
				local lock = S.ground(G.pos(e))
				S.warn(lock, 3.2, 0.7, cG)
				for i = 1, 4 do
					G.after(0.6 + (i - 1) * 0.18, function()
						if not (u.alive and small[i] and small[i][1].Parent) then
							return
						end
						state.gone[i] = true
						local cr = small[i]
						local from = cr[1].Position
						S.anim(0.18, function(a)
							local p = from:Lerp(lock + UP * 1.5, a) + UP * (6 * a * (1 - a))
							putCross(cr, CFrame.new(p) * CFrame.Angles(a * 6, 0, 0))
						end, function()
							S.remove(cr[1])
							S.remove(cr[2])
							if not u.alive then
								return
							end
							S.fx("pop", { pos = lock + UP, r = 2, c = cG })
							S.show("label", lock + UP * (3 + i * 0.7), { tx = (i == 4) and "PRESTITO!" or "TAC!", c = cG })
							local n = S.hit(u, lock, 3.2, 3 * k, { knock = (i == 4) and 20 or 4, fx = item.fx, bag = bag })
							if n > 0 then
								local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cG, neon = true, life = 1, pos = lock + UP * 2 })
								S.fly(drop, lock + UP * 2, G.pos(u) + UP, 0.45, 4, function()
									S.remove(drop)
									if u.alive then
										G.heal(u, 3, u)
									end
								end)
							end
						end)
					end, "rigenerazione timbro")
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			regen(ps, item)
		end,
	}
end
