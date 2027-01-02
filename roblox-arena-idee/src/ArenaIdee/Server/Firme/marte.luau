-- MARTE (stella D): il pianeta rosso scende lentamente dal cielo e si ferma sopra l'arena girando su se
-- stesso; una nube di polvere rossa copre il campo ("TEMPESTA DI SABBIA!"). Dal terreno spuntano tre
-- piccoli rover a sei ruote con l'antenna lampeggiante che partono uno dopo l'altro verso il nemico
-- ("BIP BIP!") e gli sbattono contro (il cerchio rosso e' l'avviso). Alla fine Marte lascia cadere un
-- SASSO ROSSO enorme proprio dove si trova il nemico, poi risale e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(190, 80, 45)
	local DUST = Color3.fromRGB(215, 120, 80)
	local METAL = Color3.fromRGB(200, 200, 205)

	-- un rover: scocca + due "cingoli" + antenna; ritorna le parti e una funzione per piazzarlo
	local function rover(c)
		local parts = {
			S.part({ size = Vector3.new(1.6, 0.7, 2.2), color = METAL, mat = "Metal", life = 6 }),
			S.part({ size = Vector3.new(0.5, 0.6, 2.4), color = Color3.fromRGB(40, 40, 40), life = 6 }),
			S.part({ size = Vector3.new(0.5, 0.6, 2.4), color = Color3.fromRGB(40, 40, 40), life = 6 }),
			S.part({ size = Vector3.new(0.35, 0.35, 0.35), shape = "Ball", color = c, neon = true, life = 6 }),
		}
		local offs = { CFrame.new(0, 0.75, 0), CFrame.new(-1, 0.3, 0), CFrame.new(1, 0.3, 0), CFrame.new(0.4, 1.6, 0.6) }
		return parts, function(cf)
			for i = 1, 4 do
				if parts[i].Parent then
					parts[i].CFrame = cf * offs[i]
				end
			end
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RUST)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local hover = S.ground(spot) + UP * 16
			local planet = S.model(item, { height = 6 * math.clamp(item.size or 1, 0.8, 1.6) })
			S.remove(planet, 7)
			local spin = 0
			S.loop(function(dt, t)
				if not (planet.Parent and S.alive(rec)) then
					return false
				end
				spin = spin + dt * 0.8
				local y = 30 * math.max(0, 1 - t / 1.1) ^ 2
				if t > 5.4 then
					y = (t - 5.4) * 40
				end
				S.place(planet, CFrame.new(hover + UP * y) * CFrame.Angles(0.3, spin, 0))
				return t < 6.3
			end, 6.5)
			local target = S.ground(spot + dir * 14)
			local foe
			S.seq({
				{ 0.3, function()
					foe = S.enemy(u, 55)
					if foe then
						target = S.ground(G.pos(foe))
					end
				end },
				{ 1.1, function()
					if not S.alive(rec) then
						return
					end
					S.fx("cloud", { c = DUST, pos = S.ground(spot), r = 22, time = 4.5 })
					S.show("tint", planet, { c = c, dur = 1 })
					S.say(planet, "TEMPESTA DI SABBIA!", DUST, 1.2)
					if foe and foe.alive then
						target = S.ground(G.pos(foe))
					end
					-- tre rover escono da terra e corrono verso il nemico, uno dopo l'altro
					for i = 1, 3 do
						local ang = (i - 2) * 0.9
						local start = S.ground(S.ground(spot) + Vector3.new(math.cos(ang) * dir.X - math.sin(ang) * dir.Z, 0, math.sin(ang) * dir.X + math.cos(ang) * dir.Z) * 4)
						local goal = target + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2
						G.after((i - 1) * 0.35, function()
							if not S.alive(rec) then
								return
							end
							local parts, put = rover(c)
							S.fx("uproot", { pos = start, r = 1.5 })
							S.warn(goal, 3, 1.0, c)
							S.say(parts[1], "BIP BIP!", c, 1)
							local d = G.flatDir(start, goal)
							S.anim(1.0, function(a)
								local p = S.ground(start:Lerp(goal, a))
								put(CFrame.lookAt(p, p + d) * CFrame.new(0, math.abs(math.sin(a * 25)) * 0.15, 0))
								parts[4].Color = (math.floor(a * 10) % 2 == 0) and c or METAL
							end, function()
								for j = 1, 4 do
									S.remove(parts[j])
								end
								if not S.alive(rec) then
									return
								end
								S.fx("pop", { pos = goal + UP, r = 3, c = c })
								S.show("props", goal + UP, { c = METAL, n = 5, mode = "cube" })
								S.hit(u, goal, 3, 5 * k, { knock = 25, fx = item.fx, bag = rec })
							end)
						end, "marte")
					end
				end },
				-- il sasso rosso enorme
				{ 3.5, function()
					if not S.alive(rec) then
						return
					end
					if foe and foe.alive then
						target = S.ground(G.pos(foe))
					end
					local r = 6
					S.warn(target, r, 1.0, c)
					S.say(target + UP * 4, "SASSO IN ARRIVO!", DUST, 1)
					local rock = S.part({ size = Vector3.new(5, 5, 5), shape = "Ball", color = c, mat = "Slate", life = 3 })
					local from = hover + UP * 0.5
					S.fly(rock, from, target + UP * 2.5, 1.0, 0, function()
						if not S.alive(rec) then
							S.remove(rock)
							return
						end
						S.fx("crater", { pos = target, r = r })
						S.shake(target, 2)
						S.hit(u, target, r, 16 * k, { knock = 50, up = 30, fx = item.fx, bag = rec })
						S.show("label", target + UP * 5, { tx = "SBADABUM!", c = DUST })
						S.fade(rock, 0.8)
					end, 0.5)
				end },
			})
		end,
	}
end
