-- PANNOCCHIA (stella E, arma): la raffica di chicchi normale resta. Al primo colpo e poi ogni venti la
-- pannocchia si scalda in mano (un bagliore rosso: "SFRIGOLA!") e spara tre chicchi giganti che si piantano
-- a terra attorno al nemico. Sotto ognuno si accende un cerchio e "SPUNTA!": crescono tre spighe che fanno
-- inciampare chi c'e' sopra; restano li' un po' e chi ci passa in mezzo ruzzola ancora.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORN = Color3.fromRGB(255, 215, 60)
	local LEAF = Color3.fromRGB(110, 190, 70)
	local HOT = Color3.fromRGB(255, 70, 40)

	local function sprout(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = item.colors[1] or CORN
		local green = item.colors[2] or LEAF
		local glow = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = G.fxColor(item.fx, HOT), neon = true, transp = 0.3, life = 0.8 })
		S.say(u.model, "SFRIGOLA!", HOT, 0.6)
		S.anim(0.5, function(a)
			if glow.Parent and u.alive then
				local s = 0.3 + a * 1.6
				glow.Size = Vector3.new(s, s, s)
				glow.CFrame = CFrame.new(G.muzzle(u))
			end
		end, function()
			S.remove(glow)
		end)
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 14) or S.enemy(u, 35)
		local center = foe and S.ground(G.pos(foe)) or S.ground(aim)
		local dir = S.dir(u, ps.aim)
		local spots = {}
		for i = 1, 3 do
			local a = i * 2.094
			spots[i] = S.ground(center + (dir * math.cos(a) + Vector3.new(-dir.Z, 0, dir.X) * math.sin(a)) * 2.2)
		end
		G.after(0.5, function()
			if not u.alive then
				return
			end
			S.show("label", G.pos(u) + UP * 4, { tx = "POP POP POP!", c = c, size = 0.8 })
			for i = 1, 3 do
				local seed = S.part({ shape = "Ball", size = Vector3.new(0.8, 1, 0.8), color = c, life = 1.5 })
				S.fly(seed, G.muzzle(u), spots[i] + UP * 0.3, 0.4, 4, function()
					S.warn(spots[i], 2.4, 0.7, green)
				end, 2)
			end
			-- dopo l'avviso: spuntano le spighe
			G.after(1.1, function()
				if not u.alive then
					return
				end
				S.show("label", center + UP * 4, { tx = "SPUNTA!", c = green })
				for i = 1, 3 do
					local p = spots[i]
					local stalk = S.part({ size = Vector3.new(0.35, 0.2, 0.35), color = green, life = 3.4 })
					local ear = S.part({ shape = "Ball", size = Vector3.new(0.7, 1.4, 0.7), color = c, life = 3.4 })
					S.anim(0.3, function(a)
						if stalk.Parent then
							local h = 0.2 + 2.6 * S.ease.back(a)
							stalk.Size = Vector3.new(0.35, h, 0.35)
							stalk.CFrame = CFrame.new(p + UP * (h / 2)) * CFrame.Angles(0, 0, math.rad(8 * (i - 2)))
							ear.CFrame = stalk.CFrame * CFrame.new(0, h / 2, 0)
						end
					end)
					G.after(2.9, function()
						S.fade(stalk, 0.4)
						S.fade(ear, 0.4)
					end, "firma")
				end
				local n = S.hit(u, center, 4.4, 4 * k, { knock = 10, up = 20, stun = 0.5, fx = item.fx, bag = w })
				if n > 0 then
					S.show("label", center + UP * 5, { tx = "INCIAMPO!", c = c })
				end
				-- le spighe restano: chi ci passa in mezzo ruzzola (una volta sola)
				local tripped = {}
				S.loop(function(dt, t)
					if t > 2.8 or not u.alive then
						return false
					end
					local list = S.targets(u.team, center, 4.4)
					for j = 1, #list do
						local e = list[j].u
						if not tripped[e] and t > 0.6 then
							tripped[e] = true
							S.hitOne(u, e, 2 * k, { knock = 8, up = 14, stun = 0.4, bag = w })
							S.say(G.pos(e) + UP * 3, "OPS!", c, 0.6)
						end
					end
					return true
				end, 3)
			end, "firma")
		end, "firma")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 20 == 1 then
				sprout(ps, item, w)
			end
		end,
	}
end
