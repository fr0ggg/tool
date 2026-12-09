-- VASCA DA BAGNO (stella E, cavalcatura): la vasca spunta davanti a te su quattro zampe di leone dorate,
-- piena di schiuma, con una paperella di gomma sul bordo che fa da capitano. Prima di ogni carica la
-- paperella grida "QUA!" e per terra si accende la corsia (0,6 s): la vasca parte sgambettando e travolge,
-- lasciando dietro una scia di bolle di schiuma che scoppiano ("POP!") su chi ci passa. Dopo tre cariche
-- si ribalta di lato "SPLASH!": l'acqua rovesciata spinge via chi e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local FOAM = Color3.fromRGB(245, 250, 255)
	local DUCK = Color3.fromRGB(255, 215, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6.8
			rec.expires = G.now() + 6.8
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(90, 180, 255))
			local tub = S.model(item, { height = 2.6 * math.max(1, math.sqrt(item.size or 1)) })
			S.remove(tub, 6.6)
			local h = S.height(tub)
			local pos = S.ground(G.pos(u) + dir * 5)
			S.place(tub, S.face(pos, dir))
			local paws = S.legs(tub, { n = 4, len = 1.1, color = GOLD, thick = 0.45, stride = 18 })
			local duck = S.prop("toy", "duck", { DUCK, Color3.fromRGB(255, 140, 30) }, 0.9)
			S.remove(duck, 6.6)
			local foam = S.part({ size = Vector3.new(h * 1.6, 0.5, h * 0.9), shape = "Ball", color = FOAM, transp = 0.15, life = 6.6 })
			local bubbles = {}
			local fwd = dir
			-- la paperella e la schiuma seguono la vasca; le bolle scoppiano su chi le tocca
			S.loop(function(dt, t)
				if not (S.alive(rec) and tub.Parent) then
					return false
				end
				local cf = S.cf(tub)
				S.place(duck, cf * CFrame.new(0, h * 0.75, -h * 0.75) * CFrame.Angles(0, math.sin(t * 6) * 0.3, 0))
				foam.CFrame = cf * CFrame.new(0, h * 0.62 + math.sin(t * 5) * 0.05, 0)
				for i = #bubbles, 1, -1 do
					local b = bubbles[i]
					if not b.p.Parent then
						table.remove(bubbles, i)
					elseif G.now() > b.ready and u.alive then
						local n = S.hit(u, b.p.Position, 1.8, 2 * k, { knock = 15, slow = 1, fx = item.fx, bag = rec })
						if n > 0 then
							S.show("label", b.p.Position + UP * 2, { tx = "POP!", c = c, size = 0.6 })
							S.fx("pop", { pos = b.p.Position, r = 2, c = FOAM })
							S.remove(b.p)
							table.remove(bubbles, i)
						end
					end
				end
				return true
			end, 6.6)

			local function charge(n, last)
				if not (S.alive(rec) and u.alive and tub.Parent) then
					return
				end
				local from = S.ground(S.cf(tub).Position)
				local e = S.enemy(u, 55)
				local goal = e and S.ground(G.pos(e)) or S.ground(from + fwd * 18)
				fwd = G.flatDir(from, goal)
				local to = S.ground(goal + fwd * 5)
				S.place(tub, S.face(from + UP * 1.1, fwd))
				S.say(duck, "QUA!", DUCK, 0.6)
				S.fx("line", { from = from + UP * 0.3, to = to + UP * 0.3, c = c, w = 0.6 })
				S.warn(to, 3, 0.6, c)
				G.after(0.6, function()
					if not (S.alive(rec) and u.alive and tub.Parent) then
						return
					end
					paws.moving = true
					local seen, prev, drop = {}, from + UP * 2, 0
					S.anim(0.5, function(a, dt)
						if not tub.Parent then
							return
						end
						local p = S.ground(from:Lerp(to, a))
						S.place(tub, S.face(p + UP * 1.1, fwd) * CFrame.Angles(0, 0, math.sin(a * 30) * 0.05))
						S.sweep(u, prev, p + UP * 2, 2.6, 7 * k, { knock = 40, up = 15, fx = item.fx, bag = rec }, seen)
						prev = p + UP * 2
						drop = drop + (dt or 0.03)
						if drop > 0.12 and #bubbles < 12 then
							drop = 0
							local b = S.part({ size = Vector3.new(1.4, 1.4, 1.4), shape = "Ball", color = FOAM, transp = 0.35, pos = p + UP * 0.8 - fwd * h, life = 3 })
							-- la bolla si "arma" dopo mezzo secondo (si vede prima di scoppiare)
							bubbles[#bubbles + 1] = { p = b, ready = G.now() + 0.5 }
						end
					end, function()
						paws.moving = false
						if last then
							S.warn(to, 6, 0.7, c)
							S.say(tub, "OPS...", c, 0.6)
							G.after(0.7, function()
								if not (S.alive(rec) and u.alive and tub.Parent) then
									return
								end
								local base = S.cf(tub)
								S.anim(0.3, function(a)
									if tub.Parent then
										S.place(tub, base * CFrame.Angles(0, 0, a * 1.4))
									end
								end)
								S.hit(u, to, 6, 8 * k, { knock = 55, up = 20, fx = item.fx, bag = rec })
								S.show("label", to + UP * 4, { tx = "SPLASH!", c = c })
								S.show("props", to + UP, { mode = "ball", c = c, c2 = FOAM, n = 14, r = 6, size = 0.6 })
								S.fade(foam, 0.5)
								G.after(1.2, function()
									if tub.Parent then
										S.fade(tub, 0.6)
									end
								end, "vasca via")
							end, "ribalta")
						end
					end)
				end, "carica vasca")
			end
			S.say(tub, "GLU GLU!", c, 0.8)
			S.seq({
				{ 0.3, function() charge(1, false) end },
				{ 1.8, function() charge(2, false) end },
				{ 3.3, function() charge(3, true) end },
			})
		end,
	}
end
