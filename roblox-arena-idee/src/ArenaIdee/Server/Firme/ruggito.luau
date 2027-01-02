-- RUGGITO (stella E, forza): gonfi il petto ("HHHHH...") con un pallone arancione che si gonfia davanti a
-- te, mentre a terra si accende la corsia a ventaglio del ruggito. Poi "ROOOAAAR!": dalla tua bocca parte
-- una testa di leone fatta di vento (criniera a raggi, muso e orecchie), trasparente, che corre in avanti
-- ingrandendosi: spinge lontano chi trova e spegne con uno sbuffo di fumo le creature e le trappole nemiche.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MANE = Color3.fromRGB(240, 150, 50)
	local FACE = Color3.fromRGB(255, 210, 120)
	local SMOKE = Color3.fromRGB(120, 120, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.5
			rec.expires = G.now() + 3.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local mane = G.fxColor(item.fx, item.colors[1] or MANE)
			local face = item.colors[2] or FACE
			local RANGE = 18 * math.clamp(item.size or 1, 0.8, 1.5)
			local chest = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = mane, transp = 0.3, life = 1.2 })
			S.say(u.model, "HHHHH...", face, 0.9)
			S.anim(1.0, function(a)
				if chest.Parent and u.alive and u.root then
					local s = 1 + a * 2.2
					chest.Size = Vector3.new(s, s, s)
					chest.CFrame = u.root.CFrame * CFrame.new(0, 0.6, -0.8 - s * 0.3)
				end
			end, function()
				S.remove(chest)
			end)
			local d = dir or S.dir(u)
			local from = nil
			S.seq({
				-- mira fissata e corsia a ventaglio (avviso 0,8 s)
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 40)
					from = S.ground(G.pos(u))
					d = e and G.flatDir(from, G.pos(e)) or S.dir(u)
					for i = 1, 3 do
						S.warn(from + d * (RANGE * i / 3.4), 2 + i * 1.6, 0.8, mane)
					end
				end },
				{ 1.0, function()
					if not (S.alive(rec) and u.alive and from) then
						return
					end
					S.say(u.model, "ROOOAAAR!", mane, 1)
					S.show("shake", from, { r = 20, size = 1 })
					-- la testa di leone di vento: muso, orecchie e otto raggi di criniera
					local head = {}
					head[1] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = face, transp = 0.45, life = 1.2 })
					head[2] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = face, transp = 0.45, life = 1.2 })
					head[3] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = face, transp = 0.45, life = 1.2 })
					for i = 1, 8 do
						head[3 + i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 2.2, 1.2), color = mane, transp = 0.4, life = 1.2 })
					end
					S.anim(0.6, function(a)
						local s = 1 + a * 1.8
						local c = from + UP * 3 + d * (2 + RANGE * a)
						local cf = CFrame.lookAt(c, c + d)
						if head[1].Parent then
							head[1].CFrame = cf
							head[2].CFrame = cf * CFrame.new(-1.1 * s, 1.1 * s, 0)
							head[3].CFrame = cf * CFrame.new(1.1 * s, 1.1 * s, 0)
							head[1].Size = Vector3.new(2.4, 2.4, 2.4) * s
						end
						for i = 1, 8 do
							local p = head[3 + i]
							if p.Parent then
								local ang = i * math.pi / 4 + a * 2
								p.CFrame = cf * CFrame.Angles(0, 0, ang) * CFrame.new(0, 1.9 * s, 0.4)
								p.Size = Vector3.new(0.4, 2.2 * s, 1.2)
							end
						end
					end, function()
						for i = 1, #head do
							S.fade(head[i], 0.3)
						end
					end)
					S.fx("cone", { c = mane, dir = d, from = from + UP * 2, range = RANGE })
					local _, list = S.hit(u, from + d * (RANGE * 0.55), RANGE * 0.5, 7 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						local v = list[i].u
						local away = G.flatDir(from, G.pos(v))
						if away:Dot(d) > 0.3 then
							G.knock(v, (away + d) * 45 + UP * 20)
							if v.isNpc then
								-- creature e trappole nemiche: si "spengono" con uno sbuffo
								S.fx("poof", { pos = G.pos(v), r = 2, c = SMOKE })
								S.status(v, "stun", 1.2, 1, u)
							end
						end
					end
					S.show("label", from + d * RANGE * 0.5 + UP * 4, { tx = "GRRR!", c = mane })
				end },
			})
		end,
	}
end
