-- LETTO A CASTELLO (stella E, costruzione): il letto a castello si monta davanti a te pezzo per pezzo
-- ("TOC TOC!"). Dal piano di sopra parte la BATTAGLIA DI PELUCHE: orsetti morbidi volano ad arco sui
-- nemici vicini (cerchio sotto di loro), "PUF!". Intanto la coperta del letto di sotto si solleva
-- ondeggiando ("VIENI A DORMIRE..."): chi resta troppo vicino viene tirato sotto le coperte e si
-- addormenta un attimo russando ("ZZZ..."). Alla fine il letto si smonta e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLANKET = Color3.fromRGB(70, 110, 200)
	local PLUSH = { Color3.fromRGB(200, 150, 100), Color3.fromRGB(255, 170, 200), Color3.fromRGB(150, 210, 255) }

	local function plush(u, rec, from, t, k, n)
		local to = S.ground(G.pos(t))
		local col = PLUSH[(n % 3) + 1]
		S.warn(to, 2.5, 0.7, col)
		local body = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = col, mat = "Fabric", life = 1.6 })
		local ear1 = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = col, mat = "Fabric", life = 1.6 })
		local ear2 = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = col, mat = "Fabric", life = 1.6 })
		S.anim(0.7, function(a)
			local p = from:Lerp(to + UP, a) + UP * (6 * 4 * a * (1 - a))
			local cf = CFrame.new(p) * CFrame.Angles(a * 9, a * 4, 0)
			body.CFrame = cf
			ear1.CFrame = cf * CFrame.new(-0.5, 0.65, 0)
			ear2.CFrame = cf * CFrame.new(0.5, 0.65, 0)
		end, function()
			S.remove(body)
			S.remove(ear1)
			S.remove(ear2)
			if S.alive(rec) and u.alive then
				S.show("label", to + UP * 3.5, { tx = "PUF!", c = col, size = 0.8 })
				S.fx("poof", { pos = to + UP, r = 2, c = col })
				S.hit(u, to, 2.5, 4 * k, { knock = 15, stun = 0.3, fx = rec.item.fx, bag = rec })
			end
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			dir = dir or S.dir(u)
			local h = 5 * math.clamp(item.size or 1, 0.8, 1.5)
			local at = S.ground(spot or (G.pos(u) + dir * 6))
			local base = S.face(at, dir)
			local bed = S.model(item, { height = h })
			S.remove(bed, 8.5)
			S.fx("build", { pos = at, r = 4, c = item.colors[1] })
			S.anim(0.5, function(a)
				if bed.Parent then
					S.place(bed, base - UP * h * (1 - S.ease.back(a)))
				end
			end)
			S.say(bed, "TOC TOC!", item.colors[1], 0.7)
			-- la coperta del letto di sotto (si alza e ondeggia)
			local cover = S.part({ size = Vector3.new(h * 0.8, 0.2, h * 0.45), color = item.colors[2] or BLANKET, mat = "Fabric", life = 8.2 })
			local lift, n, tick, sleepT = 0, 0, 0, 0
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive and bed.Parent) then
					S.remove(cover)
					return false
				end
				if cover.Parent then
					cover.CFrame = base * CFrame.new(0, h * 0.28 + lift * 0.6, 0) * CFrame.Angles(lift * 0.5 + math.sin(t * 6) * lift * 0.15, 0, 0)
				end
				tick = tick + dt
				sleepT = sleepT + dt
				-- piano di sopra: un peluche ogni 1,2 s sul nemico piu' vicino
				if t > 0.6 and tick >= 1.2 then
					tick = 0
					local e = G.nearestEnemy(u.team, at, 20)
					if e then
						n = n + 1
						plush(u, rec, at + UP * h * 0.9, e, k, n)
						if n == 1 then
							S.say(at + UP * (h + 1), "BATTAGLIA DI PELUCHE!", PLUSH[2], 1)
						end
					end
				end
				-- letto di sotto: la coperta si alza (avviso), dopo 0,7 s tira sotto chi e' vicino
				if t > 1 and sleepT >= 2.5 then
					sleepT = 0
					local near = S.targets(u.team, at, 9)
					if #near > 0 then
						S.say(cover, "VIENI A DORMIRE...", Color3.new(1, 1, 1), 1)
						S.warn(at, 9, 0.7, item.colors[2] or BLANKET)
						S.anim(0.3, function(a)
							lift = a
						end)
						G.after(0.7, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local hit, list = S.hit(u, at, 9, 5 * k, { knock = 0, fx = item.fx, bag = rec })
							for i = 1, #list do
								local o = list[i].u
								G.pull(o, (at - G.pos(o)) * 0.6)
								S.status(o, "sleep", 1, 1, u)
								S.show("glyphs", o, { tx = "Z", c = Color3.new(1, 1, 1), n = 5, mode = "rise", dur = 1.2 })
								S.say(G.pos(o) + UP * 3, "ZZZ...", Color3.new(1, 1, 1), 1.1)
							end
							S.anim(0.4, function(a)
								lift = 1 - a
							end)
						end, "letto")
					end
				end
				if t > 7.4 then
					S.fade(bed, 0.5)
					S.fade(cover, 0.5)
					return false
				end
				return true
			end, 8)
		end,
	}
end
