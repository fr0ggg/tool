-- ASPIRAPOLVERE (stella C): l'aspirapolvere sfreccia fuori da dietro di te, si gira verso il
-- nemico e accende il tubo (barra "ASPIRA" e avviso a cono). Per 2,5 s risucchia chi e' nel cono:
-- lo tira verso la bocchetta, lo rimpicciolisce e lo graffia, mentre il sacchetto sul retro si
-- gonfia sempre di piu'. Alla fine il sacchetto e' troppo pieno: si stacca, vola sul nemico
-- con il conto alla rovescia e... POP! esplode in una nuvola di polvere che spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(170, 160, 150)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 2.5 * sz
		local cBag = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 220, 255))
		local P = S.ground(G.pos(u) + dir * 6)
		local face = dir
		local vac = S.model(item, { height = H })
		rec.model = vac
		-- entra sfrecciando da dietro il giocatore
		local from = S.ground(G.pos(u) - dir * 3)
		S.fly(vac, from, P, 0.4, 0, function()
			S.fx("dash", { model = vac, c = c })
		end)
		local bagR = 1.4 * sz
		local bag = S.part({ size = Vector3.new(bagR, bagR, bagR), shape = "Ball", color = cBag, mat = "Fabric", life = 8 })
		local hose = S.part({ size = Vector3.new(0.5, 0.5, 3) * sz, color = item.colors[2] or Color3.fromRGB(120, 120, 130), life = 8 })
		local mouth = S.part({ size = Vector3.new(1.4, 1.4, 0.3) * sz, color = c, neon = true, transp = 0.3, life = 8 })
		rec.bits = { bag, hose, mouth }
		local wob = 0
		local flying = false
		S.loop(function(dt)
			if not (S.alive(rec) and vac.Parent and bag.Parent) then
				return false
			end
			local cf = S.cf(vac)
			wob = wob + dt
			bag.Size = Vector3.new(bagR, bagR, bagR)
			if flying then
				return true
			end
			bag.CFrame = cf * CFrame.new(0, H * 0.6 + bagR * 0.4, H * 0.35 + bagR * 0.3) * CFrame.new(math.sin(wob * 25) * 0.05 * bagR, 0, 0)
			hose.CFrame = cf * CFrame.new(0, H * 0.25, -H * 0.4 - 1.5 * sz)
			mouth.CFrame = cf * CFrame.new(0, H * 0.25, -H * 0.4 - 3 * sz) * CFrame.Angles(0, 0, wob * 8)
			return true
		end, 8)

		S.seq({
			{ 0.45, function()
				if not (S.alive(rec) and vac.Parent) then
					return
				end
				local e = u.alive and S.enemy(u, 40)
				face = e and G.flatDir(P, G.pos(e)) or dir
				S.place(vac, S.face(P, face))
				S.say(vac, "PULIZIE A FONDO!", cBag, 1.1)
				S.show("meter", vac, { tx = "ASPIRA", c = c, dur = 0.9 })
				S.warn(S.ground(P + face * 6), 4, 0.9, c)
				S.warn(S.ground(P + face * 12), 5, 0.9, c)
			end },
			-- risucchio: 2,5 s
			{ 1.4, function()
				if not (S.alive(rec) and vac.Parent) then
					return
				end
				local shrunk, nextTick, intake = {}, 0, 0
				S.show("label", P + UP * (H + 3), { tx = "VRRRRR!", c = c })
				S.loop(function(dt, t)
					if t > 2.5 or not (S.alive(rec) and vac.Parent and u.alive) then
						return false
					end
					local nose = mouth.Position
					local list = G.targets(u.team, P, 17)
					local tick = t >= nextTick
					if tick then
						nextTick = t + 0.5
						S.fx("cone", { from = nose, dir = face, range = 16, c = c })
					end
					for i = 1, #list do
						local o = list[i].u
						local d = G.pos(o) - nose
						if G.flatDir(P, G.pos(o)):Dot(face) > 0.55 and Vector3.new(d.X, 0, d.Z).Magnitude > 2 then
							G.pull(o, -Vector3.new(d.X, 0, d.Z).Unit * 13 * dt)
							if tick then
								if not shrunk[o] then
									shrunk[o] = true
									S.status(o, "shrink", 2.5, 0.6, u)
									S.show("label", G.pos(o) + UP * 4, { tx = "ZIP!", c = cBag })
								end
								S.hitOne(u, o, 2 * k, { fx = item.fx, knock = 0, bag = rec })
								intake = intake + 1
							end
						end
					end
					-- il sacchetto si gonfia
					bagR = (1.4 + t * 0.35 + intake * 0.2) * sz
					return true
				end, 3)
			end },
			-- troppo pieno! il sacchetto si stacca e vola sul nemico
			{ 4.0, function()
				if not (S.alive(rec) and bag.Parent) then
					return
				end
				local e = u.alive and S.enemy(u, 40)
				local land = e and S.ground(G.pos(e)) or S.ground(P + face * 10)
				S.say(vac, "SACCHETTO PIENO?!", cBag, 1)
				S.show("count", bag, { n = 3, tx = "POP!", c = cBag, c2 = Color3.new(1, 1, 1), dur = 1.2 })
				S.warn(land, 6, 0.9, DUST)
				flying = true
				S.fly(bag, bag.Position, land + UP * 1.5, 0.9, 6, function()
					if not (S.alive(rec) and bag.Parent) then
						return
					end
					local at = bag.Position
					S.boom(u, at, 6, 10 * k, { fx = item.fx, knock = 55, c = DUST, bag = rec })
					S.show("smoke", at, { c = DUST, n = 8 })
					S.show("props", at, { c = DUST, n = 14, mode = "ball", size = 0.4 })
					S.show("label", at + UP * 4, { tx = "POP!", c = cBag })
					bag:Destroy()
				end)
			end },
			-- l'aspirapolvere, svuotato, si spegne e sparisce
			{ 5.0, function()
				if vac.Parent then
					hose:Destroy()
					mouth:Destroy()
					S.say(vac, "...PULITO.", c, 0.8)
					S.fade(vac, 0.6)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6.2
			rec.expires = G.now() + 6.2
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
